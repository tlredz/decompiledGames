local LocalPlayer = game.Players.LocalPlayer
local communityOutfits = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityOutfits")
local scriptTemplates = communityOutfits:WaitForChild("ScriptTemplates")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
game:GetService("StarterGui")
game:GetService("TextService")
game:GetService("Chat")
local RunService = game:GetService("RunService")
game:GetService("GuiService")
game:GetService("PolicyService")
local UserInputService = game:GetService("UserInputService")
game:GetService("AvatarEditorService")
local Configs = require(game.ReplicatedStorage.Configs)
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local HumanoidDescriptionItemsList = require(game.ReplicatedStorage.CatalogModule.AssetButtonFactory.HumanoidDescriptionItemsList)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local ItemBlacklistModule = require(game.ReplicatedStorage.CatalogModule.ItemBlacklistModule)
local OutfitSerializationFunctions = require(game.ReplicatedStorage.OutfitSerializationFunctions)
local SponsoredOutfitsHandler = require(script.SponsoredOutfitsHandler)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local CommunityOutfitsRemote = game.ReplicatedStorage.Events:WaitForChild("CommunityOutfitsRemote")
local CommunityOutfitsRemoteEvent = game.ReplicatedStorage.Events:WaitForChild("CommunityOutfitsRemoteEvent")
local CommunityOutfitPurchaseAttributionRemoteEvent = game.ReplicatedStorage.Events:WaitForChild("CommunityOutfitPurchaseAttributionRemoteEvent")
local nows = {}

local function SendAttributionSignal(p: string, p2) -- 2 equivalent calls inferred from this helper
	local now = os.clock()

	if nows[p] and now - nows[p] < 5 then
		return
	end

	nows[p] = now
	CommunityOutfitPurchaseAttributionRemoteEvent:FireServer(p2)
end

function NotifyOutfitSavedToRoblox(data)
	if not (data and data.Id) then
		return
	end

	SendAttributionSignal("Saved:" .. data.Id, { -- inferred equivalent call
		Action = "SavedToRoblox",
		OutfitId = data.Id,
		Creator = data.Creator,
		Items = data.Items
	})
end

function NotifyOutfitItemClicked(p, itemId)
	if not (p and p.Id and itemId) then
		return
	end

	SendAttributionSignal(`Item:{p.Id}:{itemId}`, { -- inferred equivalent call
		Action = "ItemClicked",
		OutfitId = p.Id,
		Creator = p.Creator,
		ItemId = itemId
	})
end

local CommunityOutfitsAdminAPIRemote = game.ReplicatedStorage.Events:WaitForChild("CommunityOutfitsAdminAPIRemote")
local CommunityOutfitsOutfitNameMaxCharacters = Configs.CommunityOutfitsOutfitNameMaxCharacters
local attributes = game.ReplicatedStorage.Configs.CustomOutfitCodes:GetAttributes()
local v = {}
local v2 = nil
local batchItemDetails = {}
local v3 = {}
local userId = nil
local text = nil
local text2 = nil
local selected = nil
local rigType2 = nil
local selected2 = nil
local clones = {}

for k, attribute in pairs(attributes) do
	v[attribute] = k
end

local v4 = 0
local openCommunityOutfits = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("Left"):WaitForChild("OpenCommunityOutfits")
local holder = communityOutfits:WaitForChild("Holder")
local main = holder:WaitForChild("Main")
local avatarPreview = holder:WaitForChild("AvatarPreview")
local equippedItems = holder:WaitForChild("EquippedItems")
local shortcutMenu = holder:WaitForChild("ShortcutMenu")
local publishOutfitConfirmation = holder:WaitForChild("PublishOutfitConfirmation")
local outfitsList = main:WaitForChild("OutfitsList")
local topLeft = main:WaitForChild("TopLeft")
local searchBox = topLeft:WaitForChild("SearchBox")
local loadingOverlay = main:WaitForChild("LoadingOverlay")
local loadingNextPageCircles = main:WaitForChild("LoadingNextPageCircles")
local categorySelection = main:WaitForChild("CategorySelection")
local searchOptions = main:WaitForChild("SearchOptions")

local function OutfitAnalyticsSource(p) -- 6 equivalent calls inferred from this helper
	if typeof(p) == "table" and p.SponsorId then
		return "Sponsored"
	end

	return (tostring(categorySelection:GetAttribute("Value") or "Unknown"))
end

local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local appliedSearchOptionsQuickRelease = main:WaitForChild("AppliedSearchOptionsQuickRelease")
local viewOutfitDetails = main:WaitForChild("ViewOutfitDetails")
local outfitDetails = viewOutfitDetails:WaitForChild("List"):WaitForChild("OutfitDetails")
local comments = viewOutfitDetails.List:WaitForChild("Comments")
local moreOutfitsBySameCreator = viewOutfitDetails.List:WaitForChild("MoreOutfitsBySameCreator")
local previousVersions = viewOutfitDetails.List:WaitForChild("PreviousVersions")
local beneathOutfitDetails = viewOutfitDetails.List:WaitForChild("BeneathOutfitDetails")
local outfitStats = beneathOutfitDetails:WaitForChild("OutfitStats")
local outfitCode = beneathOutfitDetails:WaitForChild("OutfitCode")
local homeScreen = main:WaitForChild("HomeScreen")
local backToHome = topLeft:WaitForChild("BackToHome")
local bottomLeftButtons = main:WaitForChild("BottomLeftButtons")
local bottomRightButtons = main:WaitForChild("BottomRightButtons")
local publishOutfit = bottomLeftButtons:WaitForChild("PublishOutfit")
local openSearchOptions = bottomRightButtons:WaitForChild("OpenSearchOptions")
local v5 = false
warn("Recommended Community Outfits Enabled:", RunService:IsStudio())
categorySelection.OptionsHolder.OptionsList.Recommended.Visible = RunService:IsStudio()

function MakeSureNPCDoesntHaveHalfDefaultClothing(instance, p)
	local shirt = instance:FindFirstChildOfClass("Shirt")
	local pants = instance:FindFirstChildOfClass("Pants")
	local v6 = shirt and string.match(shirt.ShirtTemplate, "%d+$") == "855777285"

	if pants and string.match(pants.PantsTemplate, "%d+$") == "867826313" then
		CatalogModule:ApplyDefaultClothing(p)

		if v6 then
			p.Shirt = 0
		end

		instance.Humanoid:ApplyDescription(p, Enum.AssetTypeVerification.Always)
	end
end

function ToggleOpen(visible)
	if visible == nil then
		holder.Visible = not holder.Visible
	else
		holder.Visible = visible
	end

	if holder.Visible then
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(communityOutfits)
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(false, { "Undo", "Redo" }, true)
	else
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
		game.Lighting.Blur.Enabled = false
		local v6 = v2
		v2 = nil

		if v6 and v6.Parent then
			v6.Visible = true
			game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(false, { "Undo", "Redo" }, true)
		end
	end
end

openCommunityOutfits.Activated:Connect(function()
	if not holder.Visible then
		v2 = nil
	end

	ToggleOpen()
end)
main.Exit.Activated:Connect(function()
	ToggleOpen(false)
end)
CommunityOutfitsRemoteEvent.OnClientEvent:Connect(function(p)
	if p.Action == "CloseMenu" then
		ToggleOpen(false)
	end
end)

function GetTimeFromSeconds(p, p2)
	if p <= 4 then
		return "Just Now"
	end

	local v6 = p % 60
	local v7 = math.floor(p / 60) % 60
	local v8 = math.floor(p / 3600) % 24
	local v9 = math.floor(p / 86400)
	local v10 = {}

	if v9 > 0 then
		table.insert(v10, NumbersUtil:addComas(v9) .. " day" .. (v9 == 1 and "" or "s"))
	end

	if v9 <= 3 and v8 > 0 then
		table.insert(v10, v8 .. " hour" .. (v8 == 1 and "" or "s"))
	end

	if v7 > 0 and v9 <= 0 then
		table.insert(v10, v7 .. " minute" .. (v7 == 1 and "" or "s"))
	end

	if (v6 > 0 or v7 <= 0) and v9 <= 0 and v8 <= 0 then
		table.insert(v10, v6 .. " sec" .. (v6 == 1 and "" or "s"))
	end

	return table.concat(v10, ", ") .. (p2 and "" or " ago")
end

function GetUsernameFromUserId(p)
	local success, result = pcall(function()
		return game.Players:GetNameFromUserIdAsync(p)
	end)
	return success and result or "N/A", success
end

function GetUserInfoFromUserId(id: number)
	local success, result = pcall(function()
		local UserService = game:GetService("UserService")
		return UserService:GetUserInfosByUserIdsAsync({ id })
	end)
	return success and result[1] or {
		HasVerifiedBadge = false,
		Id = id,
		Username = "N/A",
		DisplayName = "N/A"
	}
end

function FilterString(value)
	if value:lower() == ("Unnamed Outfit"):lower() then
		return "Unnamed Outfit"
	end

	return (CommunityOutfitsRemote:InvokeServer({ Action = "FilterString", String = value }))
end

local function PromptBanOutfit(outfitInfo, humanoidDescription, fn)
	ModalPrompt.Prompt({
		Title = "Ban outfit?",
		Text = "Ban this community outfit?",
		HumanoidDescription = humanoidDescription,
		RigType = Enum.HumanoidRigType[outfitInfo.RigType or "R15"],
		Buttons = {
			{ Text = "Cancel" },
			{
				Text = "Ban",
				OnClick = function()
					local v6 = CommunityOutfitsAdminAPIRemote:InvokeServer({
						Action = "BanOutfit",
						Id = outfitInfo.Id,
						OutfitInfo = outfitInfo
					})

					if v6 then
						game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
							"<font color=\"#00ff00\">[Success]:</font> Outfit has been <font color=\"#ff0000\">banned</font> successfully!",
							2
						)
					else
						game.ReplicatedStorage.Events.ClientPopupMessage:Fire("An error occurred whilst banning this outfit. Please try again.")
					end

					if fn then
						fn(v6 == true)
					end
				end
			}
		}
	})
end

