local CollectionService = game:GetService("CollectionService")

function SetupSelectionList(instance)
	local v = string.split(instance:GetAttribute("SelectedItem"), ",")
	task.wait(3)
	local buttons = {}

	local function SetupButtonOption(button)
		if button:IsA("GuiButton") and button:FindFirstChild("SelectedCircle") then
			table.insert(buttons, button)

			if instance:GetAttribute("MultipleSelectionsAllowed") then
				local v2 = table.find(v, "All") ~= nil or table.find(v, button.Name) ~= nil
				button.SelectedCircle.Fill.Visible = not v2
				button.Activated:Connect(function()
					button.SelectedCircle.Fill.Visible = not button.SelectedCircle.Fill.Visible

					if button.Name == "All" then
						for _, v3 in pairs(buttons) do
							v3.SelectedCircle.Fill.Visible = button.SelectedCircle.Fill.Visible
						end
					elseif instance:FindFirstChild("All") then
						local v3 = true

						for _, v4 in pairs(buttons) do
							if not (v4.Name ~= "All" and v4.SelectedCircle.Fill.Visible) then
								continue
							end

							v3 = false
							break
						end

						instance.All.SelectedCircle.Fill.Visible = not v3
					end

					local names = {}

					for _, v3 in pairs(buttons) do
						if not v3.SelectedCircle.Fill.Visible then
							table.insert(names, v3.Name)
						end
					end

					instance:SetAttribute("SelectedItem", table.concat(names, ","))
				end)
			else
				local v2 = table.find(v, button.Name) ~= nil
				button.SelectedCircle.Fill.Visible = not v2
				button.Activated:Connect(function()
					instance:SetAttribute("SelectedItem", button.Name)

					for _, v3 in pairs(buttons) do
						v3.SelectedCircle.Fill.Visible = v3 ~= button
					end
				end)
			end
		end
	end

	instance.ChildAdded:Connect(SetupButtonOption)

	for _, child in pairs(instance:GetChildren()) do
		SetupButtonOption(child)
	end
end

CollectionService:GetInstanceAddedSignal("SelectionList"):Connect(SetupSelectionList)

for _, v in pairs(CollectionService:GetTagged("SelectionList")) do
	SetupSelectionList(v)
end