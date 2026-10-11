local ViewStoreHandler = {
	CURRENT_STORE_INFO = nil,
	TRAFFIC_SOURCE = nil,
	THIS_IS_MY_STORE = false,
	IN_EDIT_MODE = false
}
local parentModule = require(script.Parent)
local ReviewsHandler = require(script.ReviewsHandler)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local UserService = game:GetService("UserService")
local LocalPlayer = game.Players.LocalPlayer
local CommunityStoresRemoteFunction = game.ReplicatedStorage.Events:WaitForChild("CommunityStoresRemoteFunction")
local CommunityStoresBindableEvent = game.ReplicatedStorage.Events:WaitForChild("CommunityStoresBindableEvent")
local CommunityStoresRemoteEvent = game.ReplicatedStorage.Events:WaitForChild("CommunityStoresRemoteEvent")
local v = {}
local main = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores"):WaitForChild("Holder"):WaitForChild("Main")
local frames = main:WaitForChild("Frames")
local prompts = main:WaitForChild("Prompts")
local viewStore = frames:WaitForChild("ViewStore")
local header = viewStore:WaitForChild("Header")
local storeLayout = viewStore:WaitForChild("StoreLayout")
local storeInfo = storeLayout:WaitForChild("_StoreInfo")
local reviewsPublicity = storeLayout:WaitForChild("_Reviews"):WaitForChild("ReviewsTitle"):WaitForChild("ReviewsPublicity")
local toggleEditMode = header:WaitForChild("ToggleEditMode")

function CreateSection(p)
	local child = script.Sections:FindFirstChild(p.Type)

	if child then
		local module = require(child)
		local folder = module:New(p)

		if folder then
			folder:SetAttribute("SectionType", p.Type)
			folder.Parent = storeLayout

			if ViewStoreHandler.THIS_IS_MY_STORE then
				for _, descendant in pairs(folder:GetDescendants()) do
					if descendant:GetAttribute("EditModeElement") then
						descendant.Visible = ViewStoreHandler.IN_EDIT_MODE
					end
				end

				folder:GetAttributeChangedSignal("Reload"):Connect(function()
					ViewStoreHandler:ToggleUnsavedChangesNoticeVisibility(true)
				end)
				folder.Destroying:Once(function()
					ViewStoreHandler:ToggleUnsavedChangesNoticeVisibility(true)
				end)
				local header2 = folder:FindFirstChild("Header")
				local ownerControls = header2 and header2:FindFirstChild("OwnerControls")
				local headerText = header2 and header2:FindFirstChild("HeaderText")
				local rename = headerText and headerText:FindFirstChild("Rename")

				if rename then
					rename.Activated:Connect(function()
						local v2 = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
							PromptText = "Rename Section",
							PlaceholderText = "Enter new name..",
							DefaultText = headerText.Text,
							AllowEmptyText = true,
							ReturnFilteredText = true,
							MinCharacters = 0,
							MaxCharacters = 32,
							FramePosition = UDim2.fromScale(0.65, 0.5)
						})

						if v2 then
							folder.Configs:SetAttribute("HeaderText", v2)
							folder:SetAttribute("Reload", (folder:GetAttribute("Reload") or 0) + 1)
						end
					end)
				end

				if ownerControls then
					local moveUp = ownerControls:FindFirstChild("MoveUp")
					local moveDown = ownerControls:FindFirstChild("MoveDown")
					local configure = ownerControls:FindFirstChild("Configure")
					local delete = ownerControls:FindFirstChild("Delete")
					moveUp.Activated:Connect(function()
						local v2 = NormalizeSectionLayoutOrders()
						local index = table.find(v2, folder)

						if index > 1 then
							local y = folder.AbsolutePosition.Y
							folder.LayoutOrder -= 1
							v2[index - 1].LayoutOrder += 1
							local v3 = folder.AbsolutePosition.Y - y
							TweenService:Create(
								storeLayout,
								TweenInfo.new(0.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut),
								{
									CanvasPosition = storeLayout.CanvasPosition + Vector2.new(0, v3)
								}
							):Play()
							ViewStoreHandler:ToggleUnsavedChangesNoticeVisibility(true)
						end
					end)
					moveDown.Activated:Connect(function()
						local v2 = NormalizeSectionLayoutOrders()
						local index = table.find(v2, folder)

						if index < #v2 then
							local y = folder.AbsolutePosition.Y
							folder.LayoutOrder += 1
							v2[index + 1].LayoutOrder -= 1
							local v3 = folder.AbsolutePosition.Y - y
							TweenService:Create(
								storeLayout,
								TweenInfo.new(0.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut),
								{
									CanvasPosition = storeLayout.CanvasPosition + Vector2.new(0, v3)
								}
							):Play()
							ViewStoreHandler:ToggleUnsavedChangesNoticeVisibility(true)
						end
					end)

					if configure then
						configure.Activated:Connect(function()
							local module2 = require(script.Sections[folder:GetAttribute("SectionType")])
							module2:Configure(folder)
						end)
					end

					if delete then
						delete.Activated:Connect(function()
							ModalPrompt.Prompt({
								Title = "Delete section?",
								Text = "Are you sure you would like to delete this section?",
								Buttons = {
									{ Text = "Cancel" },
									{
										Text = "Delete",
										OnClick = function()
											folder:Destroy()
										end
									}
								}
							})
						end)
					end
				end
			end
		end
	else
		warn("No module found for Store Section:", p.Type, p)
	end