local function PromptUnbanOutfit(outfitInfo, humanoidDescription, callback)
	ModalPrompt.Prompt({
		Title = "Unban outfit?",
		Text = "Are you sure you would like to unban this outfit?",
		HumanoidDescription = humanoidDescription,
		RigType = Enum.HumanoidRigType[outfitInfo.RigType or "R15"],
		Buttons = {
			{ Text = "Cancel" },
			{
				Text = "Unban",
				OnClick = function()
					local v6 = CommunityOutfitsAdminAPIRemote:InvokeServer({
						Action = "ApproveOutfit",
						Id = outfitInfo.Id,
						OutfitInfo = outfitInfo
					})

					if v6 then
						game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
							"<font color=\"#00ff00\">[Success]:</font> Outfit has been <font color=\"#00ff00\">unbanned</font> successfully!",
							3
						)
					else
						game.ReplicatedStorage.Events.ClientPopupMessage:Fire("An error occurred whilst unbanning this outfit. Please try again.")
					end

					if callback then
						callback(v6 == true)
					end
				end
			}
		}
	})
end

viewOutfitDetails.Visible = false
local v6 = {}

function ExitViewOutfitDetailsScreen()
	for _, v7 in pairs(CollectionService:GetTagged(script:GetFullName() .. ":ViewOutfitDetailsFrame")) do
		v7:Destroy()
	end

	for _, button in pairs(outfitDetails.Info.ItemsList:GetChildren()) do
		if button:IsA("GuiButton") then
			button:Destroy()
		end
	end

	for _, connection in pairs(v6) do
		connection:Disconnect()
	end

	v6 = {}
	viewOutfitDetails.Visible = false
end

local v7 = nil
HumanoidDescriptionItemsList:Setup(
	outfitDetails.Info.ItemsList,
	outfitDetails.ViewportHolder.Holder,
	outfitDetails.Info.Price.Amount,
	"<PRICE>",
	{
		DontShowEquippedCheckmark = true,
		OnAssetButtonCreated = function(folder, p)
			local v8 = v7

			local function OnAssetInteractedWith()
				NotifyOutfitItemClicked(v8, p.Id)
			end

			folder.Activated:Connect(OnAssetInteractedWith)

			for _, button in pairs(folder:GetDescendants()) do
				if button:IsA("GuiButton") then
					button.Activated:Connect(OnAssetInteractedWith)
				end
			end

			folder.DescendantAdded:Connect(function(button)
				if button:IsA("GuiButton") then
					button.Activated:Connect(OnAssetInteractedWith)
				end
			end)
		end
	}
)

