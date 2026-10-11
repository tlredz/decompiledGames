local LocalPlayer = game.Players.LocalPlayer
local AvatarEditorService = game:GetService("AvatarEditorService")
local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local TweenService = game:GetService("TweenService")
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local PurchasePrompter = require(game.ReplicatedStorage.CatalogModule.PurchasePrompter)
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local GuiService = game:GetService("GuiService")
local clientSaveOutfitToRoblox = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("ClientSaveOutfitToRoblox")
MIN_ITEMS_FOR_QUICK_BUY_OPTION = 2
local saveOutfitToRobloxV3 = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("SaveOutfitToRobloxV3")
local scriptTemplates = saveOutfitToRobloxV3:WaitForChild("ScriptTemplates")
local holder = saveOutfitToRobloxV3:WaitForChild("Holder")
local main = holder:WaitForChild("Main")
local topbarKeepOutPadding = holder:WaitForChild("TopbarKeepOutPadding")
local backgroundTransparency = holder.BackgroundTransparency
local pageHolder = main:WaitForChild("PageHolder")
local ownedItems = pageHolder.StageTwo_OwnershipCheck.OwnedItems
local unownedItems = pageHolder.StageTwo_OwnershipCheck.UnownedItems
local list = ownedItems.List
local list2 = unownedItems.List
local quickBuy = list2.QuickBuy
local v = nil
local v2 = nil
local active = false
holder.Visible = false
local v3 = {}

function ClearConnections()
	for _, connection in pairs(v3) do
		connection:Disconnect()
	end

	v3 = {}
end

function DisplayEmptyItemsListMessages()
	for _, v4 in pairs({ ownedItems, unownedItems }) do
		local visible = true

		for _, guiObject in pairs(v4.List:GetChildren()) do
			if not (guiObject:IsA("GuiObject") and CollectionService:HasTag(
				guiObject,
				script:GetFullName() .. ":ListedItem"
			)) then
				continue
			end

			visible = false
			break
		end

		v4.NothingInListText.Visible = visible
	end
end

function UpdateQuickBuyButtonVisibility()
	local count = 0

	for _, instance in pairs(list2:GetChildren()) do
		if CollectionService:HasTag(instance, script:GetFullName() .. ":ListedItem") then
			count += 1
		end
	end

	quickBuy.Visible = MIN_ITEMS_FOR_QUICK_BUY_OPTION <= count
end

