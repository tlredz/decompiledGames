local DeeplinkHandler = {}
local CommunityStoresRemoteFunction = game.ReplicatedStorage.Events:WaitForChild("CommunityStoresRemoteFunction")
game.ReplicatedStorage.Events:WaitForChild("CommunityStoresRemoteEvent")
local parentModule = require(script.Parent)
local deeplinkedStoreSelection = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores"):WaitForChild("DeeplinkedStoreSelection")
local storesList = deeplinkedStoreSelection:WaitForChild("StoresList")
local ViewStoreHandler = require(script.Parent.ViewStoreHandler)

function DeeplinkHandler.DeeplinkToStore(_, owner: number)
	local v = CommunityStoresRemoteFunction:InvokeServer({
		Action = "SearchStores",
		Owner = owner,
		SortType = "Most Popular",
		BatchSize = 30
	})
	warn("Deeplink Get Stores Response Success:", v.Success)
	local result = v.Result or {}
	print("NumStores:", #result)

	if not (#result > 0) then
		print(7)
		return { Success = false, Message = "No stores were found by this creator." }
	end

	print(1)

	if #result == 1 then
		print(2)
		ViewStoreHandler:LoadStore(result[1].Id, "Deeplink", nil)
	else
		print(3)

		for _, guiObject in pairs(storesList.DisplayArea.PageHolder:GetChildren()) do
			if guiObject:IsA("GuiObject") then
				guiObject:Destroy()
			end
		end

		print(4)
		local success, result2 = pcall(function()
			return game.Players:GetNameFromUserIdAsync(owner)
		end)
		storesList.Header.HeaderText.Text = success and `{result2}'s Stores` or "Stores Shared To You"
		print(5)

		for k, v2 in pairs(result) do
			local storeButton = parentModule:CreateStoreButton(v2)
			storeButton.LayoutOrder = k
			storeButton.Parent = storesList.DisplayArea.PageHolder
			storeButton.Activated:Once(function()
				deeplinkedStoreSelection.Visible = false
			end)
		end

		deeplinkedStoreSelection.Visible = true
		print(6)
	end

	return { Success = true }
end

deeplinkedStoreSelection.Exit.Activated:Connect(function()
	deeplinkedStoreSelection.Visible = false
end)
return DeeplinkHandler