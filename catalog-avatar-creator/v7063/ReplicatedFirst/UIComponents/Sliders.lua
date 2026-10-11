local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")

local function roundTo(p, increment) -- 3 equivalent calls inferred from this helper
	return math.floor(p / increment + 0.5) * increment
end

function OldToString(p)
	return string.format("%.14g", p)
end

function ConvertTextLabelToTextBox(textBox)
	if textBox:IsA("TextBox") then
		return textBox
	end

	local textBox2 = Instance.new("TextBox")

	for _, v in pairs({
		"AnchorPoint",
		"Size",
		"Position",
		"BackgroundColor3",
		"BackgroundTransparency",
		"TextColor3",
		"Font",
		"BorderSizePixel",
		"TextScaled",
		"TextWrapped",
		"Text",
		"TextXAlignment",
		"Name"
	}) do
		textBox2[v] = textBox[v]
	end

	for _, child in pairs(textBox:GetChildren()) do
		local clone = child:Clone()
		clone.Parent = textBox2
	end

	textBox2.Parent = textBox.Parent
	textBox:Destroy()
	return textBox2
end

local function StyleAmountTextBox(textBox)
	textBox.BackgroundColor3 = Color3.fromRGB(75, 83, 97)
	textBox.BackgroundTransparency = 0
	local v = textBox:FindFirstChildWhichIsA("UICorner")

	if not v then
		v = Instance.new("UICorner")
		v.Parent = textBox
	end

	v.CornerRadius = UDim.new(0.5, 0)
	local v2 = textBox:FindFirstChildWhichIsA("UIPadding")

	if not v2 then
		v2 = Instance.new("UIPadding")
		v2.Parent = textBox
	end

	v2.PaddingLeft = UDim.new(0, 8)
	v2.PaddingRight = UDim.new(0, 8)
end

function SetupSlider(instance)
	local bar = instance:WaitForChild("Bar")
	local barFill = bar:WaitForChild("BarFill")
	local dragger = bar:WaitForChild("Dragger")
	local textBox = ConvertTextLabelToTextBox(instance:WaitForChild("Amount"))
	StyleAmountTextBox(textBox)

	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		dragger.Size = UDim2.fromScale(4, 4)
	end

	if instance:GetAttribute("UpdatedLimits") == false then
		instance:GetAttributeChangedSignal("UpdatedLimits"):Wait()
	end

	instance:SetAttribute("OrigValue", instance:GetAttribute("Value"))
	instance:SetAttribute("OriginalValue", instance:GetAttribute("Value"))

	if instance:FindFirstChild("Reset") then
		instance.Reset.Activated:Connect(function()
			instance:SetAttribute("Value", instance:GetAttribute("OriginalValue"))
		end)
	end

	local v = instance:GetAttribute("Max") - instance:GetAttribute("Min")
	local v2 = false
	local inputChangedConnection = nil
	local inputEndedConnection = nil

	local function UpdateFromX(p: number)
		local v3 = math.clamp((p - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		instance:SetAttribute(
			"Value",
			roundTo(instance:GetAttribute("Min") + v * v3, instance:GetAttribute("Increment")) -- inferred equivalent call
		)
	end

	local function BeginDrag(data)
		if
			data.UserInputState ~= Enum.UserInputState.Begin
			or data.UserInputType ~= Enum.UserInputType.MouseButton1 and data.UserInputType ~= Enum.UserInputType.Touch
			or v2
		then
			return
		end

		v2 = true
		instance:SetAttribute("Dragging", true)
		UpdateFromX(data.Position.X)
		inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
			if v2 and input.UserInputState == Enum.UserInputState.Change then
				local v3

				if input.Position.X == 0 then
					v3 = UserInputService:GetMouseLocation().X
				else
					v3 = input.Position.X
				end

				UpdateFromX(v3)
			end
		end)
		inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
			if
				input.UserInputState == Enum.UserInputState.End
				and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch or string.find(input.UserInputType.Name, "Gamepad"))
			then
				v2 = false

				if inputChangedConnection then
					inputChangedConnection:Disconnect()
					inputChangedConnection = nil
				end

				if inputEndedConnection then
					inputEndedConnection:Disconnect()
					inputEndedConnection = nil
				end

				instance:SetAttribute("Dragging", false)
			end
		end)
	end

	bar.InputBegan:Connect(BeginDrag)
	dragger.InputBegan:Connect(BeginDrag)

	local function UpdateBar()
		local value = instance:GetAttribute("Value")

		if not value then
			return
		end

		local v3 = math.clamp((value - instance:GetAttribute("Min")) / v, 0, 1)
		dragger.Position = UDim2.new(v3, 0, 0.5, 0)
		barFill.Size = UDim2.new(v3, 0, 1, 0)
		local parent = textBox
		local oldToString = OldToString
		parent.Text = oldToString(roundTo(value, instance:GetAttribute("Increment"))) .. instance:GetAttribute("ValueSuffix") .. (instance:GetAttribute("ValueSuffixIsCountableNoun") and instance:GetAttribute("Value") ~= 1 and "s" or "") -- inferred equivalent call
	end

	instance:GetAttributeChangedSignal("Value"):Connect(UpdateBar)
	UpdateBar()

	if textBox:IsA("TextBox") then
		textBox.FocusLost:Connect(function()
			local text = tonumber(textBox.Text)

			if text then
				instance:SetAttribute(
					"Value",
					(math.clamp(
						roundTo(text, instance:GetAttribute("Increment")), -- inferred equivalent call
						instance:GetAttribute("Min"),
						(instance:GetAttribute("Max"))
					))
				)
			else
				UpdateBar()
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> You did not enter a number.")
			end
		end)
	end
end

CollectionService:GetInstanceAddedSignal("Slider"):Connect(SetupSlider)

for _, v in pairs(CollectionService:GetTagged("Slider")) do
	SetupSlider(v)
end