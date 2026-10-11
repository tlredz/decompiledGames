local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")

function SetupOptionBar(instance)
	local highlight = instance:WaitForChild("Highlight")
	local buttons = {}

	local function UpdateBar()
		local child = instance:FindFirstChild(instance:GetAttribute("Value"))
		TweenService:Create(highlight, TweenInfo.new(0.5, Enum.EasingStyle.Circular), {
			Position = child.Position,
			AnchorPoint = child.AnchorPoint
		}):Play()

		for _, v in pairs(buttons) do
			local v2 = v.Name == instance:GetAttribute("Value")
			v.Font = v2 and instance:GetAttribute("SelectedFont") or instance:GetAttribute("UnselectedFont")
			v.TextColor3 = v2 and instance:GetAttribute("SelectedTextColor")
				or instance:GetAttribute("UnselectedTextColor")
		end
	end

	local function SetupOptionButton(button) -- 1 equivalent call inferred from this helper
		if button:IsA("GuiButton") then
			button.Activated:Connect(function()
				instance:SetAttribute("Value", button.Name)
			end)
			table.insert(buttons, button)
		end
	end

	for _, child in pairs(instance:GetChildren()) do
		SetupOptionButton(child) -- inferred equivalent call
	end

	instance.ChildAdded:Connect(SetupOptionButton)
	instance:GetAttributeChangedSignal("Value"):Connect(UpdateBar)
	UpdateBar()
end

CollectionService:GetInstanceAddedSignal("HighlightedOptionBar"):Connect(SetupOptionBar)

for _, v in pairs(CollectionService:GetTagged("HighlightedOptionBar")) do
	SetupOptionBar(v)
end