function AdvanceToStage(p, state)
	ClearConnections()

	if p == 1 then
		main.Exit.Visible = true
		pageHolder.StageOne_HowToSave.Options.RobloxAvatar.ImageLabel.Image = "rbxthumb://type=Avatar&id=" .. LocalPlayer.UserId .. "&w=420&h=420"
		ToggleOpen(true)
		local activatedConnection = pageHolder.StageOne_HowToSave.Options.NewRobloxOutfit.Activated:Connect(function()
			state.SaveAs = "NewRobloxOutfit"
			AdvanceToStage(2, state)
		end)
		local activatedConnection2 = pageHolder.StageOne_HowToSave.Options.RobloxAvatar.Activated:Connect(function()
			state.SaveAs = "RobloxAvatar"
			AdvanceToStage(2, state)
		end)
		table.insert(v3, activatedConnection)
		table.insert(v3, activatedConnection2)
		pageHolder.UIPageLayout.Animated = false
		pageHolder.UIPageLayout:JumpTo(pageHolder.StageOne_HowToSave)
		pageHolder.UIPageLayout.Animated = true
	elseif p == 2 then
		for _, v4 in pairs(CollectionService:GetTagged(script:GetFullName() .. ":ListedItem")) do
			v4:Destroy()
		end

		task.defer(function(_)
			pageHolder.StageTwo_OwnershipCheck.ViewportHolder.Holder:ClearAllChildren()
			local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(
				state.HumanoidDescription,
				state.RigType
			)
			draggableVPFNPC.Parent = pageHolder.StageTwo_OwnershipCheck.ViewportHolder.Holder
			draggableVPFNPC:SetAttribute("ZoomingEnabled", false)
			draggableVPFNPC:SetAttribute("DraggingDisabled", true)
		end)

		local function DisplayItemsOntoList(items, p2, list3)
			for _, item in pairs(items) do
				local clone = scriptTemplates.ItemOwnershipListItem:Clone()
				clone.Name = p2.Name .. ":" .. item.Id
				clone.Info.ItemName.Text = item.Name
				clone.Info.OwnershipStatus.Text = item.Owned and "Owned" or "Not Owned"
				clone.Info.OwnershipStatus.TextColor3 = item.Owned and Color3.fromRGB(85, 255, 127)
					or Color3.fromRGB(255, 67, 67)
				clone.ItemImage.Price.Amount.Text = item.PriceStatus
					or CatalogModule:GetPriceFromItemDetails(item)
					or "N/A"
				clone.ItemImage.Price.RobuxIcon.Visible = item.PriceStatus == nil
				clone.ItemImage.Image = "rbxthumb://type=" .. (p2 == Enum.AvatarItemType.Asset and "Asset" or "BundleThumbnail") .. "&id=" .. item.Id .. "&w=150&h=150"
				clone.LayoutOrder = (p2 ~= Enum.AvatarItemType.Asset or not item.AssetType) and 999
					or CatalogModule:GetLayoutOrderFromAssetType(item.AssetType)
					or 999
				CollectionService:AddTag(clone, script:GetFullName() .. ":ListedItem")
				clone.Parent = list3
				clone:SetAttribute("PriceStatus", item.PriceStatus)

				if item.CreatorTargetId == 1 and item.AssetType == Enum.AssetType.Head.Name and item.IsOffSale then
					clone.ItemImage.Price.Amount.Text = "⚠ Click Me"
					clone:SetAttribute("SuspectedConversionToDynamicHead", true)
				end

				if list3 ~= list2 then
					continue
				end

				local v4 = item
				clone.Activated:Connect(function()
					if clone.Parent ~= list2 then
						return
					end

					if p2 == Enum.AvatarItemType.Bundle then
						PurchasePrompter:PromptItemPurchase(v4.Id, Enum.AvatarItemType.Bundle)
					elseif clone:GetAttribute("SuspectedConversionToDynamicHead") then
						if ModalPrompt.Prompt({
							Title = "Find dynamic head?",
							Text = "This classic head may have been replaced by a dynamic head. Should we try and find it?",
							Buttons = {
								{ Text = "Skip" },
								{ Text = "Find", Id = "Confirm" }
							}
						}) == "Confirm" then
							game.ReplicatedStorage.Events.PopupMessage:FireServer("Finding dynamic head bundle...", 2.5)
							local catalogSearchParams = CatalogSearchParams.new()
							catalogSearchParams.Limit = 10
							catalogSearchParams.BundleTypes = { Enum.BundleType.BodyParts, Enum.BundleType.DynamicHead }
							catalogSearchParams.SearchKeyword = string.gsub(v4.Name:lower(), "%shead", "")
							catalogSearchParams.CreatorName = "Roblox"
							catalogSearchParams.IncludeOffSale = true
							local currentPage = AvatarEditorService:SearchCatalog(catalogSearchParams):GetCurrentPage()
							warn("ReSULTs:", currentPage)
							local v5 = currentPage[1]

							if not v5 then
								game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Sorry, we could not find which bundle this head belongs to.")
								return
							end

							warn("BundleId:", v5.Id)
							local itemDetails = ItemDetailsFetcher:GetItemDetails(v5.Id, Enum.AvatarItemType.Bundle, 1)
							print("ResultItemDetails:", itemDetails)

							if itemDetails then
								local ids = {}

								for _, bundledItem in pairs(itemDetails.BundledItems) do
									if bundledItem.Type == "Asset" then
										table.insert(ids, bundledItem.Id)
									end
								end

								local batchItemDetails = ItemDetailsFetcher:GetBatchItemDetails(
										ids,
										Enum.AvatarItemType.Asset,
										1
									)
									or {}
								print("BundledItems:", batchItemDetails)
								local id = 0
								local id2 = 0

								for _, batchItemDetail in pairs(batchItemDetails) do
									if batchItemDetail.AssetType == Enum.AssetType.DynamicHead.Name then
										id = batchItemDetail.Id
									elseif batchItemDetail.AssetType == Enum.AssetType.MoodAnimation.Name then
										id2 = batchItemDetail.Id
									end
								end

								print("DynamicHeadId:", id)

								if id == 0 then
									game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Sorry, we could not find the new dynamic head.")
								elseif ModalPrompt.Prompt({
									Title = "Is this the correct head?",
									Text = `We found "{itemDetails.Name}". Use this head?`,
									Image = `rbxthumb://type=Asset&id={id}&w=150&h=150`,
									Buttons = {
										{ Text = "No" },
										{ Text = "Yes", Id = "Confirm" }
									}
								}) == "Confirm" then
									state.HumanoidDescription.Head = id
									state.HumanoidDescription.MoodAnimation = id2
									clone:SetAttribute("ConvertedToDynamicHeadId", id)
									clone.Name = `Bundle:{v5.Id}`
									clone.ItemImage.Image = "rbxthumb://type=Asset&id=" .. id .. "&w=150&h=150"
									clone.Info.OwnershipStatus.Text = itemDetails.Owned and "Owned" or "Not Owned"
									clone.Info.OwnershipStatus.TextColor3 = itemDetails.Owned
										and Color3.fromRGB(85, 255, 127)
										or Color3.fromRGB(255, 67, 67)
									clone.ItemImage.Price.Amount.Text = itemDetails.PriceStatus
										or CatalogModule:GetPriceFromItemDetails(itemDetails)
										or "N/A"
									clone.ItemImage.Price.RobuxIcon.Visible = itemDetails.PriceStatus == nil
									clone:SetAttribute("PriceStatus", itemDetails.PriceStatus)

									if not itemDetails.Owned then
										PurchasePrompter:PromptItemPurchase(v5.Id, Enum.AvatarItemType.Bundle)
										return
									end

									game.ReplicatedStorage.Events.ClientPopupMessage:Fire("This head has been found in your inventory!")
									clone.Parent = list
								end
							end
						end
					else
						PurchasePrompter:PromptItemPurchase(v4.Id)
					end
				end)
			end
		end

		main.Exit.Visible = false
		ownedItems.NothingInListText.Visible = false
		unownedItems.NothingInListText.Visible = false
		ownedItems.LoadingCircle.Visible = true
		unownedItems.LoadingCircle.Visible = true
		unownedItems.Title.Text = "Unowned Items"
		quickBuy.Visible = false
		pageHolder.UIPageLayout:JumpTo(pageHolder.StageTwo_OwnershipCheck)
		local names = {}

		if state.IncludeGears then
			pcall(function()
				LocalPlayer.Character.Humanoid:UnequipTools()

				for _, tool in pairs(LocalPlayer.Backpack:GetChildren()) do
					if tool:IsA("Tool") and tonumber(tool.Name) then
						table.insert(names, (tonumber(tool.Name)))
					end
				end
			end)
		end

		local ownedAndUnownedItems, v4, v5, v6, v7, v8 = CatalogModule:GetOwnedAndUnownedItems(
			state.HumanoidDescription,
			names
		)
		DisplayItemsOntoList(ownedAndUnownedItems, Enum.AvatarItemType.Asset, list)
		DisplayItemsOntoList(v4, Enum.AvatarItemType.Bundle, list)
		DisplayItemsOntoList(v5, Enum.AvatarItemType.Asset, list2)
		DisplayItemsOntoList(v6, Enum.AvatarItemType.Bundle, list2)
		DisplayEmptyItemsListMessages()
		ownedItems.LoadingCircle.Visible = false
		unownedItems.LoadingCircle.Visible = false
		unownedItems.Title.Text = `Unowned Items ({NumbersUtil:addComas(v8)})`
		UpdateQuickBuyButtonVisibility()
		local v9 = true
		local activatedConnection = pageHolder.StageTwo_OwnershipCheck.SaveButton.Activated:Connect(function()
			if not v9 then
				return
			end

			v9 = false
			local count = 0
			local unownedAssetIds = {}

			for _, button in pairs(list2:GetChildren()) do
				if not (button:IsA("GuiButton") and button ~= quickBuy) then
					continue
				end

				local v10 = tonumber(string.match(button.Name, "%d+$"))
				count += 1

				if string.match(button.Name, "^Asset:") then
					table.insert(unownedAssetIds, v10)
				elseif string.match(button.Name, "^Bundle:") then
					for _, v11 in pairs(v7[v10] or {}) do
						table.insert(unownedAssetIds, v11.Id)
					end
				end

				if button:GetAttribute("ConvertedToDynamicHeadId") then
					table.insert(unownedAssetIds, button:GetAttribute("ConvertedToDynamicHeadId"))
				end
			end

			if count > 0 and ModalPrompt.Prompt({
				Title = "Unpurchased items",
				Text = "You still have " .. count .. " unpurchased item" .. (count == 1 and "" or "s") .. " in your outfit. Would you like to continue saving without " .. (count == 1 and "it" or "them") .. "?",
				Buttons = {
					{ Text = "Cancel" },
					{ Text = "Continue", Id = "Confirm" }
				}
			}) ~= "Confirm" then
				v9 = true
				return
			end

			state.HumanoidDescriptionWithoutUnownedItems = #unownedAssetIds == 0 and state.HumanoidDescription
				or game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
					Action = "CreateNewHumanoidDescriptionExcludingUnownedAssetIds",
					Properties = CatalogModule:ToDictionary(state.HumanoidDescription),
					UnownedAssetIds = unownedAssetIds
				})
			AdvanceToStage(3, state)
		end)
		table.insert(v3, activatedConnection)
	else
		if p ~= 3 then
			ToggleOpen(false)
			return
		end

		local humanoidDescriptionFromUserId = game.Players:GetHumanoidDescriptionFromUserId(LocalPlayer.UserId)
		state.HumanoidDescriptionWithoutUnownedItems:SetEmotes(humanoidDescriptionFromUserId:GetEmotes())
		state.HumanoidDescriptionWithoutUnownedItems:SetEquippedEmotes(humanoidDescriptionFromUserId:GetEquippedEmotes())
		local stageThree_OutfitSelection = pageHolder.StageThree_OutfitSelection
		stageThree_OutfitSelection.ViewportHolder:ClearAllChildren()
		local createDraggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(
			state.HumanoidDescriptionWithoutUnownedItems,
			state.RigType
		)
		createDraggableVPFNPC.Parent = stageThree_OutfitSelection.ViewportHolder

		if state.SaveAs == "RobloxAvatar" then
			ToggleOpen(false)
			AvatarEditorService:PromptSaveAvatar(state.HumanoidDescriptionWithoutUnownedItems, state.RigType)
		else
			task.delay(0.2, function()
				AvatarEditorService:PromptAllowInventoryReadAccess()
			end)

			if AvatarEditorService.PromptAllowInventoryReadAccessCompleted:Wait() == Enum.AvatarPromptResult.Success then
				for _, v4 in pairs(CollectionService:GetTagged(script:GetFullName() .. ":OutfitButton")) do
					v4:Destroy()
				end

				table.insert(v3, stageThree_OutfitSelection.ScrollingFrame.CreateNewOutfit.Activated:Connect(function()
					ToggleOpen(false)
					AvatarEditorService:PromptCreateOutfit(state.HumanoidDescriptionWithoutUnownedItems, state.RigType)
				end))

				local function AppendOutfits(currentPage)
					for _, item in pairs(currentPage) do
						local clone = stageThree_OutfitSelection.ScrollingFrame.UIGridLayout.OutfitButton:Clone()
						clone.Name = item.Id
						clone.TextLabel.Text = item.Name or "Unnamed Outfit"
						clone.Image = `rbxthumb://type=Outfit&id={item.Id}&w=420&h=420`
						clone:AddTag(script:GetFullName() .. ":OutfitButton")
						clone.Parent = stageThree_OutfitSelection.ScrollingFrame
						local v4 = item
						clone.Activated:Connect(function()
							ToggleOpen(false)
							AvatarEditorService:PromptUpdateOutfit(
								v4.Id,
								state.HumanoidDescriptionWithoutUnownedItems,
								state.RigType
							)
						end)
						local v5 = item
						clone.TopBar.Delete.Activated:Connect(function()
							AvatarEditorService:PromptDeleteOutfit(v5.Id)

							if AvatarEditorService.PromptDeleteOutfitCompleted:Wait() == Enum.AvatarPromptResult.Success then
								clone:Destroy()
							end
						end)
						local v6 = item
						clone.TopBar.Rename.Activated:Connect(function()
							AvatarEditorService:PromptRenameOutfit(v6.Id)

							if AvatarEditorService.PromptRenameOutfitCompleted:Wait() == Enum.AvatarPromptResult.Success then
								local outfitDetails = AvatarEditorService:GetOutfitDetails(v6.Id)
								clone.TextLabel.Text = outfitDetails.Name
							end
						end)
					end
				end

				table.insert(v3, stageThree_OutfitSelection.ManageOutfits.Activated:Connect(function()
					for _, v4 in pairs(CollectionService:GetTagged(script:GetFullName() .. ":OutfitButton")) do
						v4.TopBar.Visible = not v4.TopBar.Visible
					end
				end))
				local success, result = pcall(function()
					local outfits = AvatarEditorService:GetOutfits(Enum.OutfitSource.Created, Enum.OutfitType.Avatar)
					AppendOutfits(outfits:GetCurrentPage())

					if not outfits.IsFinished then
						outfits:AdvanceToNextPageAsync()
						AppendOutfits(outfits:GetCurrentPage())
					end
				end)

				if not success then
					warn("Error fetching outfits:", result)
				end

				pageHolder.UIPageLayout:JumpTo(stageThree_OutfitSelection)
				main.Exit.Visible = false
			else
				ToggleOpen(false)
				AvatarEditorService:PromptCreateOutfit(state.HumanoidDescriptionWithoutUnownedItems, state.RigType)
			end
		end
	end
