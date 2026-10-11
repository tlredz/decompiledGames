local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")

function SetupToggleButton(instance)
	local circle = instance:WaitForChild("Circle")
	local backgroundColor3 = instance.BackgroundColor3
	instance.Activated:Connect(function()
		instance:SetAttribute("Value", not instance:GetAttribute("Value"))
	end)

	local function UpdateButton()
		if instance:GetAttribute("Value") then
			TweenService:Create(circle, TweenInfo.new(0.25, Enum.EasingStyle.Circular), {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0)
			}):Play()
			TweenService:Create(instance, TweenInfo.new(0.25, Enum.EasingStyle.Circular), {
				BackgroundColor3 = Color3.fromRGB(85, 255, 127)
			}):Play()
		else
			TweenService:Create(circle, TweenInfo.new(0.25, Enum.EasingStyle.Circular), {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0)
			}):Play()
			TweenService:Create(instance, TweenInfo.new(0.25, Enum.EasingStyle.Circular), {
				BackgroundColor3 = backgroundColor3
			}):Play()
		end
	end

	instance:GetAttributeChangedSignal("Value"):Connect(UpdateButton)
	UpdateButton()
end

CollectionService:GetInstanceAddedSignal("ToggleButton"):Connect(SetupToggleButton)

for _, v in pairs(CollectionService:GetTagged("ToggleButton")) do
	SetupToggleButton(v)
end