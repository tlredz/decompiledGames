local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")

local function GetUIGradientColourAtRatio(uiGradient, p)
	local keypoints = uiGradient.Color.Keypoints
	local v = nil
	local v2 = nil

	for k, keypoint in pairs(keypoints) do
		if not (keypoint.Time <= p and keypoints[k + 1] and p <= keypoints[k + 1].Time) then
			continue
		end

		v2 = keypoints[k + 1]
		v = keypoint
		break
	end

	local v3 = v or keypoints[1]
	local v4 = v2 or keypoints[#keypoints]
	local v5 = (p - v3.Time) / (v4.Time - v3.Time)
	return v3.Value:Lerp(v4.Value, v5)
end

function SetupGradientColourPicker(instance)
	local hueSlider = instance:WaitForChild("HueSlider")
	local lightnessSlider = instance:WaitForChild("LightnessSlider")
	local gradient = hueSlider:WaitForChild("Gradient")
	local uiGradient = gradient:WaitForChild("UIGradient")
	local sliderBar = gradient:WaitForChild("SliderBar")
	local colourShower = hueSlider:WaitForChild("ColourShower")
	local gradient2 = lightnessSlider:WaitForChild("Gradient")
	local uiGradient2 = gradient2:WaitForChild("UIGradient")
	local sliderBar2 = gradient2:WaitForChild("SliderBar")
	local colourShower2 = lightnessSlider:WaitForChild("ColourShower")
	instance:SetAttribute("Dragging", false)

	local function UpdateOverallColour() -- 2 equivalent calls inferred from this helper
		local backgroundColor = GetUIGradientColourAtRatio(uiGradient2, sliderBar2.Position.X.Scale)
		colourShower2.BackgroundColor3 = backgroundColor
		instance:SetAttribute("Value", backgroundColor)
	end

	local v = false

	local function UpdateHue(p: number) -- 2 equivalent calls inferred from this helper
		local v2 = math.clamp((p - gradient.AbsolutePosition.X) / gradient.AbsoluteSize.X, 0, 1)
		sliderBar.Position = UDim2.fromScale(v2, 0.5)
		hueSlider:SetAttribute("Value", GetUIGradientColourAtRatio(uiGradient, v2))
	end

	local function BeginHueDrag(data)
		if
			data.UserInputState ~= Enum.UserInputState.Begin
			or data.UserInputType ~= Enum.UserInputType.Touch and data.UserInputType ~= Enum.UserInputType.MouseButton1
			or v
		then
			return
		end

		v = true
		instance:SetAttribute("Dragging", true)
		UpdateHue(data.Position.X) -- inferred equivalent call
		local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
			if v and input.UserInputState == Enum.UserInputState.Change then
				local v2

				if input.Position.X == 0 then
					v2 = UserInputService:GetMouseLocation().X
				else
					v2 = input.Position.X
				end

				UpdateHue(v2) -- inferred equivalent call
			end
		end)
		local inputEndedConnection = nil
		inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			then
				inputChangedConnection:Disconnect()
				inputEndedConnection:Disconnect()
				v = false
				instance:SetAttribute("Dragging", false)
			end
		end)
	end

	gradient.InputBegan:Connect(BeginHueDrag)
	sliderBar.InputBegan:Connect(BeginHueDrag)
	hueSlider:GetAttributeChangedSignal("Value"):Connect(function()
		local backgroundColor = hueSlider:GetAttribute("Value")
		colourShower.BackgroundColor3 = backgroundColor
		uiGradient2.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.5, backgroundColor),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
		})
		UpdateOverallColour() -- inferred equivalent call
	end)
	local v2 = false

	local function UpdateLightness(p: number) -- 2 equivalent calls inferred from this helper
		local v3 = math.clamp((p - gradient2.AbsolutePosition.X) / gradient2.AbsoluteSize.X, 0, 1)
		sliderBar2.Position = UDim2.fromScale(v3, 0.5)
		lightnessSlider:SetAttribute("Value", GetUIGradientColourAtRatio(uiGradient, v3))
	end

	local function BeginLightnessDrag(data)
		if
			data.UserInputState ~= Enum.UserInputState.Begin
			or data.UserInputType ~= Enum.UserInputType.Touch and data.UserInputType ~= Enum.UserInputType.MouseButton1
			or v2
		then
			return
		end

		v2 = true
		instance:SetAttribute("Dragging", true)
		UpdateLightness(data.Position.X) -- inferred equivalent call
		local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
			if v2 and input.UserInputState == Enum.UserInputState.Change then
				local v3

				if input.Position.X == 0 then
					v3 = UserInputService:GetMouseLocation().X
				else
					v3 = input.Position.X
				end

				UpdateLightness(v3) -- inferred equivalent call
			end
		end)
		local inputEndedConnection = nil
		inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
			if
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			then
				inputChangedConnection:Disconnect()
				inputEndedConnection:Disconnect()
				v2 = false
				instance:SetAttribute("Dragging", false)
			end
		end)
	end

	gradient2.InputBegan:Connect(BeginLightnessDrag)
	sliderBar2.InputBegan:Connect(BeginLightnessDrag)
	lightnessSlider:GetAttributeChangedSignal("Value"):Connect(function()
		UpdateOverallColour() -- inferred equivalent call
	end)

	local function DisplayHuePicker()
		local v3 = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
			PromptText = "Enter Hex Code or R,G,B Colour",
			DefaultText = `#{(instance:GetAttribute("Value") or Color3.fromRGB(255, 255, 255)):ToHex():upper()}`,
			PlaceholderText = "#FF00FF or 255,0,255",
			AllowEmptyText = true
		})

		if not v3 then
			return
		end

		local v4 = string.split(v3, ",")
		local success, result

		if #v4 == 3 then
			local v5 = tonumber(v4[1])
			local v6 = tonumber(v4[2])
			local v7 = tonumber(v4[3])
			success, result = pcall(function()
				v5 = math.clamp(v5, 0, 255)
				v6 = math.clamp(v6, 0, 255)
				v7 = math.clamp(v7, 0, 255)
				return Color3.fromRGB(v5 or 0, v6 or 0, v7 or 0)
			end)
		else
			local v5 = string.gsub(v3, "%X", "")
			success, result = pcall(function()
				return Color3.fromHex(v5)
			end)
		end

		if not (success and result) then
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Invalid colour code.")
		end

		sliderBar2.Position = UDim2.fromScale(0.5, 0.5)
		hueSlider:SetAttribute("Value", result)
		instance:SetAttribute("Dragging", true)
		instance:SetAttribute("Dragging", false)
	end

	local textButton = Instance.new("TextButton")
	textButton.Text = ""
	textButton.BackgroundTransparency = 1
	textButton.Size = UDim2.fromScale(1, 1)
	local clone = textButton:Clone()
	clone.Parent = colourShower
	clone.Activated:Connect(DisplayHuePicker)
	local clone2 = textButton:Clone()
	clone2.Parent = colourShower2
	clone2.Activated:Connect(DisplayHuePicker)
end

CollectionService:GetInstanceAddedSignal("GradientColourPickerWithLightnessSlider"):Connect(SetupGradientColourPicker)

for _, v in pairs(CollectionService:GetTagged("GradientColourPickerWithLightnessSlider")) do
	SetupGradientColourPicker(v)
end