function ViewOutfitDetails(state, p)
	v7 = state
	Analytics.Log("CommunityOutfit", { Action = "Viewed", Source = OutfitAnalyticsSource(state) }) -- inferred equivalent call
	task.defer(function()
		if state.SponsorId then
			CommunityOutfitsRemote:InvokeServer({
				Action = "OnCommunityOutfitViewed",
				OutfitInfo = state
			})
		end
	end)
	ExitViewOutfitDetailsScreen()
	viewOutfitDetails.List.CanvasPosition = Vector2.new(0, 0)
	viewOutfitDetails.Visible = true
	local humanoidDescription = p or OutfitSerializationFunctions:CreateHumanDescFromPropertyValues(state.Items)
	CatalogModule:ValidateHumanDesc(humanoidDescription)
	local now = os.time()
	local dictionary = CatalogModule:ToDictionary(LocalPlayer.Character.Humanoid:GetAppliedDescription())
	local rigType = LocalPlayer.Character.Humanoid.RigType
	outfitDetails.Info.OutfitName.Text = ""
	outfitDetails.Info.Creator.TextBox.Text = ""
	outfitDetails.Info.Creator.ImageLabel.Image = "rbxthumb://type=AvatarHeadShot&id=" .. state.Creator .. "&w=150&h=150"
	moreOutfitsBySameCreator.Title.Text = "More Outfits"
	local v8 = ""
	local v9 = ""
	task.defer(function()
		v8 = FilterString(state.Name)
		outfitDetails.Info.OutfitName.Text = v8 or "[Error Filtering Outfit Name]"
		v9 = GetUsernameFromUserId(state.Creator)
		outfitDetails.Info.Creator.TextBox.Text = "by " .. v9
		moreOutfitsBySameCreator.Title.Text = "More Outfits by " .. v9
		local text3 = outfitDetails.Info.Creator.TextBox.Text
		table.insert(v6, outfitDetails.Info.Creator.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
			outfitDetails.Info.Creator.TextBox.Text = text3
		end))

		local function SelectUsernameOnTextBox()
			if outfitDetails.Info.Creator.TextBox.CursorPosition == -1 then
				return
			end

			outfitDetails.Info.Creator.TextBox.SelectionStart = 4
			outfitDetails.Info.Creator.TextBox.CursorPosition = #outfitDetails.Info.Creator.TextBox.Text + 1
		end

		table.insert(
			v6,
			outfitDetails.Info.Creator.TextBox:GetPropertyChangedSignal("CursorPosition"):Connect(SelectUsernameOnTextBox)
		)
		table.insert(
			v6,
			outfitDetails.Info.Creator.TextBox:GetPropertyChangedSignal("SelectionStart"):Connect(SelectUsernameOnTextBox)
		)
	end)
	outfitDetails.ViewportHolder.Holder:ClearAllChildren()
	task.defer(function()
		local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(
			humanoidDescription,
			Enum.HumanoidRigType[state.RigType or "R15"]
		)
		CollectionService:AddTag(draggableVPFNPC, script:GetFullName() .. ":ViewOutfitDetailsFrame")
		draggableVPFNPC.Parent = outfitDetails.ViewportHolder.Holder
		local parent = draggableVPFNPC:FindFirstChildWhichIsA("Humanoid", true).Parent
		MakeSureNPCDoesntHaveHalfDefaultClothing(parent, humanoidDescription)
	end)

	for _, button in pairs(outfitDetails.Info.ItemsList:GetChildren()) do
		if button:IsA("GuiButton") then
			button:Destroy()
		end
	end

	outfitDetails.Info.Price.Amount.Text = ""
	task.defer(function()
		local equippedAssetIds = CatalogModule:GetEquippedAssetIds(humanoidDescription)
		local outfitPrice, _, includesOffsaleItems = CatalogModule:CalculateOutfitPrice(humanoidDescription)

		if state.Price ~= outfitPrice or includesOffsaleItems ~= state.IncludesOffsaleItems then
			CommunityOutfitsRemote:InvokeServer({
				Action = "UpdateOutfitPrice",
				OutfitInfo = state,
				AssetIds = equippedAssetIds,
				TotalPrice = outfitPrice,
				IncludesOffsaleItems = includesOffsaleItems
			})
		end
	end)
	local activatedConnection = outfitDetails.Info.Price.SaveToRoblox.Activated:Connect(function()
		holder.Visible = false
		NotifyOutfitSavedToRoblox(state)
		game.ReplicatedStorage.Events.ClientSaveOutfitToRoblox:Fire(
			humanoidDescription,
			{ holder },
			Enum.HumanoidRigType[state.RigType or "R15"],
			nil,
			true
		)
	end)
	table.insert(v6, activatedConnection)
	local wear = outfitDetails:WaitForChild("Wear")
	wear.Text = "Wear"
	local activatedConnection2 = wear.Activated:Connect(function()
		if wear.Text == "Wear" then
			wear.Text = "Take Off"
			CommunityOutfitsRemote:InvokeServer({
				Action = "WearCommunityOutfit",
				OutfitInfo = state
			})
			Analytics.Log("CommunityOutfit", {
				Action = "TriedOn",
				Source = OutfitAnalyticsSource(state) -- inferred equivalent call
			})
			Analytics.Log("OutfitLoaded", {
				Source = "CommunityOutfit",
				Items = Analytics.ItemsBucket(humanoidDescription)
			})
		elseif wear.Text == "Take Off" then
			wear.Text = "Wear"
			game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "CreateAndWearHumanoidDescription",
				Properties = dictionary,
				RigType = rigType
			})
		end
	end)
	table.insert(v6, activatedConnection2)
	local v10 = math.abs(os.time() - state.Created)
	outfitStats.Text = ("✨ Worn by " .. NumbersUtil:addComas(state.Trys or 0) .. (not state.TrysAwaitingApproval and "" or ` + {NumbersUtil:addComas(state.TrysAwaitingApproval)}` or "") .. " players\n📆 Published " .. DateTime.fromUnixTimestamp(state.Created):FormatLocalTime(
		"llll",
		LocalPlayer.LocaleId
	) .. " (" .. GetTimeFromSeconds(v10) .. ")") .. (not state.LastUpdated and "" or `\n🔄 Updated {DateTime.fromUnixTimestamp(state.LastUpdated):FormatLocalTime("llll", LocalPlayer.LocaleId)} ({GetTimeFromSeconds((math.abs(os.time() - state.LastUpdated)))})` or "")

	local function DisplayOutfitCode(p2: number)
		outfitCode.Visible = true
		outfitCode.Generate.Visible = p2 == nil
		outfitCode.CodeDisplay.Visible = p2 ~= nil
		local v11 = tonumber(p2) and string.format("%X", p2) or "[N/A]"
		outfitCode.CodeDisplay.Text = v[string.upper(v11)] or v11
	end

	DisplayOutfitCode(state.OutfitCode)

	if not state.OutfitCode then
		local v11 = true
		local activatedConnection3 = nil
		activatedConnection3 = outfitCode.Generate.Activated:Connect(function()
			if not v11 then
				return
			end

			v11 = false
			task.delay(1, function()
				v11 = true
			end)
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Generating Outfit Code..", 2)
			local outfitCode2 = CommunityOutfitsRemote:InvokeServer({
				Action = "GenerateOutfitCode",
				OutfitId = state.Id
			})

			if outfitCode2 == "OnCooldown" then
				return
			end

			if not outfitCode2 then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]</font> Failed to generate new outfit code. Please retry again later.")
				return
			end

			DisplayOutfitCode(outfitCode2)
			state.OutfitCode = outfitCode2
			activatedConnection3:Disconnect()
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
				"<font color=\"#00ff00\">[Success]</font> You can now share this outfit using the code: <font color=\"#ff00ff\">" .. outfitCode.CodeDisplay.Text .. "</font>",
				7
			)
		end)
		table.insert(v6, activatedConnection3)
	end

	local function Update_VOD_Frame_FavoriteButtonImage(p2) -- 2 equivalent calls inferred from this helper
		outfitDetails.FavoriteButton.Image = p2 and outfitDetails.FavoriteButton:GetAttribute("FavoritedImage")
			or outfitDetails.FavoriteButton:GetAttribute("UnfavoritedImage")
	end

	Update_VOD_Frame_FavoriteButtonImage(string.find( -- inferred equivalent call
		LocalPlayer:GetAttribute("FavoriteCommunityOutfits") or "",
		state.Id
	) ~= nil)
	local activatedConnection3 = outfitDetails.FavoriteButton.Activated:Connect(function()
		local v11 = CommunityOutfitsRemote:InvokeServer({
			Action = "ToggleCommunityOutfitFavorited",
			OutfitId = state.Id
		})
		Update_VOD_Frame_FavoriteButtonImage(v11) -- inferred equivalent call
		Analytics.Log("CommunityOutfit", {
			Action = v11 and "Favorited" or "Unfavorited",
			Source = OutfitAnalyticsSource(state) -- inferred equivalent call
		})
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v11 and "Added to favorites!" or "Removed from favorites.")
	end)
	table.insert(v6, activatedConnection3)
	viewOutfitDetails.List.Comments.Visible = not state.CommentsDisabled
	viewOutfitDetails.List.CommentsDisabled.Visible = state.CommentsDisabled

	if viewOutfitDetails.List.Comments.Visible then
		local count = 0

		local function DisplayComment(data, p2)
			local clone = scriptTemplates.OutfitComment:Clone()
			clone.ProfilePicture.Image = "rbxthumb://type=AvatarHeadShot&id=" .. data.Author .. "&w=150&h=150"
			clone.Body.Author.Text = data.AuthorName or GetUsernameFromUserId(data.Author)
			clone.LayoutOrder = p2 or clone.LayoutOrder
			clone.Body.Comment.Text = ""
			task.defer(function()
				local text3 = data.Text or "[Error Filtering Comment]"
				clone.Body.Comment.Text = text3
			end)
			local dateTime = DateTime.fromIsoDate(data.Timestamp)
			local v11 = DateTime.now().UnixTimestamp - dateTime.UnixTimestamp
			clone.Body.Timestamp.Text = dateTime:FormatLocalTime("DD MMM YYYY | hh:mm A", LocalPlayer.LocaleId) .. " (" .. GetTimeFromSeconds(v11) .. ")"
			CollectionService:AddTag(clone, script:GetFullName() .. ":ViewOutfitDetailsFrame")
			clone.Parent = comments
			comments.NoCommentsMessage.Visible = false
		end

		local batchNumber = 0
		local v11 = true
		local v12 = false

		local function LoadMoreComments()
			if not v11 or v12 then
				return
			end

			v11 = false
			batchNumber += 1
			local v13 = CommunityOutfitsRemote:InvokeServer({
				Action = "GetOutfitComments",
				BatchNumber = batchNumber,
				BatchSize = 12,
				OutfitId = state.Id,
				PostedBefore = now
			})
			local v14 = not v13.Success and {} or v13.Comments or {}

			if v13.Success then
				v12 = #v14 < 12
				comments.LoadMoreComments.Visible = not v12

				for _, v15 in pairs(v14) do
					count += 1
					task.defer(DisplayComment, v15, count)
				end

				task.delay(0.75, function()
					v11 = true
				end)
				return v14
			else
				batchNumber -= 1
				v11 = true

				if v13.Message then
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v13.Message, v13.MessageDuration)
				end
			end
		end

		task.defer(function()
			local v13 = LoadMoreComments() or {}
			comments.NoCommentsMessage.Visible = #v13 == 0
		end)
		local activatedConnection4 = comments.LoadMoreComments.LoadMore.Activated:Connect(LoadMoreComments)
		table.insert(v6, activatedConnection4)
		comments.WriteComment.TextBox.Text = ""
		comments.WriteComment.CharactersRemaining.Visible = false
		local textChangedConnection = comments.WriteComment.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
			local v13 = 200 - #comments.WriteComment.TextBox.Text
			comments.WriteComment.CharactersRemaining.Text = v13 .. "/" .. 200 .. " characters remaining"
			comments.WriteComment.CharactersRemaining.Visible = true
			comments.WriteComment.CharactersRemaining.TextColor3 = v13 < 0 and Color3.fromRGB(255, 88, 88)
				or Color3.fromRGB(200, 200, 200)
		end)
		table.insert(v6, textChangedConnection)
		local activatedConnection5 = comments.WriteComment.Post.Activated:Connect(function()
			local text3 = comments.WriteComment.TextBox.Text

			if #text3 > 200 then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("This comment contains too many characters!")
				return
			end

			if #text3 <= 0 then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("You did not type a comment.")
				return
			end

			local v13, v14, v15 = CommunityOutfitsRemote:InvokeServer({
				Action = "PostOutfitComment",
				OutfitId = state.Id,
				Comment = text3
			})
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v14)

			if v13 then
				comments.WriteComment.TextBox.Text = ""
				comments.WriteComment.CharactersRemaining.Visible = false
				DisplayComment({
					Author = LocalPlayer.UserId,
					Timestamp = DateTime.now():ToIsoDate(),
					Text = v15 or text3 or ""
				}, -1)
			end
		end)
		table.insert(v6, activatedConnection5)
	end

	moreOutfitsBySameCreator.Visible = false
	viewOutfitDetails.List._MoreOutfitsBySameCreatorDivisorLine.Visible = false
	task.defer(function()
		local count = 0
		local v11 = true

		local function LoadNextBatch()
			if not v11 then
				return
			end

			v11 = false
			count += 1
			local v12 = CommunityOutfitsRemote:InvokeServer({
				Action = "GetCommunityOutfits",
				Category = "Most Popular",
				BatchNumber = count,
				BatchSize = 10,
				Creator = state.Creator,
				NotFromOutfitIds = { state.Id }
			}) or {}

			if not (#v12 > 0) then
				v11 = false
				return
			end

			moreOutfitsBySameCreator.Visible = true
			viewOutfitDetails.List._MoreOutfitsBySameCreatorDivisorLine.Visible = true

			for k, v13 in pairs(v12) do
				if not ItemBlacklistModule:CanItemBeShown(v13.Name) then
					continue
				end

				local v14 = v13
				local v15 = k
				task.defer(function()
					local v16 = CreateOutfitButton(v14)
					v16.Size = UDim2.fromScale(1, 1)
					v16.ViewportFrame.Visible = true
					v16.LayoutOrder = (count - 1) * 10 + v15
					CollectionService:AddTag(v16, script:GetFullName() .. ":ViewOutfitDetailsFrame")
					v16.Parent = moreOutfitsBySameCreator.Main.DisplayArea.PageHolder
				end)
			end

			task.wait(0.5)
			v11 = true
		end

		LoadNextBatch()
		table.insert(v6, moreOutfitsBySameCreator.Main:GetAttributeChangedSignal("EndReached"):Connect(function()
			if moreOutfitsBySameCreator.Main:GetAttribute("EndReached") then
				LoadNextBatch()
			end
		end))
	end)
	previousVersions.Visible = false

	if LocalPlayer:GetAttribute("Moderator") then
		task.defer(function()
			local count = 0
			local v11 = true

			local function LoadNextBatch()
				if not v11 then
					return
				end

				v11 = false
				count += 1
				local v12 = CommunityOutfitsAdminAPIRemote:InvokeServer({
					Action = "GetPreviousVersions",
					OutfitId = state.Id,
					BatchNumber = count,
					BatchSize = 10
				})
				warn("GetPreviousVersions RESPONSE:", v12)

				if v12.Message then
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v12.Message)
				end

				local result = v12.Result or {}

				if not (#result > 0) then
					v11 = false
					return
				end

				previousVersions.Visible = true

				for k, v13 in pairs(result) do
					local v14 = v13
					local v15 = k
					task.defer(function()
						local v16 = CreateOutfitButton(v14, true)
						v16.Size = UDim2.fromScale(1, 1)
						v16.ViewportFrame.Visible = true
						v16.LayoutOrder = (count - 1) * 10 + v15
						CollectionService:AddTag(v16, script:GetFullName() .. ":ViewOutfitDetailsFrame")
						v16.Parent = previousVersions.Main.DisplayArea.PageHolder
						v16.Activated:Connect(function()
							local v17 = v14.VersionCreated
								and DateTime.fromIsoDate(v14.VersionCreated):FormatLocalTime(
									"DD MMM YYYY, h:mm A",
									LocalPlayer.LocaleId
								)
								or "Unknown Time"
							local v18 = v14.VersionExistedUntil
								and DateTime.fromIsoDate(v14.VersionExistedUntil):FormatLocalTime(
									"DD MMM YYYY, h:mm A",
									LocalPlayer.LocaleId
								)
								or "Unknown Time"
							game.ReplicatedStorage.Events.ClientInspectHumanoidDescription:Fire({
								HumanoidDescription = v16:FindFirstChildWhichIsA("HumanoidDescription", true),
								RigType = Enum.HumanoidRigType[v14.RigType or "R15"],
								Title = `Version #{v14.VersionNumber or "N/A"}: {v14.Name and "\"" .. v14.Name .. "\"" or "Outfit Name N/A"}\n⏰ {v17} to {v18}`
							})
						end)
					end)
				end

				task.wait(0.5)
				v11 = true
			end

			LoadNextBatch()
			table.insert(v6, previousVersions.Main:GetAttributeChangedSignal("EndReached"):Connect(function()
				if previousVersions.Main:GetAttribute("EndReached") then
					LoadNextBatch()
				end
			end))
		end)
	end

	local visible2 = LocalPlayer.UserId == state.Creator or LocalPlayer:GetAttribute("Moderator")
	local outfitActions = viewOutfitDetails.List.OutfitActions
	outfitActions.Visible = visible2
	viewOutfitDetails.List.OutfitOptionsTitle.Visible = visible2
	viewOutfitDetails.List._OutfitActionsDivisionLine.Visible = visible2

	if visible2 then
		if LocalPlayer.UserId == state.Creator then
			outfitActions.DeleteOutfit.TextLabel.Text = "Delete Outfit"
			table.insert(v6, outfitActions.DeleteOutfit.Activated:Connect(function()
				if LocalPlayer.UserId ~= state.Creator then
					return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("You do not own this outfit!")
				end

				holder.Visible = false
				ModalPrompt.Prompt({
					Title = "Delete outfit?",
					Text = "Would you like to delete this community outfit?",
					HumanoidDescription = humanoidDescription,
					RigType = Enum.HumanoidRigType[state.RigType or "R15"],
					Buttons = {
						{ Text = "Cancel" },
						{
							Text = "Delete",
							OnClick = function()
								local v11 = CommunityOutfitsRemote:InvokeServer({
									Action = "HideOutfit",
									Id = state.Id
								})

								if v11.Success then
									game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Outfit deleted successfully!")
									ExitViewOutfitDetailsScreen()
								elseif v11.RateLimited then
									game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Slow down! You are deleting outfits too fast.")
								else
									game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
										"Sorry! An error occurred whilst deleting your outfit. Please try again.",
										5
									)
								end
							end
						}
					}
				})
				holder.Visible = true
			end))
		elseif LocalPlayer:GetAttribute("Moderator") then
			outfitActions.DeleteOutfit.TextLabel.Text = state.Banned and "Unban Outfit" or "Ban Outfit"
			table.insert(v6, outfitActions.DeleteOutfit.Activated:Connect(function()
				if outfitActions.DeleteOutfit.TextLabel.Text == "Ban Outfit" then
					PromptBanOutfit(state, humanoidDescription, function(p2)
						if p2 then
							ExitViewOutfitDetailsScreen()
						end
					end)
				else
					PromptUnbanOutfit(state, humanoidDescription)
				end
			end))
		end

		table.insert(v6, outfitActions.ToggleComments.Activated:Connect(function()
			local v11 = game.ReplicatedStorage.Events.CommunityOutfitsRemote:InvokeServer({
				Action = "ToggleOutfitComments",
				Id = state.Id
			})
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v11.Message)

			if v11.Success then
				viewOutfitDetails.List.Comments.Visible = not v11.CommentsDisabled
				viewOutfitDetails.List.CommentsDisabled.Visible = v11.CommentsDisabled
			end
		end))
		table.insert(v6, outfitActions.RenameOutfit.Activated:Connect(function()
			holder.Visible = false
			local newOutfitName = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
				PromptText = "What would you like to rename your outfit to?",
				HumanoidDescription = humanoidDescription,
				RigType = Enum.HumanoidRigType[state.RigType or "R15"],
				MaxCharacters = CommunityOutfitsOutfitNameMaxCharacters,
				DefaultText = state.Name,
				PlaceholderText = "Unnamed Outfit",
				AllowEmptyText = true
			})
			holder.Visible = true

			if newOutfitName then
				local v11 = CommunityOutfitsRemote:InvokeServer({
					Action = "RenameOutfit",
					NewOutfitName = newOutfitName,
					Id = state.Id,
					OutfitInfo = state
				})

				if v11.Success and v11.UpdatedOutfitInfo then
					ViewOutfitDetails(v11.UpdatedOutfitInfo)
				elseif v11.Message then
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v11.Message, v11.MessageDuration)
				end
			end
		end))
		local confirmUpdateOutfit = holder.ConfirmUpdateOutfit

		local function ToggleUpdateOutfitFrame(visible) -- 2 equivalent calls inferred from this helper
			confirmUpdateOutfit.BeforeUpdate.ViewportHolder:ClearAllChildren()
			confirmUpdateOutfit.AfterUpdate.ViewportHolder:ClearAllChildren()
			main.Visible = not visible
			avatarPreview.Visible = not visible
			equippedItems.Visible = not visible
			shortcutMenu.Visible = not visible
			confirmUpdateOutfit.Visible = visible
		end

		table.insert(v6, outfitActions.UpdateOutfit.Activated:Connect(function()
			local humanoid = LocalPlayer.Character.Humanoid
			holder.Visible = false
			ModalPrompt.Prompt({
				Title = "Update outfit?",
				Text = "Replace this outfit with what you are wearing now?",
				HumanoidDescription = humanoid:GetAppliedDescription(),
				RigType = humanoid.RigType,
				Buttons = {
					{ Text = "Cancel" },
					{
						Text = "Update",
						OnClick = function()
							local v11 = CommunityOutfitsRemote:InvokeServer({
								Action = "UpdateOutfit",
								Id = state.Id,
								OutfitInfo = state
							})

							if v11.Success and v11.UpdatedOutfitInfo then
								ViewOutfitDetails(v11.UpdatedOutfitInfo)
							elseif v11.Message then
								game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
									v11.Message,
									v11.Message.MessageDuration or nil
								)
							end
						end
					}
				}
			})
			holder.Visible = true
		end))
		table.insert(v6, confirmUpdateOutfit.Cancel.Activated:Connect(function()
			ToggleUpdateOutfitFrame(false) -- inferred equivalent call
		end))
		table.insert(v6, confirmUpdateOutfit.Update.Activated:Connect(function()
			ToggleUpdateOutfitFrame(false) -- inferred equivalent call
			local v11 = CommunityOutfitsRemote:InvokeServer({
				Action = "UpdateOutfit",
				Id = state.Id,
				OutfitInfo = state
			})

			if v11.Success and v11.UpdatedOutfitInfo then
				ViewOutfitDetails(v11.UpdatedOutfitInfo)
			elseif v11.Message then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v11.Message, v11.Message.MessageDuration or nil)
			end
		end))

		if LocalPlayer:GetAttribute("Moderator") then
			outfitActions.ShareOutfit.TextLabel.Text = "View Similar"
			table.insert(v6, outfitActions.ShareOutfit.Activated:Connect(function()
				local batchItemDetails2 = ItemDetailsFetcher:GetBatchItemDetails(
						CatalogModule:GetEquippedAssetIds(humanoidDescription),
						Enum.AvatarItemType.Asset
					)
					or {}
				batchItemDetails = {}

				for _, batchItemDetail in pairs(batchItemDetails2) do
					if not string.match(batchItemDetail.AssetType.Name, "Animation") then
						table.insert(batchItemDetails, batchItemDetail)
					end
				end

				local RunService2 = game:GetService("RunService")

				if RunService2:IsStudio() then
					local ids = {}

					for _, v11 in pairs(batchItemDetails) do
						table.insert(ids, v11.Id)
					end

					warn("ContainingItems:", table.concat(ids, ", "))
				end

				ExitViewOutfitDetailsScreen()
				LoadCommunityOutfits()
			end))
		else
			table.insert(v6, outfitActions.ShareOutfit.Activated:Connect(function()
				if not state.OutfitCode then
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Generate an Outfit Code above to share this outfit!")
					return
				end

				local v11 = tonumber(state.OutfitCode) and string.format("%X", state.OutfitCode) or "[N/A]"
				local v12 = v[string.upper(v11)] or v11
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Share this outfit with Outfit Code: <font color=\"#00ffff\">" .. v12 .. "</font>")
			end))
		end

		table.insert(v6, outfitActions.SponsorOutfit.Activated:Connect(function()
			SponsoredOutfitsHandler:OpenSponsorMenuForOutfit(state)
		end))
	end
