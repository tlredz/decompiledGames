local Main = {}
require(game.ReplicatedStorage.CatalogModule)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
game:GetService("MarketplaceService")
local AvatarEditorService = game:GetService("AvatarEditorService")
local LocalPlayer = game.Players.LocalPlayer
local communityStores = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores")
local scriptTemplates = communityStores:WaitForChild("ScriptTemplates")
local holder = communityStores:WaitForChild("Holder")
local main = holder:WaitForChild("Main")
local frames = main:WaitForChild("Frames")
local prompts = main:WaitForChild("Prompts")
local viewStore = frames:WaitForChild("ViewStore")
viewStore:WaitForChild("Header")
viewStore:WaitForChild("StoreLayout")
local deeplinkedStoreSelection = communityStores:WaitForChild("DeeplinkedStoreSelection")

function Main:DisplayFrame(p)
	for _, guiObject in pairs(frames:GetChildren()) do
		if guiObject:IsA("GuiObject") then
			guiObject.Visible = guiObject == p or guiObject.Name == p
		end
	end
end

function Main.DisplayPrompt(_, p)
	for _, guiObject in pairs(prompts:GetChildren()) do
		if guiObject:IsA("GuiObject") then
			guiObject.Visible = guiObject == p or guiObject.Name == p
		end
	end
end

function Main.FilterString(_, str: string, maxTries: number?)
	local success, result = pcall(function()
		return game.ReplicatedStorage.Events.CommunityOutfitsRemote:InvokeServer({
			Action = "FilterString",
			String = str,
			MaxTries = maxTries
		})
	end)
	return success and result or nil
end

function Main.CreateStoreButton(_, data, callback, text: string?)
	local clone = scriptTemplates.Assets.StoreButton:Clone()
	clone.Name = data.Id
	clone.StoreImage.Image = (data.Image ~= 0 and tonumber(data.Image) and true or false)
		and `rbxthumb://type={data.ImageType or "Asset"}&id={data.Image}&w=150&h=150`
		or `rbxthumb://type=AvatarHeadShot&id={data.Owner}&w=150&h=150`
	clone.StoreInfo.StoreName.Text = ""
	task.defer(function()
		if data.Name == data.OwnerName or data.Name == `{data.OwnerName}'s Store` then
		end

		local name = data.Name
		clone.StoreInfo.StoreName.Text = name
	end)
	local v

	if
		data.Ratings == nil
		or tonumber(data.Ratings.OutOfTotalStars) == nil
		or tonumber(data.Ratings.Count) == nil
		or data.Ratings.OutOfTotalStars == 0
	then
		v = 100
	else
		local totalStars = tonumber(data.Ratings.TotalStars)
		local outOfTotalStars = data.Ratings.OutOfTotalStars
		v = math.floor((totalStars - data.Ratings.Count) / (outOfTotalStars - data.Ratings.Count) * 100)
	end

	clone.StoreInfo.Stats.Rating.TextLabel.Text = `{v}%`
	clone.StoreInfo.Stats.Visits.TextLabel.Text = not data.Visits and "-"
		or NumbersUtil:ShortenNumberWithSuffix(data.Visits)
		or "-"

	if not data.Published then
		local clone2 = scriptTemplates.Assets.StoreButtonRedBanner:Clone()
		clone2.TextLabel.Text = "UNPUBLISHED"
		clone2.Parent = clone.StoreImage
	end

	if data.Banned then
		local clone2 = scriptTemplates.Assets.StoreButtonRedBanner:Clone()
		clone2.TextLabel.Text = "BANNED"
		clone2.Parent = clone.StoreImage
	end

	if text then
		local clone2 = scriptTemplates.Assets.StoreButtonRedBanner:Clone()
		clone2.TextLabel.Text = text
		clone2.Parent = clone.StoreImage
	end

	clone.Activated:Connect(function()
		if callback then
			return callback(clone)
		end

		if data.Banned then
			return game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
				`This store has been banned. Reason: {data.BanReason or "N/A"}`,
				7.5
			)
		end

		local trafficSource

		if clone:IsDescendantOf(frames.BrowseStores) then
			trafficSource = "SearchResults"
		elseif clone:IsDescendantOf(frames.CreateStoreSplashScreen.DisplayParts.Part1.MyStores.List) then
			trafficSource = "MyStoresList"
		elseif clone:IsDescendantOf(frames.HomePage.List) then
			trafficSource = "HomePage"
		elseif clone:IsDescendantOf(deeplinkedStoreSelection) then
			trafficSource = "Deeplink"
		else
			trafficSource = "Unknown"
		end

		if data.SponsorId then
			trafficSource ..= "Sponsor"
		end

		game.ReplicatedStorage.Events.CommunityStoresBindableEvent:Fire({
			Action = "LoadStore",
			Id = data.Id,
			TrafficSource = trafficSource,
			SponsorId = data.SponsorId
		})
	end)
	return clone