end

clientSaveOutfitToRoblox.Event:Connect(function(p, p2, p3, flag: boolean?, flag2: boolean?)
	local includeGears = p == nil
	local humanoidDescription = p or LocalPlayer.Character.Humanoid:GetAppliedDescription()
	local rigType = p3 or LocalPlayer.Character.Humanoid.RigType
	v = p2
	v2 = flag

	if flag then
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(false, {}, true)
	end

	active = flag2 == true
	AdvanceToStage(1, {
		HumanoidDescription = humanoidDescription,
		IncludeGears = includeGears,
		RigType = rigType
	})
end)

for _, v4 in pairs({ ownedItems.LoadingCircle, unownedItems.LoadingCircle }) do
	TweenService:Create(v4, TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false), {
		Rotation = 360
	}):Play()
end

AvatarEditorService.PromptCreateOutfitCompleted:Connect(function(p, p2)
	if p == Enum.AvatarPromptResult.Success then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#00ff00\">[Outfit Saving]:</font> Success! You can now find your outfit on the Roblox Avatar Editor.",
			10
		)
	elseif p == Enum.AvatarPromptResult.PermissionDenied then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#ffaa00\">[Outfit Saving]:</font> has been cancelled.",
			5
		)
	elseif p == Enum.AvatarPromptResult.Failed then
		if p2 == Enum.CreateOutfitFailure.InvalidName then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
				"<font color=\"#ff0000\">[Error Saving]:</font> Your outfit name has been filtered. Please try saving again",
				10
			)
		elseif p2 == Enum.CreateOutfitFailure.OutfitLimitReached then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
				"<font color=\"#ff0000\">[Error Saving]:</font> You have reached the Max Outfit Limit (50). Please delete an outfit and try again.",
				10
			)
		else
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
				"<font color=\"#ff0000\">[Error Saving]:</font> There was an error saving your outfit to Roblox. (" .. p2.Name .. ")",
				10
			)
		end
	end