end

main.ViewOutfitDetails.Exit.Activated:Connect(function()
	ExitViewOutfitDetailsScreen()
end)
local clientId = CommunityOutfitsRemote:InvokeServer({ Action = "GetClientId" })

function ViewOutfitCode(value)
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Loading Outfit..", 1.5)
	local success, result = pcall(function()
		if attributes[string.upper(value)] then
			return (tonumber(attributes[string.upper(value)], 16))
		end

		if string.match(value, "^%-%d+$") then
			return (tonumber(value))
		end

		return (tonumber(value, 16))
	end)

	if not (success and result) then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]</font> Failed to read outfit code.")
		return
	end

	local v8, v9 = CommunityOutfitsRemote:InvokeServer({
		Action = "GetFromOutfitCode",
		OutfitCode = result,
		ClientId = clientId
	})

	if v8 == "OnCooldown" then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ffaa00\">[Cooldown]</font> Please wait before searching again.")
	elseif v8 then
		if v8.Hidden then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]</font> This outfit has been deleted by its uploader (@" .. GetUsernameFromUserId(v8.Creator) .. ")")
			return
		end

		if v8.Banned then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]</font> This outfit has been banned.")
			return
		end

		ToggleOpen(true)
		ViewOutfitDetails(v8)
	elseif v9 == 200 then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]</font> Invalid Outfit Code!")
	else
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]</font> Search failed. Please try again later.")
	end
end

bottomLeftButtons.EnterOutfitCode.FocusLost:Connect(function()
	local v8 = string.gsub(bottomLeftButtons.EnterOutfitCode.Text, "%s", "")

	if v8 ~= "" then
		ViewOutfitCode(v8)
	end
end)
game.TextChatService.ChatCommands.OutfitCodeViewer.Triggered:Connect(function(_, value: string)
	local v8 = string.match(value:lower(), "/outfit.-(%x+)%s*$")

	if v8 then
		ViewOutfitCode(v8)
	end
end)
game.ReplicatedStorage.Events.ViewCommunityOutfitDetails.Event:Connect(function(p)
	ToggleOpen(true)
	ViewOutfitDetails(p)
end)

