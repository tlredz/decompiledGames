local LocalPlayer = game.Players.LocalPlayer
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local AssetButtonFactory = require(game.ReplicatedStorage.CatalogModule.AssetButtonFactory)
local FavoriteItemsModule = require(game.ReplicatedStorage.CatalogModule.FavoriteItemsModule)
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local CollectionService = game:GetService("CollectionService")
game:GetService("MarketplaceService")
local AvatarEditorService = game:GetService("AvatarEditorService")
local emotesV2 = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("EmotesV2")
local main = emotesV2:WaitForChild("Main")
local title = main:WaitForChild("Title")
local emotesList = main:WaitForChild("EmotesList")
local searchBox = main:WaitForChild("SearchBox")
local favoritesToggle = main:WaitForChild("FavoritesToggle")
local emptyMessage = main:WaitForChild("EmptyMessage")
local openEmotes = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("Right"):WaitForChild("OpenEmotes")
local ITEM_SET = require(game.ReplicatedStorage.Data.Projections.ITEM_SET)
local v = false
local count = 0
local count2 = 0
local v2 = {}
local connections = {}

local function CleanUp()
	count += 1
	table.clear(v2)

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	connections = {}

	for _, v3 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v3:Destroy()
	end

	emotesList.CanvasPosition = Vector2.new(0, 0)
	emptyMessage.Visible = false
end

local function StopEmotesAndPoses()
	local humanoid = LocalPlayer.Character.Humanoid
	local animator = humanoid:WaitForChild("Animator", 1) or Instance.new("Animator", humanoid)

	for _, v3 in pairs(animator:GetPlayingAnimationTracks()) do
		if v3:HasTag("Emote") then
			v3:Stop()
		end
	end
end

local function DisplayItem(p)
	local asset = AssetButtonFactory:CreateAsset(p)
	CollectionService:AddTag(asset, script:GetFullName())
	local clone

	if asset:GetAttribute("AssetButtonVersion") == 2 or asset:GetAttribute("AssetButtonVersion") == 3 then
		clone = asset.AssetImage.Options.Inspect:Clone()
		clone.Name = "Pose"
		clone.TextLabel.Text = "POSE"
		clone.ImageLabel.Image = "rbxassetid://9359746438"
		clone.ImageLabel.ImageTransparency = 0.25
		clone.Parent = asset.AssetImage.Options
		asset.AssetImage.Options.Inspect.Visible = false
	else
		clone = asset.AssetImage.Options.Row2.Buy:Clone()
		clone.LayoutOrder += 1
		clone.Name = "Pose"
		clone.Text = "POSE"
		clone.Parent = asset.AssetImage.Options
		local uiGridLayout = asset.AssetImage.Options.UIGridLayout
		uiGridLayout.CellPadding = UDim2.fromScale(0, 0.05)
		uiGridLayout.CellSize = UDim2.fromScale(0.9, 0.25)
	end

	clone.Activated:Connect(function()
		if not CatalogModule:EnsureR15("Emote poses only work on R15. Update your body type to R15 to use this pose.") then
			return
		end

		local v3 = game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "InsertEmoteAnimation",
			Id = p.Id,
			CheckBlacklist = true
		})

		if not v3 then
			return
		end

		StopEmotesAndPoses()
		local track = LocalPlayer.Character.Humanoid:LoadAnimation(v3)
		track.Name = `{p.Id or "N/A"}`
		track.Priority = Enum.AnimationPriority.Action
		track:AddTag("Emote")
		track:Play(0)
		track:AdjustSpeed(0)
		track.TimePosition = track.Length / 2

		if track.Length == 0 then
			task.defer(function()
				local lastTime = tick()

				repeat
					task.wait(0.05)
					track.TimePosition = track.Length / 2
				until track.Length > 0 or tick() - lastTime > 4
			end)
		end

		local moveDirectionChangedConnection = nil
		moveDirectionChangedConnection = LocalPlayer.Character.Humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(function()
			if LocalPlayer.Character.Humanoid.MoveDirection.Magnitude > 0.05 then
				moveDirectionChangedConnection:Disconnect()
				StopEmotesAndPoses()
			end
		end)
	end)
	asset.Parent = emotesList
end

local function AppendItems(options)
	for _, v3 in pairs(options or {}) do
		DisplayItem(v3)
	end
end

local function ConnectInfiniteScroll(callback) -- 2 equivalent calls inferred from this helper
	local v3 = true
	table.insert(connections, emotesList:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if
			math.round(emotesList.CanvasPosition.Y + emotesList.AbsoluteSize.Y) == math.round(emotesList.AbsoluteCanvasSize.Y)
			and v3
		then
			v3 = false
			callback()
			v3 = true
		end
	end))
end

function DisplayCatalogPages(object, p)
	CleanUp()
	local v3 = count
	AppendItems(p)
	AppendItems(object:GetCurrentPage())

	local function fn()
		if object.IsFinished then
			return
		end

		local success, result = pcall(function()
			object:AdvanceToNextPageAsync()
		end)

		if v3 == count then
			if success then
				AppendItems(object:GetCurrentPage())
			else
				warn("Emotes: failed to load the next page of emotes:", result)
			end
		end
	end

	ConnectInfiniteScroll(fn) -- inferred equivalent call
end

