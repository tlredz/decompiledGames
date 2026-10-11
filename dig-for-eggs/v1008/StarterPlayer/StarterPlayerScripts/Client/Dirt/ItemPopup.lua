local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local PickupLayout = require(script.Parent.PickupLayout)
return {
	show = function(p, p2, p3)
		local parent = PickupLayout.create("ItemPickup", 1)
		local canvasGroup = Instance.new("CanvasGroup")
		canvasGroup.Name = "Content"
		canvasGroup.BackgroundTransparency = 1
		canvasGroup.Active = false
		canvasGroup.Interactable = false
		canvasGroup.Selectable = false
		canvasGroup.AnchorPoint = Vector2.new(0.5, 0.5)
		canvasGroup.Position = UDim2.fromScale(0.5, 0.5)
		canvasGroup.Size = UDim2.fromScale(1, 1)
		canvasGroup.Parent = parent
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		local udim = UDim2.fromScale(0.03, 0.08)
		local udim2 = UDim2.fromScale(0.94, 0.84)
		textLabel.Position = udim
		textLabel.Size = udim2
		textLabel.Font = Enum.Font.FredokaOne
		textLabel.TextScaled = true
		textLabel.TextColor3 = p3 or Color3.fromRGB(255, 234, 167)
		local text

		if p2 then
			text = `+{p} {p2}`
		else
			text = `+{p}`
		end

		textLabel.Text = text
		textLabel.Parent = canvasGroup
		local uiStroke = Instance.new("UIStroke")
		uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		uiStroke.Thickness = 0.06
		uiStroke.Color = Color3.fromRGB(73, 44, 27)
		uiStroke.Parent = textLabel
		local uiScale = Instance.new("UIScale")
		uiScale.Scale = 0.5
		uiScale.Parent = canvasGroup
		parent.Visible = true
		TweenService:Create(uiScale, TweenInfo.new(0.18, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		TweenService:Create(canvasGroup, TweenInfo.new(0.7), {
			Position = UDim2.fromScale(0.5, 0.36)
		}):Play()
		task.delay(0.4, function()
			if not parent.Parent then
				return
			end

			TweenService:Create(canvasGroup, TweenInfo.new(0.3), { GroupTransparency = 1 }):Play()
		end)
		Debris:AddItem(parent, 0.75)
	end
}