function CreateOutfitButton(outfitInfo, p)
	local clone = (p and scriptTemplates.OutfitButtonWithNoOutfitDetails or scriptTemplates.OutfitButton):Clone()
	local favorite = clone.ViewportFrame.TopHoverFrame.Favorite
	local flag = clone.ViewportFrame.TopHoverFrame.Flag
	local hide = clone.ViewportFrame.TopHoverFrame.Hide
	local ban = clone.ViewportFrame.BottomHoverFrame.Ban

	if outfitInfo.SponsorId then
		local clone_2 = scriptTemplates.SponsoredLabel:Clone()
		clone_2.Parent = clone.ViewportFrame
	end

	if not p then
		CollectionService:AddTag(clone, script:GetFullName())
	end

	local humanoidDescription = CatalogModule:ValidateHumanDesc(
		OutfitSerializationFunctions:CreateHumanDescFromPropertyValues(outfitInfo.Items),
		LocalPlayer
	)
	local loadingShine = clone:WaitForChild("LoadingShine")
	loadingShine.Visible = true
	task.defer(function()
		local humanoidModelFromDescription = game.Players:CreateHumanoidModelFromDescription(
			humanoidDescription,
			Enum.HumanoidRigType[outfitInfo.RigType or "R15"],
			Enum.AssetTypeVerification.Always
		)

		for _, luaSourceContainer in pairs(humanoidModelFromDescription:GetChildren()) do
			if luaSourceContainer:IsA("LuaSourceContainer") then
				luaSourceContainer.Disabled = true
			end
		end

		humanoidModelFromDescription.HumanoidRootPart.Anchored = true
		humanoidModelFromDescription.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoidModelFromDescription.HumanoidRootPart.CFrame = CFrame.new(0, -50, 0)
		humanoidModelFromDescription.Parent = game.Workspace
		local viewportFrame = clone and clone.Parent and clone:WaitForChild("ViewportFrame", 10)

		if not viewportFrame then
			humanoidModelFromDescription:Destroy()
			return
		end

		MakeSureNPCDoesntHaveHalfDefaultClothing(humanoidModelFromDescription, humanoidDescription)
		local animation = humanoidModelFromDescription:FindFirstChild("Animate")
			and humanoidModelFromDescription.Animate:FindFirstChild("pose")
			and humanoidModelFromDescription.Animate.pose:FindFirstChildOfClass("Animation")
		local animation2 = humanoidModelFromDescription:FindFirstChild("Animate")
			and humanoidModelFromDescription.Animate:FindFirstChild("idle")
			and humanoidModelFromDescription.Animate.idle:FindFirstChildOfClass("Animation")
			or game.ReplicatedStorage.InsertedAnimations:FindFirstChild(humanoidDescription.IdleAnimation)
			or game.ReplicatedStorage.InsertedAnimations:FindFirstChild("IdleAnimation:0")

		if animation and string.match(animation.AnimationId, "%d+") then
			animation2 = animation
		end

		if animation2 then
			local track = humanoidModelFromDescription.Humanoid:LoadAnimation(animation2)
			track.Looped = true
			track:Play(0, 1, 0)
		end

		task.wait(0.2)

		if not (clone and viewportFrame and clone.Parent and viewportFrame.Parent) then
			humanoidModelFromDescription:Destroy()
			return
		end

		humanoidModelFromDescription.Parent = viewportFrame
		local target = viewportFrame:WaitForChild("Target")
		target.Value = humanoidModelFromDescription:WaitForChild("HumanoidRootPart")
		clone.LoadingShine.Visible = false
	end)
	local v8

	if p then
		v8 = nil
	else
		clone.OutfitInfo.OutfitName.Text = "---"
		task.defer(function()
			clone.OutfitInfo.OutfitName.Text = FilterString(outfitInfo.Name)
		end)
		clone.OutfitInfo.Price.Amount.Text = not outfitInfo.Price and "N/A"
			or NumbersUtil:addComas(outfitInfo.Price)
			or "N/A"
		v8 = {
			OptionsOpen = false,
			HoverFrameOpen = false,
			Button = clone,
			ToggleOptionsOpen = function(self, optionsOpen)
				if optionsOpen == nil then
					self.OptionsOpen = not self.OptionsOpen
				else
					self.OptionsOpen = optionsOpen
				end

				if not (self.Button and self.Button.Parent and self.Button:FindFirstChild("ViewportFrame") and self.Button.ViewportFrame:FindFirstChild("Options")) then
					return
				end

				if self.OptionsOpen then
					for _, v9 in pairs(v3) do
						if v9.OptionsOpen and v9.Button ~= self.Button then
							v9:ToggleOptionsOpen(false)
						end
					end

					self:ToggleHoverFrameOpen(false)
					self.Button.ViewportFrame.Options.Position = UDim2.new(1.5, 0, 0.5, 0)
					self.Button.ViewportFrame.Options:TweenPosition(
						UDim2.new(0.5, 0, 0.5, 0),
						Enum.EasingDirection.Out,
						Enum.EasingStyle.Back,
						0.35,
						true
					)
				else
					self.Button.ViewportFrame.Options:TweenPosition(
						UDim2.new(0.5, 0, 1.5, 0),
						Enum.EasingDirection.Out,
						Enum.EasingStyle.Quint,
						0.35,
						true
					)
				end

				for _, button in pairs(self.Button.ViewportFrame.Options:GetChildren()) do
					if button:IsA("GuiButton") then
						button.Selectable = self.OptionsOpen
					end
				end
			end,
			ToggleHoverFrameOpen = function(self, hoverFrameOpen)
				if hoverFrameOpen == nil then
					self.HoverFrameOpen = not self.HoverFrameOpen
				else
					self.HoverFrameOpen = hoverFrameOpen
				end

				if self.HoverFrameOpen then
					for _, v9 in pairs(v3) do
						if
							v9.HoverFrameOpen
							and v9.Button ~= self.Button
							and v9.Button.Parent == self.Button.Parent
						then
							v9:ToggleHoverFrameOpen(false)
						end
					end

					if self.Button and self.Button:FindFirstChild("ViewportFrame") then
						self.Button.ViewportFrame.TopHoverFrame.Position = UDim2.new(0, 0, -1, 0)
						self.Button.ViewportFrame.TopHoverFrame:TweenPosition(
							UDim2.new(0, 0, 0, 0),
							Enum.EasingDirection.Out,
							Enum.EasingStyle.Quint,
							0.35,
							true
						)
						self.Button.ViewportFrame.BottomHoverFrame.Position = UDim2.new(0, 0, 1, 0)
						self.Button.ViewportFrame.BottomHoverFrame:TweenPosition(
							UDim2.new(0, 0, 0, 0),
							Enum.EasingDirection.Out,
							Enum.EasingStyle.Quint,
							0.35,
							true
						)
					end
				elseif self.Button and self.Button:FindFirstChild("ViewportFrame") then
					self.Button.ViewportFrame.TopHoverFrame:TweenPosition(
						UDim2.new(0, 0, -1, 0),
						Enum.EasingDirection.In,
						Enum.EasingStyle.Quint,
						0.35,
						true
					)
					self.Button.ViewportFrame.BottomHoverFrame:TweenPosition(
						UDim2.new(0, 0, 1, 0),
						Enum.EasingDirection.In,
						Enum.EasingStyle.Quint,
						0.35,
						true
					)
				end
			end
		}
		table.insert(v3, v8)

		if outfitInfo.Creator == LocalPlayer.UserId then
			flag.Visible = false
		else
			flag.Visible = true
		end

		hide.Visible = false
		favorite.Visible = true
		ban.Visible = LocalPlayer:GetAttribute("Moderator")

		if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
			favorite.Size = UDim2.fromScale(0.175, 0.175)
			flag.Size = UDim2.fromScale(0.175, 0.175)
			hide.Size = UDim2.fromScale(0.175, 0.175)
			ban.Size = UDim2.fromScale(0.175, 0.175)
		end

		local function UpdateFavoritedImage(p2) -- 2 equivalent calls inferred from this helper
			favorite.Image = p2 and favorite:GetAttribute("FavoritedImage") or favorite:GetAttribute("UnfavoritedImage")
		end

		favorite.Activated:Connect(function()
			local v9 = CommunityOutfitsRemote:InvokeServer({
				Action = "ToggleCommunityOutfitFavorited",
				OutfitId = outfitInfo.Id
			})
			UpdateFavoritedImage(v9) -- inferred equivalent call
			Analytics.Log("CommunityOutfit", {
				Action = v9 and "Favorited" or "Unfavorited",
				Source = OutfitAnalyticsSource(outfitInfo) -- inferred equivalent call
			})
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v9 and "Added to favorites!" or "Removed from favorites.")
		end)
		flag.Activated:Connect(function()
			local v9 = os.time() - v4

			if
				v9 < Configs.CommunityOutfitFlaggingCooldown
				and not (LocalPlayer:GetAttribute("Moderator") or table.find(Configs.TrustedReporters, LocalPlayer.UserId))
			then
				return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Cooldown]:</font> Please wait " .. Configs.CommunityOutfitFlaggingCooldown - v9 .. " seconds before reporting another outfit.")
			end

			local reportReason = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
				PromptText = "Report Outfit",
				HumanoidDescription = humanoidDescription,
				RigType = Enum.HumanoidRigType[outfitInfo.RigType or "R15"],
				PlaceholderText = "Enter a reason for your report..",
				MinCharacters = 10,
				MaxCharacters = 255,
				FootnoteText = "⚠️ False reporting outfits will lead to consequences.",
				FootnoteTextColor = Color3.fromRGB(255, 50, 50),
				FrameSize = UDim2.fromScale(0.4, 0.4),
				FramePosition = UDim2.fromScale(0.65, 0.5),
				PromptTextLabelSize = UDim2.fromScale(0.8, 0.15),
				TextBoxSize = UDim2.fromScale(0.74, 0.7),
				TextBoxUICornerRadius = UDim.new(0.1, 0)
			})

			if not reportReason then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Cancelled]:</font> Your outfit report has been cancelled.")
				return
			end

			v4 = os.time() + 5
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#00ff00\">[Submitted]:</font> Thank you for your report. We will look into it.")
			CommunityOutfitsRemote:InvokeServer({
				Action = "FlagCommunityOutfitV2",
				OutfitId = outfitInfo.Id,
				ReportReason = reportReason
			})
			Analytics.Log("CommunityOutfit", {
				Action = "Reported",
				Source = OutfitAnalyticsSource(outfitInfo) -- inferred equivalent call
			})
			clone:Destroy()
			v8 = nil
		end)
		hide.Activated:Connect(function()
			holder.Visible = false
			ModalPrompt.Prompt({
				Title = "Delete outfit?",
				Text = "Would you like to delete this community outfit?",
				Buttons = {
					{ Text = "Cancel" },
					{
						Text = "Delete",
						OnClick = function()
							local v9 = CommunityOutfitsRemote:InvokeServer({
								Action = "HideOutfit",
								Id = outfitInfo.Id
							})

							if v9.Success then
								clone:Destroy()
								clone = nil
							elseif v9.RateLimited then
								game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Slow down! You are deleting outfits too fast.")
							else
								game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
									"Sorry! An error occurred whilst deleting your outfit. Please try again.",
									5
								)
							end
						end
					}
				}
			})
			holder.Visible = true
		end)
		ban.Activated:Connect(function()
			if outfitInfo.Banned then
				PromptUnbanOutfit(outfitInfo, humanoidDescription, function(p2)
					if p2 then
						local clone_2 = scriptTemplates.UnbannedOverlay:Clone()
						clone_2.Parent = clone
						ban.Visible = false
					end
				end)
			else
				PromptBanOutfit(outfitInfo, humanoidDescription, function(p2)
					if p2 then
						local clone_2 = scriptTemplates.BannedOverlay:Clone()
						clone_2.Parent = clone
						ban.Visible = false
					end
				end)
			end
		end)
		clone.MouseEnter:Connect(function()
			UpdateFavoritedImage(string.find(LocalPlayer:GetAttribute("FavoriteCommunityOutfits") or "", outfitInfo.Id) ~= nil) -- inferred equivalent call

			if not v8.HoverFrameOpen then
				v8:ToggleHoverFrameOpen(true)
			end
		end)
		clone.Activated:Connect(function()
			v8:ToggleOptionsOpen()
		end)
		clone.ViewportFrame.Options.ViewItems.Activated:Connect(function()
			v8:ToggleOptionsOpen(false)
			ViewOutfitDetails(outfitInfo, humanoidDescription)
		end)
		clone.MouseButton2Click:Connect(function()
			v8:ToggleOptionsOpen(false)
			ViewOutfitDetails(outfitInfo, humanoidDescription)
		end)
		clone.ViewportFrame.Options.Try.Activated:Connect(function()
			v8:ToggleOptionsOpen(false)
			CommunityOutfitsRemote:InvokeServer({
				Action = "WearCommunityOutfit",
				OutfitInfo = outfitInfo
			})
			Analytics.Log("CommunityOutfit", {
				Action = "TriedOn",
				Source = OutfitAnalyticsSource(outfitInfo) -- inferred equivalent call
			})
			Analytics.Log("OutfitLoaded", {
				Source = "CommunityOutfit",
				Items = Analytics.ItemsBucket(humanoidDescription)
			})
		end)
	end

	return clone, v8