end)
AvatarEditorService.PromptSaveAvatarCompleted:Connect(function(p, _)
	if p == Enum.AvatarPromptResult.Success then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#00ff00\">[Outfit Saving]:</font> Your Roblox Avatar has been successfully updated!",
			10
		)
	elseif p == Enum.AvatarPromptResult.PermissionDenied then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#ffaa00\">[Outfit Saving]:</font> has been cancelled.",
			5
		)
	elseif p == Enum.AvatarPromptResult.Failed then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#ffaa00\">[Outfit Saving]:</font> There may have been an error whilst saving your outfit.",
			10
		)
	end
end)
AvatarEditorService.PromptUpdateOutfitCompleted:Connect(function(p)
	if p == Enum.AvatarPromptResult.Success then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#00ff00\">[Outfit Updating]:</font> Success! You can now find this outfit on the Roblox Avatar Editor.",
			10
		)
	elseif p == Enum.AvatarPromptResult.PermissionDenied then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#ffaa00\">[Outfit Updating]:</font> has been cancelled.",
			5
		)
	elseif p == Enum.AvatarPromptResult.Failed then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#ffaa00\">[Outfit Updating]:</font> There may have been an error whilst updating your outfit.",
			10
		)
	end
end)
AvatarEditorService.PromptRenameOutfitCompleted:Connect(function(p)
	if p == Enum.AvatarPromptResult.Success then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#00ff00\">[Outfit Renaming]:</font> Outfit has been renamed successfully!",
			2.5
		)
	elseif p == Enum.AvatarPromptResult.PermissionDenied then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#ffaa00\">[Outfit Renaming]:</font> has been cancelled.",
			2.5
		)
	elseif p == Enum.AvatarPromptResult.Failed then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#ffaa00\">[Outfit Renaming]:</font> An error occurred whilst renaming your outfit.",
			4
		)
	end