local function IsEmoteAnimation(p) -- 2 equivalent calls inferred from this helper
	return CatalogModule:GetAssetType(p.AssetType or p.AssetTypeId) == Enum.AssetType.EmoteAnimation
end

local function GetFavoriteEmotes(text: string?)
	local v3 = string.lower(text or "")
	local result = {}

	for _, v4 in pairs(FavoriteItemsModule:GetFavoriteItems(LocalPlayer)) do
		if not IsEmoteAnimation(v4) then -- inferred equivalent call
			continue
		end

		if not (v3 == "" or string.find(string.lower((tostring(v4.Name or ""))), v3, 1, true)) then
			continue
		end

		table.insert(result, v4)
	end

	return result
end

local function UpdateEmptyMessage() -- 2 equivalent calls inferred from this helper
	if not v then
		emptyMessage.Visible = false
		return
	end

	local v3 = #CollectionService:GetTagged(script:GetFullName()) > 0

	if searchBox.Text == "" then
		emptyMessage.Text = "No favorite emotes yet.\nTap the star on an emote to add it here."
	else
		emptyMessage.Text = `No favorite emotes match "{searchBox.Text}".`
	end

	emptyMessage.Visible = not v3
end

local function AppendNextFavoritesBatch()
	local v3 = {}

	for _ = 1, 30 do
		local v4 = table.remove(v2, 1)

		if not v4 then
			break
		end

		table.insert(v3, v4)
	end

	AppendItems(v3)
end

function DisplayFavoriteEmotes()
	CleanUp()
	v2 = GetFavoriteEmotes(searchBox.Text)
	AppendNextFavoritesBatch()
	UpdateEmptyMessage() -- inferred equivalent call
	ConnectInfiniteScroll(AppendNextFavoritesBatch) -- inferred equivalent call
end

task.spawn(function()
	local favoriteItems = LocalPlayer:WaitForChild("FavoriteItems")
	local v3 = false
	favoriteItems.ChildAdded:Connect(function(child)
		if v and not v3 and IsEmoteAnimation(child:GetAttributes()) then -- inferred equivalent call
			v3 = true
			task.defer(function()
				v3 = false

				if v then
					DisplayFavoriteEmotes()
				end
			end)
		end
	end)
	favoriteItems.ChildRemoved:Connect(function(child)
		if not v then
			return
		end

		local id = child:GetAttribute("Id")

		if id == nil then
			return
		end

		for _, v4 in pairs(CollectionService:GetTagged(script:GetFullName())) do
			if v4:GetAttribute("Id") == id then
				v4:Destroy()
			end
		end

		for i = #v2, 1, -1 do
			if v2[i].Id == id then
				table.remove(v2, i)
			end
		end

		UpdateEmptyMessage() -- inferred equivalent call
	end)
end)

function LoadResults()
	if v then
		DisplayFavoriteEmotes()
		return
	end

	local catalogSearchParams = CatalogSearchParams.new()
	catalogSearchParams.AssetTypes = { Enum.AvatarAssetType.EmoteAnimation }
	catalogSearchParams.SearchKeyword = searchBox.Text
	catalogSearchParams.IncludeOffSale = true
	local v3 = {}
	pcall(function()
		v3 = ITEM_SET:FilterAssetTypeAndName(Enum.AssetType.EmoteAnimation, catalogSearchParams.SearchKeyword)
	end)
	count2 += 1
	local v4 = count2
	local v5 = count
	local success, result = pcall(function()
		return AvatarEditorService:SearchCatalog(catalogSearchParams)
	end)

	if v4 ~= count2 or v5 ~= count or v then
		return
	end

	if success then
		DisplayCatalogPages(result, v3)
	else
		warn("Emotes: catalog search failed:", result)
	end
end

main:GetPropertyChangedSignal("Visible"):Once(LoadResults)

function SetShowingFavorites(flag: boolean)
	v = flag
	favoritesToggle.Image = favoritesToggle:GetAttribute(flag and "FavoritedImage" or "UnfavoritedImage")
		or favoritesToggle.Image
	title.Text = flag and "Favorites" or "Emotes"
	searchBox.Text = ""
	searchBox.PlaceholderText = flag and "Search Favorites..." or "Search Emotes..."
	CleanUp()
	LoadResults()
end

favoritesToggle.Activated:Connect(function()
	SetShowingFavorites(not v)
end)
local text = searchBox.Text
searchBox.Focused:Connect(function()
	text = searchBox.Text
end)
searchBox.FocusLost:Connect(function()
	if searchBox.Text ~= text then
		LoadResults()
	end
end)
local v3 = false

function ToggleOpen(p)
	if p == nil then
		v3 = not v3
	else
		v3 = p
	end

	if v3 then
		Transitions.ShowPanel(main)
	else
		Transitions.HidePanel(main)
	end

	if v3 then
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(emotesV2)
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(
			false,
			{ "Undo", "Redo", "ItemRemoval", "PurchaseOutfit", "ShoppingCart" },
			false,
			nil
		)
		LocalPlayer.CameraMinZoomDistance = 5
	else
		LocalPlayer.CameraMinZoomDistance = 0.5
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
	end
end

openEmotes.Activated:Connect(function()
	ToggleOpen()
end)
main.Exit.Activated:Connect(function()
	ToggleOpen(false)
end)
game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if p ~= emotesV2 and v3 then
		ToggleOpen(false)
	end
end)