end

local canvasPositionChangedConnections = {}
local count = 0

function ClearPages()
	count = 0

	for _, connection in pairs(canvasPositionChangedConnections) do
		connection:Disconnect()
		canvasPositionChangedConnections = {}
	end

	for _, v8 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v8:Destroy()
	end
end

function AppendOutfits(options)
	for _, v8 in pairs(options or {}) do
		local canItemBeShown, _ = ItemBlacklistModule:CanItemBeShown(v8.Name)

		if not canItemBeShown then
			continue
		end

		local layoutOrder = count + 1
		local v9 = v8
		task.defer(function()
			local v10 = CreateOutfitButton(v9)
			v10.LayoutOrder = layoutOrder
			v10.Name = v9.Id or "???"
			v10.Parent = outfitsList
		end)
		count += 1
	end
end

function LoadCommunityOutfits(p: string?)
	main.NoResultsFound.Visible = false
	main.MaintenanceScreen.Visible = false
	main.BlacklistedSearchTermScreen.Visible = false
	loadingOverlay.Visible = true
	ClearPages()
	UpdateAppliedSearchOptionsQuickRelease()
	searchBox.Text = p or searchBox.Text

	if string.gsub(searchBox.Text, "%s", "") ~= "" then
		local canItemBeShown, v8 = ItemBlacklistModule:CanItemBeShown(searchBox.Text)

		if not canItemBeShown then
			main.BlacklistedSearchTermScreen.TextLabel2.Text = v8 == "Hidden"
				and "Please try another search instead."
				or v8 == "Banned" and "Wearing inappropriate outfits can result in a ban."
				or "Try another search instead."
			main.BlacklistedSearchTermScreen.Visible = true
			main.LoadingOverlay.Visible = false
			return
		end
	end

	local now = os.time()
	local count2 = 0

	local function GetNextOutfitsBatch()
		count2 += 1
		loadingNextPageCircles.Visible = true
		local ids = {}

		for _, v8 in pairs(batchItemDetails) do
			if v8.ItemType == "Asset" then
				table.insert(ids, v8.Id)
			end
		end

		local v8 = {
			Action = "GetCommunityOutfits",
			Category = categorySelection:GetAttribute("Value"),
			CreatedBefore = 0,
			SearchCriteria = 0,
			BatchNumber = 0,
			BatchSize = 20,
			Creator = 0,
			ContainsAssetIds = 0,
			MinPrice = 0,
			MaxPrice = 0,
			HideOutfitsIncludingOffsaleItems = 0,
			RigType = 0,
			BannedOutfitsOnly = 0
		}
		local createdBefore

		if categorySelection:GetAttribute("Value") == "Recently Published" then
			createdBefore = now or nil
		end

		v8.CreatedBefore = createdBefore
		local text3 = p

		if not text3 then
			if searchBox.Text and searchBox.Text ~= "" and string.gsub(searchBox.Text, "%s", "") ~= "" then
				text3 = searchBox.Text or nil
			else
				text3 = nil
			end
		end

		v8.SearchCriteria = text3
		v8.BatchNumber = count2 or 1
		v8.Creator = userId
		v8.ContainsAssetIds = #ids > 0 and ids or nil
		v8.MinPrice = text
		v8.MaxPrice = text2
		v8.HideOutfitsIncludingOffsaleItems = selected
		v8.RigType = rigType2
		v8.BannedOutfitsOnly = LocalPlayer:GetAttribute("Moderator") and selected2 or nil
		local result, v9 = CommunityOutfitsRemote:InvokeServer(v8)

		if
			#result == 20
			and v5
			and categorySelection:GetAttribute("Value") ~= "Favorited"
			and userId == nil
			and #batchItemDetails == 0
			and text == nil
			and text2 == nil
			and not (rigType2 or selected or selected2)
		then
			local v10 = CommunityOutfitsRemote:InvokeServer({
				Action = "GetSponsoredOutfits",
				BatchSize = 2
			})

			if v10.Success then
				for k, v11 in pairs(v10.Result) do
					table.insert(result, math.round(k / #v10.Result * #result), v11)
				end
			end
		end

		loadingNextPageCircles.Visible = false
		return result, v9
	end

	local v8, v9 = GetNextOutfitsBatch()
	AppendOutfits(v8)
	main.MaintenanceScreen.Visible = v9 == "UnderMaintenance"
	local noResultsFound = main.NoResultsFound
	noResultsFound.Visible = #v8 == 0 and main.MaintenanceScreen.Visible == false

	local function IsAtEndOfOutfitsList() -- 3 equivalent calls inferred from this helper
		return math.round(outfitsList.CanvasPosition.Y + outfitsList.AbsoluteSize.Y) >= math.round(outfitsList.AbsoluteCanvasSize.Y) - 2
	end

	if v9 == "Success" then
		task.delay(0.5, function()
			if IsAtEndOfOutfitsList() then -- inferred equivalent call
				repeat
					local nextOutfitsBatch = GetNextOutfitsBatch()
					AppendOutfits(nextOutfitsBatch)
					task.wait(0.25)
				until not IsAtEndOfOutfitsList() or #nextOutfitsBatch == 0 -- inferred equivalent call
			end
		end)
	end

	local v10 = true
	local canvasPositionChangedConnection = outfitsList:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		if IsAtEndOfOutfitsList() and v10 then -- inferred equivalent call
			v10 = false
			AppendOutfits(GetNextOutfitsBatch())
			task.wait(0.5)
			v10 = true
		end
	end)
	table.insert(canvasPositionChangedConnections, canvasPositionChangedConnection)
	loadingOverlay.Visible = false
end

local flag = false
game.ReplicatedStorage.Events:WaitForChild("ClientModViewCommunityOutfitsOfUser").Event:Connect(function(data)
	local userId2 = tonumber(data and (data.UserId or data.TargetId))

	if not userId2 then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("No valid player was supplied for Community Outfits.")
		return
	end

	local returnGui = data and data.ReturnGui

	if returnGui and returnGui:IsA("GuiObject") then
		v2 = returnGui
	else
		v2 = nil
	end

	local username = data and (data.Username or data.TargetName) or GetUsernameFromUserId(userId2)
	userId = userId2
	searchBox.Text = ""
	searchOptions.Options.List.CreatorName.TextBox.Text = username or ""
	flag = true
	categorySelection:SetAttribute("Value", "Most Popular")
	flag = false
	homeScreen.Visible = false
	ExitViewOutfitDetailsScreen()
	ToggleOpen(true)
	LoadCommunityOutfits()
end)
categorySelection:GetAttributeChangedSignal("Value"):Connect(function()
	if flag then
		return
	end

	Analytics.Log("CommunityOutfit", {
		Action = "FeedSelected",
		Source = tostring(categorySelection:GetAttribute("Value") or "Unknown")
	})
	LoadCommunityOutfits()
end)
local text3 = searchBox.Text
searchBox.Focused:Connect(function()
	text3 = searchBox.Text
end)
searchBox.FocusLost:Connect(function()
	if searchBox.Text ~= text3 then
		LoadCommunityOutfits()
	end
end)

local function PublishOutfit(outfitName)
	Analytics.FunnelStep("CommunityOutfitPublish", "Confirmed")
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Publishing Outfit..", 2)
	local v8 = game.ReplicatedStorage.Events.CommunityOutfitsRemote:InvokeServer({
		Action = "PublishMyOutfit",
		OutfitName = outfitName
	})

	if v8 and v8.Success and v8.PublishedOutfitInfo then
		Analytics.Log("CommunityOutfit", { Action = "Published", Source = "Self" })
		Analytics.FunnelStep("CommunityOutfitPublish", "Published")
		ViewOutfitDetails(v8.PublishedOutfitInfo)
		game.ReplicatedStorage.Events.ClientConfettiParticles:Fire()
	end

	game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v8 and v8.Message or "An unknown error occurred whilst publishing your outfit. Please try again.")
end

publishOutfit.Activated:Connect(function()
	local v8 = game.ReplicatedStorage.Events.GetTotalPlayTime:InvokeServer() or 0

	if v8 >= 600 then
		local humanoid = LocalPlayer.Character.Humanoid
		Analytics.FunnelStep("CommunityOutfitPublish", "OpenedPublishDialog")
		holder.Visible = false
		local promptTextInput = ModalPrompt.PromptTextInput({
			Title = "Upload to Community Outfits?",
			Text = "What would you like to name it?",
			HumanoidDescription = humanoid:GetAppliedDescription(),
			RigType = humanoid.RigType,
			PlaceholderText = "Enter Outfit Name",
			MaxCharacters = CommunityOutfitsOutfitNameMaxCharacters,
			AllowEmptyText = true,
			FootnoteText = "⚠️ Uploading inappropriate outfits will result in a ban.",
			ConfirmText = "Upload"
		})
		holder.Visible = true

		if promptTextInput ~= nil then
			PublishOutfit(promptTextInput)
		end
	else
		local v9 = 600 - v8
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#ff0000\">[🔒 Outfit Publishing Locked]:</font> You need more play-time to publish outfits. It unlocks for you after: " .. GetTimeFromSeconds(v9, false),
			6.5
		)
	end