end

function ViewStoreHandler:ToggleEditMode(IN_EDIT_MODE: boolean?)
	if IN_EDIT_MODE == nil then
		ViewStoreHandler.IN_EDIT_MODE = not ViewStoreHandler.IN_EDIT_MODE
	else
		ViewStoreHandler.IN_EDIT_MODE = IN_EDIT_MODE
	end

	toggleEditMode.Text = ViewStoreHandler.IN_EDIT_MODE and "Done" or "Edit"

	for _, descendant in pairs(viewStore:GetDescendants()) do
		if descendant:GetAttribute("EditModeElement") then
			descendant.Visible = ViewStoreHandler.IN_EDIT_MODE
		end
	end

	for _, child in pairs(storeLayout:GetChildren()) do
		if not child:GetAttribute("SectionType") then
			continue
		end

		local header2 = child:FindFirstChild("Header")

		if header2 then
			if ViewStoreHandler.IN_EDIT_MODE then
				header2.Visible = true
			else
				local headerText = header2:FindFirstChild("HeaderText")

				if headerText and string.gsub(headerText.Text, "%s", "") == "" then
					header2.Visible = false
				else
					header2.Visible = true
				end
			end
		end

		local child2 = script.Sections:FindFirstChild(child:GetAttribute("SectionType"))

		if not child2 then
			continue
		end

		local module = require(child2)

		if module.OnEditModeToggled then
			module.OnEditModeToggled(child, ViewStoreHandler.IN_EDIT_MODE)
		end
	end
end

local function Benchmark(_: string) end

