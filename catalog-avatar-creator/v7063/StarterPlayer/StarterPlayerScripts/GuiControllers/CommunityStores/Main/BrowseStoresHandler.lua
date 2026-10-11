local BrowseStoresHandler = {}
local CommunityStoresRemoteFunction = game.ReplicatedStorage.Events:WaitForChild("CommunityStoresRemoteFunction")
local parentModule = require(script.Parent)
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local LocalPlayer = game.Players.LocalPlayer
BATCH_SIZE = 30
local connections = {}
local frames = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores"):WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Frames")
local browseStores = frames:WaitForChild("BrowseStores")
local homePage = frames:WaitForChild("HomePage")

function BrowseStoresHandler:PerformSearch()
	browseStores.LoadingOverlay.Visible = true
	browseStores.NoResultsFound.Visible = false
	parentModule:DisplayFrame(browseStores)
	browseStores.List.CanvasPosition = Vector2.new()

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	connections = {}

	for _, guiObject in pairs(browseStores.List:GetChildren()) do
		if guiObject:IsA("GuiObject") then
			guiObject:Destroy()
		end
	end

	local text = string.gsub(browseStores.SearchBox.Text, "%s", "") ~= "" and browseStores.SearchBox.Text or nil
	local sortType = browseStores.SortType:GetAttribute("Value")

	if text then
		game.ReplicatedStorage.Events.SearchTrackingRemoteEvent:FireServer(text, "UGCStores")
	end

	local count = 0
	local v = true

	local function LoadNextBatch()
		if not v then
			return
		end

		v = false
		local searchBody = {
			BatchNumber = count + 1,
			BatchSize = BATCH_SIZE,
			SortType = sortType,
			FromStoreIds = 0,
			Name = 0
		}
		local fromStoreIds

		if sortType == "Favorited" then
			fromStoreIds = LocalPlayer:GetAttribute("FavoriteStores")
				and string.split(LocalPlayer:GetAttribute("FavoriteStores"), ",")

			if not fromStoreIds then
				fromStoreIds = {} or nil
			end
		end

		searchBody.FromStoreIds = fromStoreIds
		searchBody.Name = text
		local v2 = CommunityStoresRemoteFunction:InvokeServer({
			Action = "SearchStores",
			SearchBody = searchBody
		})

		if v2.Success then
			count += 1

			for k, v3 in pairs(v2.Result or {}) do
				local storeButton = parentModule:CreateStoreButton(v3)
				storeButton.LayoutOrder = (count - 1) * BATCH_SIZE + k
				storeButton.Parent = browseStores.List
			end

			if #v2.Result == 0 then
				if count == 1 then
					browseStores.NoResultsFound.Visible = true
				end

				return
			end
		else
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v2.Message)
		end

		v = true
	end

	LoadNextBatch()
	table.insert(connections, browseStores.List:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if math.round(browseStores.List.CanvasPosition.Y + browseStores.List.AbsoluteWindowSize.Y) == math.round(browseStores.List.AbsoluteCanvasSize.Y) then
			LoadNextBatch()
		end
	end))
	browseStores.LoadingOverlay.Visible = false
end

local text = nil
browseStores.SearchBox.Focused:Connect(function()
	text = browseStores.SearchBox.Text
end)
browseStores.SearchBox.FocusLost:Connect(function()
	if browseStores.SearchBox.Text ~= text then
		BrowseStoresHandler:PerformSearch()
	end
end)
homePage.SearchBox.FocusLost:Connect(function()
	browseStores.SearchBox.Text = homePage.SearchBox.Text
	homePage.SearchBox.Text = ""
	BrowseStoresHandler:PerformSearch()
end)
homePage.ViewFavoriteStores.Activated:Connect(function()
	if browseStores.SortType:GetAttribute("Value") == "Favorited" then
		BrowseStoresHandler:PerformSearch()
	else
		browseStores.SortType:SetAttribute("Value", "Favorited")
	end
end)
browseStores.SortType:GetAttributeChangedSignal("Value"):Connect(function()
	Analytics.Log("CommunityStore", {
		Action = "SortSelected",
		Source = tostring(browseStores.SortType:GetAttribute("Value"))
	})
	BrowseStoresHandler:PerformSearch()
end)
browseStores.Back.Activated:Connect(function()
	parentModule:DisplayFrame(homePage)
end)
return BrowseStoresHandler