end)

local function ExitPublishOutfitConfirmationFrame() -- 1 equivalent call inferred from this helper
	publishOutfitConfirmation.Visible = false
	main.Visible = true
	avatarPreview.Visible = true
	equippedItems.Visible = true
	shortcutMenu.Visible = true
end

publishOutfitConfirmation.Options.Yes.Activated:Connect(function()
	ExitPublishOutfitConfirmationFrame() -- inferred equivalent call
	PublishOutfit(publishOutfitConfirmation.OutfitName.Text)
end)
publishOutfitConfirmation.Options.No.Activated:Connect(ExitPublishOutfitConfirmationFrame)
publishOutfitConfirmation.Exit.Activated:Connect(ExitPublishOutfitConfirmationFrame)
publishOutfitConfirmation.OutfitName:GetPropertyChangedSignal("Text"):Connect(function()
	if CommunityOutfitsOutfitNameMaxCharacters < #publishOutfitConfirmation.OutfitName.Text then
		publishOutfitConfirmation.OutfitName.Text = string.sub(
			publishOutfitConfirmation.OutfitName.Text,
			1,
			CommunityOutfitsOutfitNameMaxCharacters
		)
	end
end)
local perspective = publishOutfitConfirmation:WaitForChild("Perspective")
perspective.Activated:Connect(function()
	local viewportFrame = publishOutfitConfirmation.ViewportHolder:FindFirstChildOfClass("ViewportFrame")

	if viewportFrame then
		if viewportFrame.Target.Value == viewportFrame.WorldModel.NPC.HumanoidRootPart then
			viewportFrame.Target.Value = viewportFrame.WorldModel.NPC.Head
			viewportFrame:SetAttribute("MoveUp", 0.25)
		else
			viewportFrame.Target.Value = viewportFrame.WorldModel.NPC.HumanoidRootPart
			viewportFrame:SetAttribute("MoveUp", -0.25)
		end

		perspective.Image = viewportFrame.Target.Value
			and viewportFrame.Target.Value.Name == "Head"
			and perspective:GetAttribute("HeadFocusedImage")
			or perspective:GetAttribute("HeadUnfocusedImage")
	end
end)
local imageLabel = bottomRightButtons:WaitForChild("MyUploads"):WaitForChild("ImageLabel")
imageLabel.Image = `rbxthumb://type=AvatarHeadShot&id={LocalPlayer.UserId}&w=150&h=150`
bottomRightButtons.MyUploads.Activated:Connect(function()
	if userId ~= LocalPlayer.UserId then
		userId = LocalPlayer.UserId
		LoadCommunityOutfits()
	end
end)
local v8 = "HumanoidRootPart"

function UpdatePerspective()
	local npc = avatarPreview.ViewportHolder:FindFirstChild("NPC", true)
	local viewportFrame = avatarPreview.ViewportHolder:FindFirstChildWhichIsA("ViewportFrame", true)

	if not viewportFrame then
		return
	end

	if v8 == "HumanoidRootPart" then
		viewportFrame.Target.Value = npc.HumanoidRootPart
		viewportFrame:SetAttribute("MoveUp", -0.25)
	elseif v8 == "Head" then
		viewportFrame.Target.Value = npc.Head
		viewportFrame:SetAttribute("MoveUp", 0.25)
	end

	avatarPreview.Perspective.Image = v8 == "Head" and avatarPreview.Perspective:GetAttribute("HeadFocusedImage")
		or avatarPreview.Perspective:GetAttribute("HeadUnfocusedImage")
end

avatarPreview.Perspective.Activated:Connect(function()
	if v8 == "HumanoidRootPart" then
		v8 = "Head"
	elseif v8 == "Head" then
		v8 = "HumanoidRootPart"
	end

	UpdatePerspective()
end)
local v9 = nil

function UpdatePreviewNPC(p, p2)
	if not p then
		return
	end

	if p2 or v9 ~= nil and LocalPlayer.Character.Humanoid.RigType ~= v9.WorldModel.NPC.Humanoid.RigType then
		avatarPreview.ViewportHolder:ClearAllChildren()
		v9 = nil
	end

	if v9 == nil then
		v9 = AvatarViewportFactory:CreateDraggableVPFNPC(
			p,
			LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character.Humanoid.RigType
		)
		v9.Parent = avatarPreview.ViewportHolder
	else
		v9.WorldModel.NPC.Humanoid:ApplyDescription(p, Enum.AssetTypeVerification.Always)
	end

	UpdatePerspective()
end

function OnCharacterAdded(instance)
	local humanoid = instance:WaitForChild("Humanoid")
	humanoid.ApplyDescriptionFinished:Connect(function(p)
		UpdatePreviewNPC(p)
	end)

	if humanoid:FindFirstChildOfClass("HumanoidDescription") then
		UpdatePreviewNPC(instance.Humanoid:GetAppliedDescription())
	end
end

LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	OnCharacterAdded(LocalPlayer.Character)
end

holder:GetPropertyChangedSignal("Visible"):Connect(function()
	if holder.Visible then
		UpdatePreviewNPC(LocalPlayer.Character.Humanoid:GetAppliedDescription(), true)
	end
end)
local flag2 = false

local function CloseSearchOptions() -- 3 equivalent calls inferred from this helper
	flag2 = false
	task.spawn(Transitions.Hide, searchOptions, searchOptions.Options)
end

