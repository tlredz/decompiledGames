local function createEdgeVignette(parent, p)
	local frame = Instance.new("Frame")
	frame.Name = "Vignette"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)
	frame.Parent = parent

	local function makeEdge(name: string, size: UDim2, position: UDim2, anchorPoint: Vector2, rotation: number)
		local frame2 = Instance.new("Frame")
		frame2.Name = name
		frame2.BorderSizePixel = 0
		frame2.BackgroundColor3 = p.VignetteBaseColor
		frame2.BackgroundTransparency = 0
		frame2.AnchorPoint = anchorPoint
		frame2.Position = position
		frame2.Size = size
		frame2.Parent = frame
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = rotation
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1)
		})
		uiGradient.Parent = frame2
		return frame2
	end

	makeEdge("Top", UDim2.fromScale(1, 0.28), UDim2.fromScale(0.5, 0), Vector2.new(0.5, 0), 90)
	makeEdge("Bottom", UDim2.fromScale(1, 0.28), UDim2.fromScale(0.5, 1), Vector2.new(0.5, 1), -90)
	makeEdge("Left", UDim2.fromScale(0.28, 1), UDim2.fromScale(0, 0.5), Vector2.new(0, 0.5), 0)
	makeEdge("Right", UDim2.fromScale(0.28, 1), UDim2.fromScale(1, 0.5), Vector2.new(1, 0.5), 180)
	return frame
end

local function createGauge(parent, p, p2)
	local frame = Instance.new("Frame")
	frame.Name = "HeatGauge"
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.fromScale(0.5, 0.04)
	frame.Size = UDim2.fromScale(0.36, 0.08)
	frame.BackgroundColor3 = Color3.fromRGB(26, 21, 19)
	frame.BackgroundTransparency = 0.18
	frame.BorderSizePixel = 0
	frame.Parent = parent
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 8)
	uiCorner.Parent = frame
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 1
	uiStroke.Color = p.GaugeStrokeDefault
	uiStroke.Transparency = 0.3
	uiStroke.Parent = frame
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "Title"
	textLabel.BackgroundTransparency = 1
	textLabel.AnchorPoint = Vector2.new(0, 0.5)
	textLabel.Position = UDim2.fromScale(0.03, 0.25)
	textLabel.Size = UDim2.fromScale(0.45, 0.4)
	textLabel.Text = "HEAT"
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextSize = 14
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.TextColor3 = Color3.fromRGB(255, 236, 214)
	textLabel.Parent = frame
	local textLabel2 = Instance.new("TextLabel")
	textLabel2.Name = "Value"
	textLabel2.BackgroundTransparency = 1
	textLabel2.AnchorPoint = Vector2.new(1, 0.5)
	textLabel2.Position = UDim2.fromScale(0.97, 0.25)
	textLabel2.Size = UDim2.fromScale(0.3, 0.4)
	textLabel2.Text = string.format("%d / %d", p2.TempRange.Min, p2.TempRange.Max)
	textLabel2.Font = Enum.Font.GothamBold
	textLabel2.TextSize = 13
	textLabel2.TextXAlignment = Enum.TextXAlignment.Right
	textLabel2.TextColor3 = Color3.fromRGB(255, 219, 176)
	textLabel2.Parent = frame
	local frame2 = Instance.new("Frame")
	frame2.Name = "Track"
	frame2.AnchorPoint = Vector2.new(0.5, 1)
	frame2.Position = UDim2.fromScale(0.5, 0.92)
	frame2.Size = UDim2.fromScale(0.94, 0.42)
	frame2.BackgroundColor3 = Color3.fromRGB(52, 35, 30)
	frame2.BorderSizePixel = 0
	frame2.Parent = frame
	local uiCorner2 = Instance.new("UICorner")
	uiCorner2.CornerRadius = UDim.new(0, 6)
	uiCorner2.Parent = frame2
	local frame3 = Instance.new("Frame")
	frame3.Name = "Fill"
	frame3.Size = UDim2.fromScale(0, 1)
	frame3.BackgroundColor3 = Color3.fromRGB(255, 179, 78)
	frame3.BorderSizePixel = 0
	frame3.Parent = frame2
	local uiCorner3 = Instance.new("UICorner")
	uiCorner3.CornerRadius = UDim.new(0, 6)
	uiCorner3.Parent = frame3
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 234, 138)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 150, 56)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 74, 40))
	})
	uiGradient.Parent = frame3

	local function addThresholdTick(name: string, p3: number, backgroundColor: Color3)
		local frame4 = Instance.new("Frame")
		frame4.Name = name
		frame4.AnchorPoint = Vector2.new(0.5, 0)
		frame4.Position = UDim2.fromScale(p3, 0)
		frame4.Size = UDim2.fromOffset(2, 18)
		frame4.BackgroundColor3 = backgroundColor
		frame4.BackgroundTransparency = 0.15
		frame4.BorderSizePixel = 0
		frame4.Parent = frame2
	end

	addThresholdTick("DamageTick", p2.Temperature.DamageStart, Color3.fromRGB(255, 212, 83))
	addThresholdTick("Ignite1Tick", p2.Temperature.IgniteTier1, Color3.fromRGB(255, 137, 66))
	addThresholdTick("Ignite2Tick", p2.Temperature.IgniteTier2, Color3.fromRGB(255, 85, 66))
	return { Container = frame, ValueLabel = textLabel2, Fill = frame3 }
