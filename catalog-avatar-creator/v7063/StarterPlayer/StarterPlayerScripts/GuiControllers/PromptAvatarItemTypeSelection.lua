local itemTypeSelection = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PromptAvatarItemTypeSelection"):WaitForChild("ItemTypeSelection")

function PromptSelection(p)
	itemTypeSelection.PromptText.Text = p.PromptText or "Select Asset Types"
	local v = (script:GetAttribute("PromptNumber") or 0) + 1
	script:SetAttribute("PromptNumber", v)
	script:SetAttribute(`Response{v}Completed`, false)
	local connections = {}
	local v2 = nil
	table.insert(connections, itemTypeSelection.ConfirmSelection.Activated:Connect(function()
		local bundleTypes = {}
		local avatarAssetTypes = {}

		for _, v3 in pairs(string.split(itemTypeSelection.List.BundleTypes:GetAttribute("SelectedOptions"), ",")) do
			local v4 = v3
			pcall(function()
				local v5 = Enum.BundleType[v4]
				table.insert(bundleTypes, v5)
			end)
		end

		for _, v3 in pairs(string.split(itemTypeSelection.List.AssetTypes:GetAttribute("SelectedOptions"), ",")) do
			local v4 = v3
			pcall(function()
				local v5 = Enum.AvatarAssetType[v4]
				table.insert(avatarAssetTypes, v5)
			end)
		end

		v2 = { AvatarAssetTypes = avatarAssetTypes, BundleTypes = bundleTypes }
		script:SetAttribute(`Response{v}Completed`, true)
	end))
	table.insert(connections, itemTypeSelection.Exit.Activated:Connect(function()
		v2 = nil
		script:SetAttribute(`Response{v}Completed`, nil)
	end))
	table.insert(connections, script:GetAttributeChangedSignal("PromptNumber"):Connect(function()
		v2 = nil
		script:SetAttribute(`Response{v}Completed`, true)
	end))
	itemTypeSelection.Visible = true
	script:GetAttributeChangedSignal(`Response{v}Completed`):Wait()
	itemTypeSelection.Visible = false

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	return v2
end

game.ReplicatedStorage.Events.PromptAvatarItemTypeSelection.OnInvoke = PromptSelection