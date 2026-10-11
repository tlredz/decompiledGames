local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")

local function roundTo(p, increment) -- 1 equivalent call inferred from this helper
	return math.floor(p / increment + 0.5) * increment
end

function OldToString(p)
	return string.format("%.14g", p)
end

local function StyleAmountTextBox(amount)
	amount.BackgroundColor3 = Color3.fromRGB(75, 83, 97)
	amount.BackgroundTransparency = 0
	local v = amount:FindFirstChildWhichIsA("UICorner")

	if not v then
		v = Instance.new("UICorner")
		v.Parent = amount
	end

	v.CornerRadius = UDim.new(0.5, 0)
	local v2 = amount:FindFirstChildWhichIsA("UIPadding")

	if not v2 then
		v2 = Instance.new("UIPadding")
		v2.Parent = amount
	end

	v2.PaddingLeft = UDim.new(0, 8)
	v2.PaddingRight = UDim.new(0, 8)
end

function SetupSlider(instance)
	local bar = instance:WaitForChild("Bar")
	local barFill = bar:WaitForChild("BarFill")
	local dragger1 = bar:WaitForChild("Dragger1")
	local dragger2 = bar:WaitForChild("Dragger2")
	local amount = instance:WaitForChild("Amount")

	if amount:IsA("TextBox") then
		StyleAmountTextBox(amount)
	end

	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		dragger1.Size = UDim2.fromScale(4, 4)
		dragger2.Size = UDim2.fromScale(4, 4)
	end

	local v = instance:GetAttribute("Max") - instance:GetAttribute("Min")

	local function UpdateDraggerPositions()
		for _, v2 in pairs({ dragger1, dragger2 }) do
			local value1 = v2 == dragger1 and instance:GetAttribute("Value1")

			if not value1 then
				if v2 == dragger2 then
					value1 = instance:GetAttribute("Value2")
				else
					value1 = false
				end
			end

			local v3 = (value1 - instance:GetAttribute("Min")) / v
			v2.Position = UDim2.fromScale(v3, 0.5)
		end
	end

	local function UpdateBarFill()
		barFill.Size = UDim2.new(dragger2.Position.X.Scale - dragger1.Position.X.Scale, 0, 1, 0)
		barFill.Position = UDim2.new((dragger1.Position.X.Scale + dragger2.Position.X.Scale) / 2, 0, 0.5, 0)
		barFill.AnchorPoint = Vector2.new(0.5, 0.5)
	end

	local v2 = false
	local v3 = nil
	local inputChangedConnection = nil
	local inputEndedConnection = nil

	local function UpdateFromX(p, p2: number)
		local v4 = math.clamp(
			(p2 - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
			p == dragger1 and 0 or dragger1.Position.X.Scale,
			p == dragger2 and 1 or dragger2.Position.X.Scale
		)
		local v5 = roundTo(instance:GetAttribute("Min") + v * v4, instance:GetAttribute("Increment")) -- inferred equivalent call
		p.Position = UDim2.fromScale(v4, 0.5)
		UpdateBarFill()
		instance:SetAttribute(p == dragger1 and "Value1" or "Value2", v5)
	end

	local function BeginDrag(p, input)
		if
			input.UserInputState ~= Enum.UserInputState.Begin
			or input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
			or v2
		then
			return
		end

		v2 = true
		v3 = p
		UpdateFromX(p, input.Position.X)
		inputChangedConnection = UserInputService.InputChanged:Connect(function(input2)
			if v2 and v3 and input2.UserInputState == Enum.UserInputState.Change then
				local v4

				if input2.Position.X == 0 then
					v4 = UserInputService:GetMouseLocation().X
				else
					v4 = input2.Position.X
				end

				UpdateFromX(v3, v4)
			end
		end)
		inputEndedConnection = UserInputService.InputEnded:Connect(function(input2)
			if
				input2.UserInputType == Enum.UserInputType.MouseButton1
				or input2.UserInputType == Enum.UserInputType.Touch
				or string.find(input2.UserInputType.Name, "Gamepad")
			then
				if inputChangedConnection then
					inputChangedConnection:Disconnect()
					inputChangedConnection = nil
				end

				if inputEndedConnection then
					inputEndedConnection:Disconnect()
					inputEndedConnection = nil
				end

				v2 = false
				v3 = nil
			end
		end)
	end

	for _, v4 in ipairs({ dragger1, dragger2 }) do
		local v5 = v4
		v4.InputBegan:Connect(function(input)
			BeginDrag(v5, input)
		end)
	end

	bar.InputBegan:Connect(function(input)
		if
			input.UserInputState ~= Enum.UserInputState.Begin
			or input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end

		local v4 = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		BeginDrag(
			math.abs(v4 - dragger1.Position.X.Scale) <= math.abs(v4 - dragger2.Position.X.Scale) and dragger1 or dragger2,
			input
		)
	end)
	UpdateDraggerPositions()
	UpdateBarFill()

	local function OnValueChanged()
		if not v2 then
			UpdateDraggerPositions()
			UpdateBarFill()
		end
	end

	instance:GetAttributeChangedSignal("Value1"):Connect(OnValueChanged)
	instance:GetAttributeChangedSignal("Value2"):Connect(OnValueChanged)
end

CollectionService:GetInstanceAddedSignal("Slider_DoubleEnded"):Connect(SetupSlider)

for _, v in pairs(CollectionService:GetTagged("Slider_DoubleEnded")) do
	SetupSlider(v)
end