function ViewStoreHandler:LoadStore(id: string, TRAFFIC_SOURCE: string?, sponsorId: string?)
	parentModule:ToggleOpen(true)
	parentModule:DisplayFrame("Loading")
	Clear()
	storeLayout.CanvasPosition = Vector2.new(0, 0)
	ViewStoreHandler:ToggleUnsavedChangesNoticeVisibility(false)
	local success, result = pcall(function()
		if not tonumber(id) then
			return CommunityStoresRemoteFunction:InvokeServer({
				Action = "GetStoreFromId",
				Id = id,
				TrafficSource = TRAFFIC_SOURCE,
				SponsorId = sponsorId
			})
		end

		local result = CommunityStoresRemoteFunction:InvokeServer({
				Action = "SearchStores",
				Owner = tonumber(id),
				SortType = "Most Popular",
				BatchSize = 1
			}).Result
			or {}

		if #result > 0 then
			id = result[1] and result[1].Id
			return CommunityStoresRemoteFunction:InvokeServer({
				Action = "GetStoreFromId",
				Id = id,
				TrafficSource = TRAFFIC_SOURCE,
				SponsorId = sponsorId
			})
		else
			return {
				Success = false,
				Message = "<font color=\"#ff0000\">[Error]:</font> No stores were found by this creator."
			}
		end
	end)

	if not (success and result.Success and result.Result) then
		parentModule:DisplayFrame(frames.HomePage)
		return game.ReplicatedStorage.Events.ClientPopupMessage:Fire(result.Message)
	end

	local result2 = result.Result
	ViewStoreHandler.CURRENT_STORE_INFO = result2
	ViewStoreHandler.TRAFFIC_SOURCE = TRAFFIC_SOURCE
	ViewStoreHandler.THIS_IS_MY_STORE = result2.Owner == LocalPlayer.UserId
	local success2, result3 = pcall(function()
		return UserService:GetUserInfosByUserIdsAsync({ result2.Owner })[1]
	end)

	if result3 == nil then
		success2 = false
	end

	warn(`Loading Store: {result2.Id} StoreInfo:`, result2)
	header.StoreName.Text = result2.Name
	storeInfo.TextLabel.Text = `{result2.Published and "" or "Unpublished"} Store by {success2 and result3.Username or result2.OwnerName or "N/A"}`
	storeInfo.VerifiedBadge.Visible = success2 and result3.HasVerifiedBadge or false
	storeInfo.StoreImage.Image = (result2.Image ~= 0 and tonumber(result2.Image) and true or false)
		and `rbxthumb://type={result2.ImageType or "Asset"}&id={result2.Image}&w=150&h=150`
		or `rbxthumb://type=AvatarHeadShot&id={result2.Owner}&w=48&h=48`
	storeInfo.AvatarImage.Image = `rbxthumb://type=AvatarHeadShot&id={result2.Owner}&w=48&h=48`
	storeInfo.FavoriteButton.Image = table.find(
			string.split(LocalPlayer:GetAttribute("FavoriteStores") or "", ","),
			result2.Id
		)
		and storeInfo.FavoriteButton:GetAttribute("FavoritedImage")
		or storeInfo.FavoriteButton:GetAttribute("UnfavoritedImage")
	local layout = result2.Layout

	if not layout then
		local DefaultStoreLayout = require(script.DefaultStoreLayout)
		layout = DefaultStoreLayout:GetDefaultStoreLayoutFor(result2.Owner)
	end

	local count = 0

	for k, v2 in pairs(layout) do
		("LoadSection%*: %*"):format(k, v2.Type)
		local v3 = v2
		task.defer(function()
			if v3.HeaderText then
				v3.HeaderText = v3.HeaderText
			end

			CreateSection(v3)
			count += 1
		end)
		task.wait(0.05)
	end

	repeat
		task.wait()
	until #layout <= count

	toggleEditMode.Visible = ViewStoreHandler.THIS_IS_MY_STORE
	viewStore.CreateNewSection.Visible = ViewStoreHandler.THIS_IS_MY_STORE
	storeInfo.RightAligned.UnpublishedStoreWarning.Visible = not result2.Published and ViewStoreHandler.THIS_IS_MY_STORE
	storeInfo.RightAligned.ConfigureStoreDetails.Visible = ViewStoreHandler.THIS_IS_MY_STORE
	storeInfo.RightAligned.ViewStoreAnalytics.Visible = ViewStoreHandler.THIS_IS_MY_STORE
		or LocalPlayer.UserId == 61648063
		or LocalPlayer.UserId == 1982430344
	storeInfo.RightAligned.SponsorStore.Visible = result2.Published and ViewStoreHandler.THIS_IS_MY_STORE
		or LocalPlayer.UserId == 61648063
		or LocalPlayer.UserId == 1982430344
	storeInfo.RightAligned.ModerateStore.Visible = LocalPlayer:GetAttribute("SeniorGameModerator")
	ViewStoreHandler:ToggleEditMode(false)

	if result2.Warnings and #result2.Warnings > 0 and ViewStoreHandler.THIS_IS_MY_STORE then
		local warning = result2.Warnings[#result2.Warnings]
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			`<font color="#ff0000">[Warning]:</font> {warning.Reason or "Reason N/A"}`,
			7.5
		)
	end

	reviewsPublicity:SetAttribute("ReviewsArePrivate", result2.ReviewsArePrivate or false)
	task.defer(function()
		ReviewsHandler:DisplayReviews(result2)
	end)
	parentModule:DisplayFrame(viewStore)
end