end

local HeatUI = {}

function HeatUI.create(parent, config, p, colorUtil)
	return {
		Vignette = createEdgeVignette(parent, config),
		Gauge = createGauge(parent, config, p),
		ColorUtil = colorUtil,
		Config = config
	}
end

function HeatUI.updateGauge(p, value: number, p2)
	local v = math.clamp(value, 0, 1)
	p.Gauge.Fill.Size = UDim2.fromScale(v, 1)
	local visual = p2.ToVisual(value)
	p.Gauge.ValueLabel.Text = string.format("%d / %d", math.floor(visual + 0.5), p2.TempRange.Max)
end

function HeatUI.updateVignette(data, p: number, flag: boolean, p2: number, callback)
	local config = data.Config
	local colorUtil = data.ColorUtil

	local function lerp(vignetteHotAlphaStart: number, vignetteHotAlphaEnd: number, p3: number) -- 1 equivalent call inferred from this helper
		return colorUtil.lerp(vignetteHotAlphaStart, vignetteHotAlphaEnd, p3)
	end

	local vignetteCoolColor

	if flag then
		vignetteCoolColor = config.VignetteCoolColor
	else
		vignetteCoolColor = callback(p)
	end

	local vignetteCoolAlpha

	if flag then
		vignetteCoolAlpha = config.VignetteCoolAlpha
	else
		vignetteCoolAlpha = lerp(config.VignetteHotAlphaStart, config.VignetteHotAlphaEnd, p) -- inferred equivalent call
	end

	for _, frame in data.Vignette:GetChildren() do
		if not frame:IsA("Frame") then
			continue
		end

		frame.BackgroundColor3 = vignetteCoolColor
		frame.BackgroundTransparency = vignetteCoolAlpha

		if not (p2 > 0) then
			continue
		end

		local v

		if p2 == 1 then
			v = config.VignettePulseTier1Speed
		else
			v = config.VignettePulseTier2Speed
		end

		local v2 = (math.sin(os.clock() * v) + 1) * 0.5
		frame.BackgroundTransparency = math.clamp(
			frame.BackgroundTransparency - config.VignettePulseStrength * v2,
			config.VignettePulseMinAlpha,
			1
		)
	end
end

function HeatUI.updateGaugeStroke(p, p2: number, flag: boolean)
	local config = p.Config
	local uiStroke = p.Gauge.Container:FindFirstChildOfClass("UIStroke")

	if uiStroke then
		if p2 == 0 then
			local color

			if flag then
				color = config.GaugeStrokeCool
			else
				color = config.GaugeStrokeDefault
			end

			uiStroke.Color = color
		elseif p2 == 1 then
			uiStroke.Color = config.GaugeStrokeTier1
		else
			uiStroke.Color = config.GaugeStrokeTier2
		end
	end
end

return HeatUI