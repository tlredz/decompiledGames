local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Quint)

function SetupDropdownSelection(instance)
	instance:GetAttributeChangedSignal("DropdownOpen"):Connect(function()
		local dropdownOpen = instance:GetAttribute("DropdownOpen")
		TweenService:Create(instance:WaitForChild("OptionsHolder"):WaitForChild("OptionsList"), tweenInfo, {
			AnchorPoint = Vector2.new(0, dropdownOpen and 0 or 1)
		}):Play()
		TweenService:Create(instance:WaitForChild("Arrow"), tweenInfo, {
			Rotation = dropdownOpen and -90 or 90
		}):Play()
	end)
	instance:WaitForChild("Main").Activated:Connect(function()
		instance:SetAttribute("DropdownOpen", not instance:GetAttribute("DropdownOpen"))
	end)

	for _, button in pairs(instance:WaitForChild("OptionsHolder"):WaitForChild("OptionsList"):GetChildren()) do
		if not button:IsA("GuiButton") then
			continue
		end

		local v = button
		button.Activated:Connect(function()
			instance:SetAttribute("Value", v.Name)
			instance:SetAttribute("DropdownOpen", false)
		end)
	end

	local function OnValueChanged() -- 1 equivalent call inferred from this helper
		local main = instance:WaitForChild("Main")
		main.Text = instance.OptionsHolder.OptionsList[instance:GetAttribute("Value")].Text
	end

	instance:GetAttributeChangedSignal("Value"):Connect(OnValueChanged)
	OnValueChanged() -- inferred equivalent call
end

CollectionService:GetInstanceAddedSignal("DropdownSelection"):Connect(SetupDropdownSelection)

for _, v in pairs(CollectionService:GetTagged("DropdownSelection")) do
	SetupDropdownSelection(v)
end