function ViewStoreHandler:SaveStore()
	ViewStoreHandler:ToggleUnsavedChangesNoticeVisibility(false)
	local update = {
		Name = header.StoreName.Text,
		Image = tonumber(string.match(storeInfo.StoreImage.Image, "id=(%d+)")) or 0,
		ImageType = string.match(storeInfo.StoreImage.Image, "type=(%a+)"),
		Layout = {},
		ReviewsArePrivate = reviewsPublicity:GetAttribute("ReviewsArePrivate")
	}
	local v2 = NormalizeSectionLayoutOrders()

	for _, v3 in pairs(v2) do
		local module = require(script.Sections[v3:GetAttribute("SectionType")])
		local serialized = module:Serialize(v3)
		table.insert(update.Layout, serialized)
	end

	if #update.Layout == 0 then
		update.Layout = nil
	end

	game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Saving Store..")
	local v3 = CommunityStoresRemoteFunction:InvokeServer({
		Action = "UpdateStore",
		Id = ViewStoreHandler.CURRENT_STORE_INFO.Id,
		Update = update
	})

	if not v3.Success then
		ViewStoreHandler:ToggleUnsavedChangesNoticeVisibility(true)
	end

	if v3.Message then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v3.Message)
	end

	return update
end

function NormalizeSectionLayoutOrders()
	local children = {}

	for _, child in pairs(storeLayout:GetChildren()) do
		if child:GetAttribute("SectionType") then
			table.insert(children, child)
		end
	end

	table.sort(children, function(a, b)
		return a.AbsolutePosition.Y < b.AbsolutePosition.Y
	end)

	for k, v2 in pairs(children) do
		v2.LayoutOrder = k
	end

	return children
end

function Clear()
	for _, connection in pairs(v) do
		connection:Disconnect()
	end

	v = {}

	for _, guiObject in pairs(storeLayout:GetChildren()) do
		if guiObject:IsA("GuiObject") and guiObject:GetAttribute("SectionType") ~= nil then
			guiObject:Destroy()
		end
	end
end

local createNewSection = prompts:WaitForChild("CreateNewSection")

for _, button in pairs(createNewSection.Options.ScrollingFrame:GetChildren()) do
	if not button:IsA("GuiButton") then
		continue
	end

	local v2 = button
	button.Activated:Connect(function()
		createNewSection.Visible = false

		if v2.Name == "DuplicateExistingSection" then
			if v2.Name == "DuplicateExistingSection" then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
					"Click on the section that you would like to duplicate",
					7
				)
				local inputBeganConnection = nil
				inputBeganConnection = UserInputService.InputBegan:Connect(function(input, _: boolean)
					if
						input.UserInputType == Enum.UserInputType.Touch
						or input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Gamepad1
					then
						inputBeganConnection:Disconnect()

						local function GetClickedSection()
							local v3 = NormalizeSectionLayoutOrders()

							for _, v4 in pairs(LocalPlayer.PlayerGui:GetGuiObjectsAtPosition(
								input.Position.X,
								input.Position.Y
							) or {}) do
								for _, ancestor in pairs(v3) do
									if v4:IsDescendantOf(ancestor) then
										return ancestor
									end
								end
							end
						end

						local clickedSection = GetClickedSection()

						if clickedSection == nil then
							game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Section duplication has been cancelled.")
						else
							local module = require(script.Sections[clickedSection:GetAttribute("SectionType")])
							local serialized = module:Serialize(clickedSection)
							CreateSection(serialized)
							NormalizeSectionLayoutOrders()
							ViewStoreHandler:ToggleUnsavedChangesNoticeVisibility(true)
							game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Section has been duplicated!")
						end
					end
				end)
			end
		else
			local v3 = NormalizeSectionLayoutOrders()
			local success, result = pcall(function()
				for _, v4 in pairs(v3) do
					if v4.AbsolutePosition.Y > storeLayout.AbsolutePosition.Y then
						return v4.LayoutOrder - 1
					end
				end

				return #v3 + 1
			end)
			CreateSection({
				Type = v2.Name,
				LayoutOrder = success and result or #v3 + 1
			})
			NormalizeSectionLayoutOrders()
			ViewStoreHandler:ToggleUnsavedChangesNoticeVisibility(true)
		end
	end)
end