end)
AvatarEditorService.PromptDeleteOutfitCompleted:Connect(function(p)
	if p == Enum.AvatarPromptResult.Success then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#00ff00\">[Outfit Deletion]:</font> Outfit has been removed from your Roblox inventory!!",
			2.5
		)
	elseif p == Enum.AvatarPromptResult.PermissionDenied then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#ffaa00\">[Outfit Deletion]:</font> has been cancelled.",
			2.5
		)
	elseif p == Enum.AvatarPromptResult.Failed then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(
			"<font color=\"#ffaa00\">[Outfit Deletion]:</font> An error occurred whilst deleting your outfit.",
			4
		)
	end
end)

function OnPurchaseCompleted(p, p2)
	local child = list2:FindFirstChild(p2.Name .. ":" .. p)

	if child then
		child.LayoutOrder = -99
		child.Info.OwnershipStatus.Text = "Just Purchased"
		child.Info.OwnershipStatus.TextColor3 = Color3.fromRGB(0, 255, 255)
		child.Parent = list
	end

	DisplayEmptyItemsListMessages()
end

MarketplaceService.PromptPurchaseFinished:Connect(function(p, p2, p3)
	if p == LocalPlayer and p3 then
		OnPurchaseCompleted(p2, Enum.AvatarItemType.Asset)
	end
end)
MarketplaceService.PromptBundlePurchaseFinished:Connect(function(p, p2, p3)
	if p == LocalPlayer and p3 then
		OnPurchaseCompleted(p2, Enum.AvatarItemType.Bundle)
	end
end)
MarketplaceService.PromptBulkPurchaseFinished:Connect(function(p, _, p2)
	if p == LocalPlayer then
		for _, item in pairs(p2.Items) do
			item.Id = item.Id or item.id
			item.Type = item.Type or item.type
			item.Status = item.Status or item.status

			if item.Status == Enum.MarketplaceItemPurchaseStatus.Success then
				OnPurchaseCompleted(
					item.Id,
					item.Type == Enum.MarketplaceProductType.AvatarBundle and Enum.AvatarItemType.Bundle or Enum.AvatarItemType.Asset
				)
			end
		end

		UpdateQuickBuyButtonVisibility()
	end
end)
quickBuy.Activated:Connect(function()
	quickBuy.Visible = false
	local v4 = {}

	for _, button in pairs(list2:GetChildren()) do
		if not (button:IsA("GuiButton") and button ~= quickBuy) then
			continue
		end

		local v5 = string.split(button.Name, ":")[1]
		table.insert(v4, {
			Id = tostring((tonumber(string.split(button.Name, ":")[2]))),
			Type = v5 == "Bundle" and Enum.MarketplaceProductType.AvatarBundle or Enum.MarketplaceProductType.AvatarAsset
		})

		if #v4 == game.ReplicatedStorage.Configs:GetAttribute("PromptBulkPurchaseMaxItems") then
			break
		end
	end

	PurchasePrompter:PromptBulkPurchase(v4)
end)
local v4 = false

function ToggleOpen(p)
	if p == nil then
		v4 = not v4
	else
		v4 = p
	end

	if v4 then
		holder.BackgroundTransparency = active and backgroundTransparency or 1
		holder.Active = active
		topbarKeepOutPadding.PaddingTop = UDim.new(0, GuiService.TopbarInset.Max.Y)
		Transitions.Show(holder, main)
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(saveOutfitToRobloxV3)
	else
		if v then
			for _, v5 in pairs(v) do
				v5.Visible = true
			end

			v = nil
		end

		if v2 then
			game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
		end

		Transitions.Hide(holder, main)
		ClearConnections()
	end
end

main.Exit.Activated:Connect(function()
	ToggleOpen(false)
end)
pageHolder.StageTwo_OwnershipCheck.Exit.Activated:Connect(function()
	ToggleOpen(false)
end)
game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if p ~= saveOutfitToRobloxV3 and v4 then
		ToggleOpen(false)
	end
end)
LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons"):WaitForChild("BottomLeft"):WaitForChild("SaveToRoblox").Activated:Connect(function()
	clientSaveOutfitToRoblox:Fire(nil, nil, nil, true, true)
end)