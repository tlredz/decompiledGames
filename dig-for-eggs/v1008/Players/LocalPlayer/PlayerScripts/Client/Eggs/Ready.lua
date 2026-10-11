local createVector = vector.create
local Ready = {
	Duration = 0.95,
	attach = function(parent)
		local billboardGui = Instance.new("BillboardGui")
		local primaryPart = parent.PrimaryPart
		billboardGui.Name = "EggReady"
		billboardGui.Adornee = primaryPart
		billboardGui.Size = UDim2.fromScale(3, 0.85)
		billboardGui.StudsOffsetWorldSpace = createVector(0, -1.2, 0)
		billboardGui.MaxDistance = 10
		billboardGui.AlwaysOnTop = true
		billboardGui.Active = false
		billboardGui.Enabled = false
		billboardGui.Parent = parent
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = "Ready"
		textLabel.Text = "Ready"
		textLabel.BackgroundTransparency = 1
		textLabel.Size = UDim2.fromScale(1, 1)
		textLabel.Font = Enum.Font.FredokaOne
		textLabel.TextScaled = true
		textLabel.TextColor3 = Color3.new(1, 1, 1)
		textLabel.Active = false
		textLabel.Interactable = false
		textLabel.Selectable = false
		textLabel.Parent = billboardGui
		local uiStroke = Instance.new("UIStroke")
		uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		uiStroke.Color = Color3.new(0, 0, 0)
		uiStroke.Thickness = 0.08
		uiStroke.Parent = textLabel
		return billboardGui
	end
}

function Ready.sample(p)
	if p <= 0 or Ready.Duration <= p then
		return 0, 0
	end

	if p < 0.22 then
		return math.sin(p / 0.22 * 3.141592653589793) ^ 2 * -0.09, 0
	end

	if p < 0.68 then
		local v = (p - 0.22) / 0.46
		return
			math.sin(v * 3.141592653589793 * 2) * 0.12 * math.sin(v * 3.141592653589793),
			math.sin(v * 3.141592653589793) ^ 2 * 0.16
	end

	local v = (p - 0.68) / (Ready.Duration - 0.68)
	return
		math.sin(v * 3.141592653589793 * 4) * 0.035 * math.sin(v * 3.141592653589793) * (1 - v) ^ 2,
		math.sin(v * 3.141592653589793) ^ 2 * 0.025
end

function Ready.scheduler()
	local v = nil
	local v2 = 0
	return function(items, readyStartedAt)
		if v and (not v.readyEligible or readyStartedAt - v.readyStartedAt >= Ready.Duration) then
			v.readyStartedAt = nil
			v = nil
			v2 = readyStartedAt + 0.15
		end

		local v3 = nil

		for _, item in items do
			if item.readyEligible then
				item.readyDue = item.readyDue or readyStartedAt

				if item.readyDue <= readyStartedAt and (not v3 or item.readyDue < v3.readyDue) then
					v3 = item
				end
			else
				item.readyDue = nil
			end
		end

		if not v and v2 <= readyStartedAt and v3 then
			v = v3
			v.readyStartedAt = readyStartedAt
			v.readyDue = readyStartedAt + 10
		end
	end
end

return Ready