createNewSection.Options.Exit.Activated:Connect(function()
	createNewSection.Visible = false
end)
viewStore.CreateNewSection.Activated:Connect(function()
	parentModule:DisplayPrompt(createNewSection)
end)
reviewsPublicity:GetAttributeChangedSignal("ReviewsArePrivate"):Connect(function()
	reviewsPublicity.Text = `Reviews: {reviewsPublicity:GetAttribute("ReviewsArePrivate") and "Private" or "Public"}`
end)
reviewsPublicity.Activated:Connect(function()
	reviewsPublicity:SetAttribute("ReviewsArePrivate", not reviewsPublicity:GetAttribute("ReviewsArePrivate"))

	if reviewsPublicity:GetAttribute("ReviewsArePrivate") then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Reviews are now <font color=\"#ff0000\">private</font>. Only you can see this store's reviews & comments.")
	else
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Reviews are now <font color=\"#00ff00\">public</font>. Everyone can see this store's reviews and comments.")
	end

	ViewStoreHandler:ToggleUnsavedChangesNoticeVisibility(true)
end)
storeInfo.FavoriteButton.Activated:Connect(function()
	local v2 = CommunityStoresRemoteFunction:InvokeServer({
		Action = "ToggleFavorite",
		StoreId = ViewStoreHandler.CURRENT_STORE_INFO.Id
	})
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v2.Message)

	if v2.Success then
		storeInfo.FavoriteButton.Image = storeInfo.FavoriteButton:GetAttribute(v2.IsFavorited and "FavoritedImage" or "UnfavoritedImage")
	end
end)
storeInfo.RightAligned.UnpublishedStoreWarning.Activated:Connect(function()
	ModalPrompt.Prompt({
		Title = "Publish store?",
		Text = "Would you like to publish this store and make it public?",
		Buttons = {
			{ Text = "Cancel" },
			{
				Text = "Publish",
				OnClick = function()
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Publishing your store..", 1.5)
					local canCreateStoreEligibilityCheck, v2 = parentModule:CanCreateStoreEligibilityCheck(true)

					if not canCreateStoreEligibilityCheck then
						return game.ReplicatedStorage.Events.ClientPopupMessage:Fire(`<font color="#ff0000">[Error]:</font> Sorry, you do not meet the eligibility requirements to publish your store at this time. Reason: {v2 or "N/A"}`)
					end

					local v3 = CommunityStoresRemoteFunction:InvokeServer({
						Action = "PublishStore",
						Id = ViewStoreHandler.CURRENT_STORE_INFO.Id
					})

					if v3.Success then
						storeInfo.RightAligned.UnpublishedStoreWarning.Visible = false
					end

					game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v3.Message)
				end
			}
		}
	})
end)
storeInfo.RightAligned.ModerateStore.Activated:Connect(function()
	parentModule:DisplayPrompt(prompts.ModerateStorePrompt)
end)
prompts.ModerateStorePrompt.Options.Exit.Activated:Connect(function()
	parentModule:DisplayPrompt(nil)
end)

for _, button in pairs(prompts.ModerateStorePrompt.Options.List:GetChildren()) do
	if not button:IsA("GuiButton") then
		continue
	end

	local v2 = button
	button.Activated:Connect(function()
		ModalPrompt.Prompt({
			Title = `{v2.Text} this store?`,
			Text = `Are you sure you would like to {v2.Text} this store?`,
			Buttons = {
				{ Text = "Cancel" },
				{
					Text = v2.Text,
					OnClick = function()
						local reason = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
							PromptText = "Enter a reason for this action\nThis will be visible to the store owner.",
							PlaceholderText = "<Enter Reason>"
						})
						local renameTo

						if v2.Name == "Rename" then
							renameTo = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
								PromptText = "What would you like to rename this store to?",
								DefaultText = ViewStoreHandler.CURRENT_STORE_INFO.Name or ""
							})
						end

						if reason then
							local v3 = CommunityStoresRemoteFunction:InvokeServer({
								Action = "ModerateStore",
								StoreId = ViewStoreHandler.CURRENT_STORE_INFO.Id,
								ModerationAction = v2.Name,
								Reason = reason,
								RenameTo = renameTo
							})
							game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v3.Message)
						end
					end
				}
			}
		})
	end)
end

