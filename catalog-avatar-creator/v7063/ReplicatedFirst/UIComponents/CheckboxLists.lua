local CollectionService = game:GetService("CollectionService")

function SetSelected(p, flag: boolean)
	p.CheckBox.Image = p.CheckBox:GetAttribute(flag and "SelectedImage" or "DeselectedImage")
end

function IsSelected(p)
	return p.CheckBox.Image == p.CheckBox:GetAttribute("SelectedImage")
end

function SetupCheckboxList(instance)
	local buttons = {}
	local v = nil

	local function GetSelectedOptionNames()
		local names = {}

		for _, v2 in pairs(buttons) do
			if IsSelected(v2) then
				table.insert(names, v2.Name)
			end
		end

		return names
	end

	local function GetAllOptionNames()
		local names = {}

		for _, v2 in pairs(buttons) do
			table.insert(names, v2.Name)
		end

		return names
	end

	local function UpdateCheckboxImages()
		local v2 = {}

		for _, v3 in pairs(string.split(instance:GetAttribute("SelectedOptions"), ",")) do
			v2[v3] = true
		end

		for _, v3 in pairs(buttons) do
			SetSelected(v3, v2.All or v2[v3.Name] or false)
		end
	end

	local function SetupCheckbox(button)
		if button:IsA("GuiButton") and button:FindFirstChild("CheckBox") then
			table.insert(buttons, button)

			if button.Name == "All" then
				v = button
			end

			local function OnActivated()
				SetSelected(button, not IsSelected(button))

				if button == v then
					for _, v2 in pairs(buttons) do
						SetSelected(v2, IsSelected(button))
					end
				elseif v ~= nil then
					local v2 = true

					for _, v3 in pairs(buttons) do
						if IsSelected(v3) or v3 == v then
							continue
						end

						v2 = false
						break
					end

					SetSelected(v, v2)
				end

				instance:SetAttribute("SelectedOptions", table.concat(GetSelectedOptionNames(), ","))
			end

			button.Activated:Connect(OnActivated)
			button.CheckBox.Activated:Connect(OnActivated)
		end
	end

	instance.ChildAdded:Connect(SetupCheckbox)

	for _, child in pairs(instance:GetChildren()) do
		SetupCheckbox(child)
	end

	instance:GetAttributeChangedSignal("SelectedOptions"):Connect(function()
		if instance:GetAttribute("SelectedOptions") ~= "All" then
			UpdateCheckboxImages()
			return
		end

		local names = {}

		for _, v2 in pairs(buttons) do
			table.insert(names, v2.Name)
		end

		instance:SetAttribute("SelectedOptions", table.concat(names, ","))
	end)
	UpdateCheckboxImages()

	if instance:GetAttribute("SelectedOptions") == "All" then
		instance:SetAttribute("SelectedOptions", table.concat(GetSelectedOptionNames(), ","))
	end
end

CollectionService:GetInstanceAddedSignal("CheckboxList"):Connect(SetupCheckboxList)

for _, v in pairs(CollectionService:GetTagged("CheckboxList")) do
	SetupCheckboxList(v)
end