end

local v = table.find({
	135327778,
	345723507,
	14292629,
	51460411,
	456304941,
	242653495,
	1724096533,
	560921804,
	59357152,
	21063444,
	35991964,
	2483848948,
	6663203,
	391760399,
	222114698,
	328744005,
	111369505,
	1285913618,
	45907101,
	18714963,
	36841781,
	51067635,
	50434605,
	2536382818,
	220605390
}, LocalPlayer.UserId) ~= nil

function Main.CanCreateStoreEligibilityCheck(_, flag: boolean?)
	if v then
		return true
	end

	local total = 0
	local catalogSearchParams = CatalogSearchParams.new()
	catalogSearchParams.CreatorName = LocalPlayer.Name
	catalogSearchParams.SortType = Enum.CatalogSortType.Bestselling
	catalogSearchParams.MinPrice = 1
	catalogSearchParams.Limit = 30
	local success, result = pcall(function()
		print("ProfileItems:")
		local currentPage = AvatarEditorService:SearchCatalog(catalogSearchParams):GetCurrentPage()
		total += #currentPage

		if total < 30 and flag then
			local GroupService = game:GetService("GroupService")

			for _, v2 in pairs(GroupService:GetGroupsAsync(LocalPlayer.UserId)) do
				if not (v2.Rank >= 250) then
					continue
				end

				catalogSearchParams.CreatorName = v2.Name
				catalogSearchParams.CreatorType = Enum.CreatorTypeFilter.Group
				local success, result = pcall(function()
					local AvatarEditorService2 = game:GetService("AvatarEditorService")
					return AvatarEditorService2:SearchCatalog(catalogSearchParams):GetCurrentPage()
				end)

				if not success then
					continue
				end

				total += #result

				if total > 30 then
					break
				end
			end
		end
	end)

	if not success then
		warn("Error:", result)
		return false, "Error checking your group items. Please try again."
	end

	if total >= 30 then
		print("Num Items:", total)
		v = true
		return true
	else
		return false, `You need {30} on-sale avatar items in order to publish. You currently have {total}`
	end
end

holder.Visible = false
Main:DisplayFrame(frames.HomePage)
local visible = false

function Main:ToggleOpen(p)
	if p == nil then
		visible = not visible
	else
		visible = p
	end

	holder.Visible = visible
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(
		not visible,
		{ "Undo", "Redo", "ItemRemoval", "PurchaseOutfit", "ShoppingCart" },
		true
	)

	if visible then
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(communityStores)
	end
end

local openUGCStores = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopCentre"):WaitForChild("OpenUGCStores")
openUGCStores.Visible = false
openUGCStores.Activated:Connect(function()
	Main:ToggleOpen()
end)
holder.Main.Exit.Activated:Connect(function()
	if frames.Loading.Visible then
		Main:DisplayFrame(frames.HomePage)
	else
		Main:ToggleOpen(false)
	end
end)
openUGCStores.Visible = true
game.ReplicatedStorage.Events.CommunityStoresRemoteEvent.OnClientEvent:Connect(function(p)
	if p.Action == "UGCStoresPublicityChanged" then
		openUGCStores.Visible = p.IsPublic
	end
end)
return Main