toggleEditMode.Activated:Connect(function()
	if ViewStoreHandler.THIS_IS_MY_STORE then
		ViewStoreHandler:ToggleEditMode()
	else
		toggleEditMode.Visible = false
	end
end)
local configureStoreDetails = prompts:WaitForChild("ConfigureStoreDetails")
storeInfo.RightAligned.ConfigureStoreDetails.Activated:Connect(function()
	configureStoreDetails.Options.List.StoreConfig.StoreImage.Image = string.gsub(
		storeInfo.StoreImage.Image,
		"&w=%d+&h=%d+",
		"&w=420&h=420"
	)
	configureStoreDetails.Options.List.StoreConfig.Input.EnterStoreName.Text = header.StoreName.Text
	configureStoreDetails.Options.List.StoreConfig.Input.StoreImage.ImageID.Text = string.match(storeInfo.StoreImage.Image, "id=(%d+)")
		or ""
	configureStoreDetails.Options.List.StoreConfig.Input.StoreImage.ImageTypeDropdownSelection:SetAttribute(
		"Value",
		string.match(storeInfo.StoreImage.Image, "type=(%a+)") or "Asset"
	)
	parentModule:DisplayPrompt(configureStoreDetails)
end)
configureStoreDetails.Options.List.ApplyOrCancel.Apply.Activated:Connect(function()
	if #configureStoreDetails.Options.List.StoreConfig.Input.EnterStoreName.Text > 50 then
		return game.ReplicatedStorage.Events.ClientPopupMessage:Fire(`<font color="#ff0000">[Error]:</font> {50} Max Characters Allowed for Store Name!`)
	end

	configureStoreDetails.Visible = false
	local text = configureStoreDetails.Options.List.StoreConfig.Input.EnterStoreName.Text

	if string.gsub(text, "%s", "") == "" then
		header.StoreName.Text = LocalPlayer.Name .. "'s Store"
	elseif text == LocalPlayer.Name .. "'s Store" or text == LocalPlayer.Name then
		header.StoreName.Text = text
	else
		local filterString = parentModule:FilterString(text, 2)
		header.StoreName.Text = filterString or "[Error Filtering Text]"

		if filterString ~= text then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Store name has been filtered.")
		end
	end

	local v2 = string.match(configureStoreDetails.Options.List.StoreConfig.Input.StoreImage.ImageID.Text, "%d+")
	local value = configureStoreDetails.Options.List.StoreConfig.Input.StoreImage.ImageTypeDropdownSelection:GetAttribute("Value")

	if v2 then
		storeInfo.StoreImage.Image = `rbxthumb://type={value}&id={v2}&w=150&h=150`
	else
		storeInfo.StoreImage.Image = `rbxthumb://type=AvatarHeadShot&id={LocalPlayer.UserId}&w=150&h=150`
	end

	ViewStoreHandler:ToggleUnsavedChangesNoticeVisibility(true)
end)

local function UpdateStoreImagePreview()
	local v2 = string.match(configureStoreDetails.Options.List.StoreConfig.Input.StoreImage.ImageID.Text, "%d+")
	local value = configureStoreDetails.Options.List.StoreConfig.Input.StoreImage.ImageTypeDropdownSelection:GetAttribute("Value")
	configureStoreDetails.Options.List.StoreConfig.StoreImage.Image = v2
		and `rbxthumb://type={value}&id={v2}&w=420&h=420`
		or `rbxthumb://type=AvatarHeadShot&id={LocalPlayer.UserId}&w=420&h=420`
end

