local CollectionService = game:GetService("CollectionService")

function UpdateCheckboxImage(instance)
	instance.CheckBox.Image = instance.CheckBox:GetAttribute(instance:GetAttribute("Selected") and "SelectedImage" or "DeselectedImage")
end

function SetupSingularCheckbox(instance)
	instance:WaitForChild("CheckBox")
	instance.Activated:Connect(function()
		instance:SetAttribute("Selected", not instance:GetAttribute("Selected"))
	end)
	instance.CheckBox.Activated:Connect(function()
		instance:SetAttribute("Selected", not instance:GetAttribute("Selected"))
	end)
	instance:GetAttributeChangedSignal("Selected"):Connect(function()
		UpdateCheckboxImage(instance)
	end)
	UpdateCheckboxImage(instance)
end

CollectionService:GetInstanceAddedSignal("CheckboxSingular"):Connect(SetupSingularCheckbox)

for _, v in pairs(CollectionService:GetTagged("CheckboxSingular")) do
	SetupSingularCheckbox(v)
end