openSearchOptions.Activated:Connect(function()
	if flag2 then
		CloseSearchOptions() -- inferred equivalent call
	else
		flag2 = true
		Transitions.Show(searchOptions, searchOptions.Options)
	end

	if flag2 then
		searchOptions.Options.List.ContainingItems.TextButton.Text = #batchItemDetails == 0
			and "click to select items"
			or `{#batchItemDetails} item{#batchItemDetails == 1 and "" or "s"} selected`
		searchOptions.Options.List.Price.MinPrice.Text = text or ""
		searchOptions.Options.List.Price.MaxPrice.Text = text2 or ""
		searchOptions.Options.List.Filters.HideOutfitsIncludingOffsaleItems:SetAttribute("Selected", selected or false)
		searchOptions.Options.List.Filters.RigTypeFilter:SetAttribute("Value", rigType2 or "R6 & R15")

		if LocalPlayer:GetAttribute("Moderator") then
			searchOptions.Options.List.BannedOutfitsOnly.Visible = true
			searchOptions.Options.List.BannedOutfitsOnly.Checkbox:SetAttribute("Selected", selected2)
			local guiObjects = {}

			for _, guiObject in pairs(searchOptions.Options.List:GetChildren()) do
				if guiObject:IsA("GuiObject") then
					table.insert(guiObjects, guiObject)
				end
			end

			for _, v10 in pairs(guiObjects) do
				v10.Size = UDim2.fromScale(1, 1 / #guiObjects)
			end
		else
			searchOptions.Options.List.BannedOutfitsOnly.Visible = false
		end
	end
end)
searchOptions.Options.Reset.Activated:Connect(function()
	searchOptions.Options.List.CreatorName.TextBox.Text = ""
	batchItemDetails = {}
	searchOptions.Options.List.ContainingItems.TextButton.Text = "click to select items"
	searchOptions.Options.List.Price.MinPrice.Text = ""
	searchOptions.Options.List.Price.MaxPrice.Text = ""
	searchOptions.Options.List.Filters.HideOutfitsIncludingOffsaleItems:SetAttribute("Selected", false)
	searchOptions.Options.List.Filters.RigTypeFilter:SetAttribute("Value", "R6 & R15")
	searchOptions.Options.List.BannedOutfitsOnly.Checkbox:SetAttribute("Selected", false)
	Analytics.Log("CommunityOutfitSearchOptions", {
		SortType = tostring(categorySelection:GetAttribute("Value") or "Unknown"),
		Filters = "Reset"
	})
end)
searchOptions.Options.List.ApplyChanges.Apply.Activated:Connect(function()
	local success, result = pcall(function()
		local text4 = searchOptions.Options.List.CreatorName.TextBox.Text

		if string.gsub(text4, "%s", "") == "" then
			return
		else
			return game.Players:GetUserIdFromNameAsync(text4)
		end
	end)
	userId = success and result or nil
	text = tonumber(searchOptions.Options.List.Price.MinPrice.Text)
	text2 = tonumber(searchOptions.Options.List.Price.MaxPrice.Text)
	selected = searchOptions.Options.List.Filters.HideOutfitsIncludingOffsaleItems:GetAttribute("Selected") or nil
	rigType2 = searchOptions.Options.List.Filters.RigTypeFilter:GetAttribute("Value")

	if string.match(rigType2, "&") then
		rigType2 = nil
	end

	selected2 = searchOptions.Options.List.BannedOutfitsOnly.Checkbox:GetAttribute("Selected")
	local v10 = {}

	if userId then
		table.insert(v10, "Creator")
	end

	if #batchItemDetails > 0 then
		table.insert(v10, "ContainingItems")
	end

	if text or text2 then
		table.insert(v10, "Price")
	end

	if selected then
		table.insert(v10, "HideOffSale")
	end

	if rigType2 then
		table.insert(v10, "RigType")
	end

	Analytics.Log("CommunityOutfitSearchOptions", {
		SortType = tostring(categorySelection:GetAttribute("Value") or "Unknown"),
		Filters = #v10 > 0 and table.concat(v10, "+") or "None"
	})
	CloseSearchOptions() -- inferred equivalent call
	LoadCommunityOutfits()
end)
searchOptions.Options.Exit.Activated:Connect(function()
	CloseSearchOptions() -- inferred equivalent call
end)
searchOptions.Options.List.ContainingItems.TextButton.Activated:Connect(function()
	local catalogSearchParams = CatalogSearchParams.new()
	catalogSearchParams.IncludeOffSale = true
	catalogSearchParams.AssetTypes = Enum.AvatarAssetType:GetEnumItems()
	local v10 = game.ReplicatedStorage.Events.PromptCatalogItemSelection:Invoke({
		SelectedItems = batchItemDetails,
		SearchParams = catalogSearchParams
	})

	if not v10 then
		return
	end

	batchItemDetails = v10
	searchOptions.Options.List.ContainingItems.TextButton.Text = #batchItemDetails == 0 and "click to select items"
		or `{#batchItemDetails} item{#batchItemDetails == 1 and "" or "s"} selected`
end)

function UpdateAppliedSearchOptionsQuickRelease()
	local v10 = {}

	if text then
		table.insert(v10, {
			ButtonId = "MinPrice",
			Text = "Min Price: " .. text,
			OnClicked = function()
				text = nil
			end
		})
	end

	if text2 then
		table.insert(v10, {
			ButtonId = "MaxPrice",
			Text = "Max Price: " .. text2,
			OnClicked = function()
				text2 = nil
			end
		})
	end

	if userId then
		table.insert(v10, {
			ButtonId = "CreatorName",
			Text = "Creator: " .. GetUsernameFromUserId(userId),
			OnClicked = function()
				userId = nil
			end
		})
	end

	if selected then
		table.insert(v10, {
			ButtonId = "HideOutfitsIncludingOffsaleItems",
			Text = "No Offsale Items",
			OnClicked = function()
				selected = nil
			end
		})
	end

	for _, v11 in pairs(batchItemDetails) do
		local v12 = v11
		table.insert(v10, {
			ButtonId = `ContainsItem:{v11.Type}:{v11.Id}`,
			Text = `Has {#v11.Name > 14 and string.sub(v11.Name, 1, 10) .. ".." or v11.Name}`,
			OnClicked = function()
				for i = #batchItemDetails, 1, -1 do
					if batchItemDetails[i].Id == v12.Id and batchItemDetails[i].Type == v12.Type then
						table.remove(batchItemDetails, i)
					end
				end
			end
		})
	end

	if rigType2 then
		table.insert(v10, {
			ButtonId = "RigTypeFilter",
			Text = "Rig: " .. rigType2,
			OnClicked = function()
				rigType2 = nil
			end
		})
	end

	if selected2 then
		table.insert(v10, {
			ButtonId = "BannedOutfitsOnly",
			Text = "Banned Outfits Only",
			OnClicked = function()
				selected2 = nil
			end
		})
	end

	local v11 = {}
	local count2 = 0

	for _, v12 in pairs(v10) do
		local clone = appliedSearchOptionsQuickRelease:FindFirstChild(v12.ButtonId)

		if not clone then
			clone = appliedSearchOptionsQuickRelease.UIListLayout.TextButton:Clone()
			clone.Name = v12.ButtonId
			clone.Parent = appliedSearchOptionsQuickRelease
			local v13 = v12
			clone.Activated:Once(function()
				clone:Destroy()
				v13.OnClicked()
				LoadCommunityOutfits()
			end)
		end

		clone.Text = "X " .. v12.Text
		v11[clone] = true
		count2 += 1
	end

	for _, button in pairs(appliedSearchOptionsQuickRelease:GetChildren()) do
		if button:IsA("GuiButton") and v11[button] == nil then
			button:Destroy()
		end
	end

	appliedSearchOptionsQuickRelease.Visible = count2 > 0
end

local size = outfitsList.Size
local size2 = main.Fade.FadingFrame.Size
appliedSearchOptionsQuickRelease:GetPropertyChangedSignal("Visible"):Connect(function()
	if appliedSearchOptionsQuickRelease.Visible then
		outfitsList.Size = size - UDim2.fromScale(0, appliedSearchOptionsQuickRelease.Size.Y.Scale)
		main.Fade.FadingFrame.Size = size2 - UDim2.fromScale(0, appliedSearchOptionsQuickRelease.Size.Y.Scale)
	else
		outfitsList.Size = size
		main.Fade.FadingFrame.Size = size2
	end
end)
homeScreen.Visible = false
backToHome.Visible = false
local flag3 = false

local function LoadHomeScreen()
	if flag3 then
		return
	end

	flag3 = true
	local communityOutfitsHomeScreenOutfits = game.ReplicatedStorage:WaitForChild("Data"):WaitForChild("CommunityOutfitsHomeScreenOutfits")

	for _, guiObject in pairs(homeScreen.CategoryPages:GetChildren()) do
		if not guiObject:IsA("GuiObject") then
			continue
		end

		for _, button in pairs(guiObject:GetChildren()) do
			if not (button:IsA("GuiButton") and button:FindFirstChild("DisplayHolder") and button.Visible) then
				continue
			end

			local v10 = button
			task.defer(function()
				local clone = scriptTemplates.HomeScreenUIPageLayout:Clone()
				clone.Parent = v10.DisplayHolder
				table.insert(clones, clone)

				local function OnActivated()
					flag = true
					categorySelection:SetAttribute("Value", "Recently Popular")
					task.delay(0.1, function()
						flag = false
					end)
					searchBox.Text = v10:GetAttribute("SearchCriteria") or ""
					homeScreen.Visible = false
					LoadCommunityOutfits(v10:GetAttribute("SearchCriteria"))
				end

				v10.Activated:Connect(OnActivated)
				v10.CLICK.Activated:Connect(OnActivated)
				local v11 = nil
				pcall(function()
					v11 = HttpService:JSONDecode(communityOutfitsHomeScreenOutfits:WaitForChild(v10:GetAttribute("SearchCriteria")).Value)
				end)

				for k, v12 in pairs(v11 or {}) do
					local v13 = CreateOutfitButton(v12, "NonFunctionalButton")
					v13.LayoutOrder = k
					v13.Name = k
					v13.Size = UDim2.fromScale(1, 1)
					v13.BackgroundTransparency = 1
					v13.ViewportFrame.UICorner:Destroy()
					v13.ViewportFrame.Options:Destroy()
					v13.LoadingShine.UICorner:Destroy()
					v13.ViewportFrame.Visible = false
					v13.Active = false
					v13.Selectable = false
					v13.Parent = clone.Parent
				end

				local function UpdateHomeScreenViewportFrameVisiblities()
					local name = tonumber(clone.CurrentPage and clone.CurrentPage.Name or 1)

					for _, child in pairs(clone.Parent:GetChildren()) do
						local name2 = tonumber(child.Name)

						if not name2 then
							continue
						end

						local viewportFrame = child.ViewportFrame
						local visible

						if name - 1 <= name2 and name2 <= name + 1 or name2 == 1 and name == #v11 then
							visible = true
						elseif name2 == #v11 then
							visible = name == 1
						else
							visible = false
						end

						viewportFrame.Visible = visible
					end
				end

				clone:GetPropertyChangedSignal("CurrentPage"):Connect(UpdateHomeScreenViewportFrameVisiblities)
				UpdateHomeScreenViewportFrameVisiblities()
			end)
		end
	end
end

local visibleChangedConnection = nil
visibleChangedConnection = holder:GetPropertyChangedSignal("Visible"):Connect(function()
	if holder.Visible then
		visibleChangedConnection:Disconnect()
		LoadCommunityOutfits()
	end
end)
local UIAbsolutelyVisible = require(game.ReplicatedFirst:WaitForChild("UIAbsolutelyVisible"))
UIAbsolutelyVisible:SetUpAbsolutelyVisibleAttribute(homeScreen)
local v10 = false
homeScreen:GetAttributeChangedSignal("AbsolutelyVisible"):Connect(function()
	if homeScreen:GetAttribute("AbsolutelyVisible") and not v10 then
		while homeScreen:GetAttribute("AbsolutelyVisible") do
			v10 = true
			task.wait(6)

			if not flag3 then
				continue
			end

			for _, v11 in pairs(clones) do
				v11:Next()
			end
		end

		v10 = false
	end
end)
backToHome.Activated:Connect(function()
	homeScreen.Visible = true
end)
homeScreen.Exit.Activated:Connect(function()
	ToggleOpen(false)
end)

local function UpdateOutfitViewportFrameVisibilities()
	for _, v11 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		if v11.Visible then
			local y = v11.AbsolutePosition.Y
			local v12 = v11.AbsolutePosition.Y + v11.AbsoluteSize.Y < outfitsList.AbsolutePosition.Y
			local v13 = outfitsList.AbsolutePosition.Y + outfitsList.AbsoluteSize.Y < y

			if v12 or v13 then
				v11.ViewportFrame.Visible = false
			else
				v11.ViewportFrame.Visible = true
			end
		else
			v11.ViewportFrame.Visible = false
		end
	end
end

outfitsList:GetPropertyChangedSignal("CanvasPosition"):Connect(UpdateOutfitViewportFrameVisibilities)
outfitsList.ChildAdded:Connect(function()
	task.wait(0.1)
	UpdateOutfitViewportFrameVisibilities()
end)
outfitsList.ChildRemoved:Connect(function()
	task.wait(0.1)
	UpdateOutfitViewportFrameVisibilities()
end)
UpdateOutfitViewportFrameVisibilities()
shortcutMenu.Buttons.BulkBan.Activated:Connect(function()
	if not userId then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("No creator filter is applied.")
		return
	end

	local success, result = pcall(function()
		return game.Players:GetNameFromUserIdAsync(userId)
	end)

	if not success then
		return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Failed to fetch username. Please try again.")
	end

	ModalPrompt.Prompt({
		Title = "Ban all outfits?",
		Text = `Are you sure you would like to ban ALL outfits created by {result}?`,
		Buttons = {
			{ Text = "Cancel" },
			{
				Text = "Ban all",
				OnClick = function()
					local reason = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
						PromptText = "Enter a reason for this bulk-ban.",
						MinCharacters = 5
					})

					if not reason then
						return
					end

					local v11 = CommunityOutfitsAdminAPIRemote:InvokeServer({
						Action = "BulkBanOutfits",
						TargetCreatorId = userId,
						TargetCreatorName = result,
						Reason = reason
					})

					if v11.Message then
						game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v11.Message)
					end

					if v11.Success then
						LoadCommunityOutfits()
					end
				end
			}
		}
	})
end)

local function UpdateBulkBanVisibility() -- 1 equivalent call inferred from this helper
	shortcutMenu.Buttons.BulkBan.Visible = LocalPlayer:GetAttribute("Supervisor")
		and appliedSearchOptionsQuickRelease:FindFirstChild("CreatorName")
end

appliedSearchOptionsQuickRelease.ChildAdded:Connect(UpdateBulkBanVisibility)
appliedSearchOptionsQuickRelease.ChildRemoved:Connect(UpdateBulkBanVisibility)
UpdateBulkBanVisibility() -- inferred equivalent call