configureStoreDetails.Options.List.StoreConfig.Input.StoreImage.ImageID.FocusLost:Connect(UpdateStoreImagePreview)
configureStoreDetails.Options.List.StoreConfig.Input.StoreImage.ImageTypeDropdownSelection:GetAttributeChangedSignal("Value"):Connect(UpdateStoreImagePreview)
configureStoreDetails.Options.Exit.Activated:Connect(function()
	configureStoreDetails.Visible = false
end)
configureStoreDetails.Options.List.ApplyOrCancel.Cancel.Activated:Connect(function()
	configureStoreDetails.Visible = false
end)
configureStoreDetails.Options.List.StoreConfig.Input.TransferOwnership.Activated:Connect(function()
	local v2 = game.ReplicatedStorage.Events.ClientPromptTextInput:Invoke({
		PromptText = "Enter the username of the person you would like to transfer this store to.",
		PlaceholderText = "<Enter Username>"
	})

	if not v2 or string.gsub(v2, "%s", "") == "" then
		return
	end

	local success, result = pcall(function()
		return game.Players:GetUserIdFromNameAsync(v2)
	end)

	if not (success and result) then
		return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Could not find a user with that username.")
	end

	if result == LocalPlayer.UserId then
		return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> You cannot transfer a store to yourself.")
	end

	ModalPrompt.Prompt({
		Title = "Transfer ownership?",
		Text = `Are you sure you would like to transfer ownership of "<b>{header.StoreName.Text}</b>" to <b>{v2}</b>?\n\nThey will need to accept the request before the transfer completes.`,
		Buttons = {
			{ Text = "Cancel" },
			{
				Text = "Transfer",
				OnClick = function()
					local v3 = CommunityStoresRemoteFunction:InvokeServer({
						Action = "InitiateStoreOwnershipTransfer",
						StoreId = ViewStoreHandler.CURRENT_STORE_INFO.Id,
						TransferToUserId = result
					})

					if v3 and v3.Message then
						game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v3.Message)
					end

					if v3 and v3.Success then
						configureStoreDetails.Visible = false
					end
				end
			}
		}
	})
end)

function ViewStoreHandler:ToggleUnsavedChangesNoticeVisibility(p)
	if not ViewStoreHandler.THIS_IS_MY_STORE then
		p = false
	end

	TweenService:Create(
		viewStore.UnsavedChangesNotice,
		TweenInfo.new(0.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
		p and { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10) } or {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 1, 0)
		}
	):Play()
end

local v2 = true
viewStore.UnsavedChangesNotice.SaveChanges.Activated:Connect(function()
	if not v2 then
		return
	end

	v2 = false
	task.delay(3, function()
		v2 = true
	end)
	ViewStoreHandler:SaveStore()
end)
viewStore.Back.Activated:Connect(function()
	if ViewStoreHandler.TRAFFIC_SOURCE == "SearchResults" then
		parentModule:DisplayFrame(frames.BrowseStores)
	else
		parentModule:DisplayFrame(frames.HomePage)
	end
end)
CommunityStoresBindableEvent.Event:Connect(function(data)
	if data.Action == "LoadStore" then
		ViewStoreHandler:LoadStore(data.Id, data.TrafficSource, data.SponsorId)
	end
end)
CommunityStoresRemoteEvent.OnClientEvent:Connect(function(data)
	if data.Action == "ViewStore" then
		ViewStoreHandler:LoadStore(data.StoreId, data.TrafficSource)
	end
end)
game.TextChatService.ChatCommands.MyStore.Triggered:Connect(function(_, _: string)
	ViewStoreHandler:LoadStore(LocalPlayer.UserId, "ChatCommand")
end)
game.TextChatService.ChatCommands.ViewUGCStore.Triggered:Connect(function(_, value: string)
	local v3 = string.match(value:lower(), "^/store%s*([%w_%s]+)")
	local success, result = pcall(function()
		return game.Players:GetUserIdFromNameAsync(v3)
	end)

	if success and result then
		ViewStoreHandler:LoadStore(result, "ChatCommand")
	else
		return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Invalid username provided.")
	end
end)

local function DetectRenderedGuiObjects()
	for _, guiObject in pairs(storeLayout:GetChildren()) do
		if not guiObject:IsA("GuiObject") then
			continue
		end

		local visible = viewStore.Visible

		if visible then
			if guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y > storeLayout.AbsolutePosition.Y then
				visible = guiObject.AbsolutePosition.Y < storeLayout.AbsolutePosition.Y + storeLayout.AbsoluteSize.Y
			else
				visible = false
			end
		end

		guiObject:SetAttribute("IsRendered", visible)
	end
end

viewStore:GetPropertyChangedSignal("Visible"):Connect(DetectRenderedGuiObjects)
storeLayout:GetPropertyChangedSignal("CanvasPosition"):Connect(DetectRenderedGuiObjects)
storeLayout.ChildAdded:Connect(function()
	task.wait(0.05)
	DetectRenderedGuiObjects()
end)
storeLayout.ChildRemoved:Connect(DetectRenderedGuiObjects)
return ViewStoreHandler