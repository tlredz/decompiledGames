local createVector = vector.create
local LocalPlayer = game.Players.LocalPlayer
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local PurchasePrompter = require(game.ReplicatedStorage.CatalogModule.PurchasePrompter)
local ItemRetextures = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher.ItemRetextures)
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local AssetButtonFactory = require(game.ReplicatedStorage.CatalogModule.AssetButtonFactory)
local Configs = require(game.ReplicatedStorage.Configs)
local AvatarEditorService = game:GetService("AvatarEditorService")
game:GetService("MarketplaceService")
local GuiService = game:GetService("GuiService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local viewItemDetails = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ViewItemDetails")
local scriptTemplates = viewItemDetails:WaitForChild("ScriptTemplates")
local holder = viewItemDetails:WaitForChild("Holder")
local main = holder:WaitForChild("Main")
local topbarKeepOutPadding = holder:WaitForChild("TopbarKeepOutPadding")
local list = main:WaitForChild("List")
local itemDetails = list:WaitForChild("ItemDetails")
local linkedItems = list:WaitForChild("LinkedItems")
local similarItems = list:WaitForChild("SimilarItems")
local recommendedItems = list:WaitForChild("RecommendedItems")
local tryOn = itemDetails:WaitForChild("ItemImage"):WaitForChild("BottomRightButtons"):WaitForChild("TryOn")
local toggle3DView = itemDetails:WaitForChild("ItemImage"):WaitForChild("BottomRightButtons"):WaitForChild("Toggle3DView")
local animationPackAnimationSelector = itemDetails:WaitForChild("ItemImage"):WaitForChild("3DView"):WaitForChild("AnimationPackAnimationSelector")
local flag = false
local v = {}

function Clear()
	for _, connection in pairs(v) do
		connection:Disconnect()
	end

	v = {}

	for _, v2 in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v2:Destroy()
	end

	list.CanvasPosition = Vector2.new(0, 0)
end

function Exit()
	Transitions.Hide(holder, main)
	Clear()
end

function UpdateMenuPosition()
	local mainsByHolder = {
		[LocalPlayer.PlayerGui.CatalogGUI.Holder] = LocalPlayer.PlayerGui.CatalogGUI.Holder.Main,
		[LocalPlayer.PlayerGui.SavedOutfitsV3.Holder] = LocalPlayer.PlayerGui.SavedOutfitsV3.Holder.Main,
		[LocalPlayer.PlayerGui.CommunityOutfits.Holder] = LocalPlayer.PlayerGui.CommunityOutfits.Holder.Main,
		[LocalPlayer.PlayerGui.CommunityStores.Holder] = LocalPlayer.PlayerGui.CommunityStores.Holder.Main
	}
	local v2 = nil

	for k, v3 in pairs(mainsByHolder) do
		if not k.Visible then
			continue
		end

		v2 = v3
		break
	end

	if not script:GetAttribute("OrigMenuStyleSaved") then
		script:SetAttribute("OrigMenuStyleSaved", true)
		script:SetAttribute("OrigIgnoreGuiInset", viewItemDetails.IgnoreGuiInset)
		script:SetAttribute("OrigAspectRatio", main.UIAspectRatioConstraint.AspectRatio)
		script:SetAttribute("OrigSize", main.Size)
		script:SetAttribute("OrigPosition", main.Position)
		script:SetAttribute("OrigAnchorPoint", main.AnchorPoint)
		script:SetAttribute("OrigUIStrokeEnabled", main.UIStroke.Enabled)
		script:SetAttribute("OrigHolderBackgroundTransparency", holder.BackgroundTransparency)
		script:SetAttribute("OrigHolderSize", holder.Size)
		script:SetAttribute("OrigHolderPosition", holder.Position)
		script:SetAttribute("OrigHolderAnchorPoint", holder.AnchorPoint)
	end

	topbarKeepOutPadding.PaddingTop = UDim.new(0, v2 ~= nil and 0 or GuiService.TopbarInset.Max.Y or 0)

	if v2 then
		holder.BackgroundTransparency = 1

		local function SnapToTarget()
			viewItemDetails.IgnoreGuiInset = false
			holder.AnchorPoint = Vector2.new(0, 0)
			holder.Size = UDim2.fromOffset(v2.AbsoluteSize.X, v2.AbsoluteSize.Y)
			holder.Position = UDim2.fromOffset(v2.AbsolutePosition.X, v2.AbsolutePosition.Y)
			main.UIAspectRatioConstraint.AspectRatio = v2.AbsoluteSize.X / v2.AbsoluteSize.Y
			main.Size = UDim2.fromScale(1, 1)
			main.AnchorPoint = Vector2.new(0.5, 0.5)
			main.Position = UDim2.fromScale(0.5, 0.5)
		end

		table.insert(v, v2:GetPropertyChangedSignal("AbsolutePosition"):Connect(SnapToTarget))
		table.insert(v, v2:GetPropertyChangedSignal("AbsoluteSize"):Connect(SnapToTarget))
		SnapToTarget()
	else
		holder.BackgroundTransparency = script:GetAttribute("OrigHolderBackgroundTransparency")
		holder.Size = script:GetAttribute("OrigHolderSize")
		holder.Position = script:GetAttribute("OrigHolderPosition")
		holder.AnchorPoint = script:GetAttribute("OrigHolderAnchorPoint")
		main.UIStroke.Enabled = script:GetAttribute("OrigUIStrokeEnabled")
		viewItemDetails.IgnoreGuiInset = script:GetAttribute("OrigIgnoreGuiInset")
		main.UIAspectRatioConstraint.AspectRatio = script:GetAttribute("OrigAspectRatio")
		main.Size = script:GetAttribute("OrigSize")
		main.Position = script:GetAttribute("OrigPosition")
		main.AnchorPoint = script:GetAttribute("OrigAnchorPoint")
	end
end

game.ReplicatedStorage.Events.ClientViewItemDetails.Event:Connect(function(id2: number, itemType)
	warn("ClientViewItemDetails:", id2, itemType)

	if tonumber(id2) == nil then
		return
	end

	Clear()
	main.LoadingOverlay.Visible = true
	UpdateMenuPosition()
	Transitions.Show(holder, main)
	local itemDetails2 = ItemDetailsFetcher:GetItemDetails(id2, itemType, 3)
	game.ReplicatedStorage.Events.ClientOnItemDetailsViewed:Fire(itemDetails2, id2, itemType)
	local v2 = itemType == Enum.AvatarItemType.Bundle
	local productInfo = ItemDetailsFetcher:GetProductInfo(id2, false, 1, false, Enum.InfoType[itemType.Name])
	local v3

	if itemDetails2 == nil or itemDetails2.Name == nil then
		itemDetails2 = productInfo
		v3 = true
	else
		v3 = false
	end

	local assetType = CatalogModule:GetAssetType(itemDetails2.AssetType or itemDetails2.AssetTypeId)
	itemDetails.ItemImage.Image = "rbxthumb://type=" .. (v2 and "BundleThumbnail" or "Asset") .. "&id=" .. id2 .. "&w=420&h=420"
	itemDetails.ItemImage.Limited.Visible = itemDetails2.ItemRestrictions
		and table.find(itemDetails2.ItemRestrictions, "Limited")
	itemDetails.ItemImage.LimitedUnique.Visible = itemDetails2.ItemRestrictions
		and (table.find(itemDetails2.ItemRestrictions, "LimitedUnique") or table.find(itemDetails2.ItemRestrictions, "Collectible"))
	itemDetails.Info.ItemName.Text = itemDetails2.Name

	if v2 then
		itemDetails.Info.Type.TextLabel.Text = string.gsub(itemDetails2.BundleType .. " Bundle", "(%l)(%u)", "%1 %2")
	else
		itemDetails.Info.Type.TextLabel.Text = CatalogModule:GetAssetTypeDisplayName(assetType)
	end

	if itemDetails2.Creator then
		itemDetails.Info.Creator.CreatorNameTextBox.Text = "By " .. (itemDetails2.Creator.Name or "N/A")
		itemDetails.Info.Creator.ImageLabel.Image = "rbxthumb://type=" .. (itemDetails2.Creator.CreatorType == "Group" and "GroupIcon" or "AvatarHeadShot") .. "&id=" .. itemDetails2.Creator.Id .. "&w=150&h=150"
		itemDetails.Info.Creator.ImageLabel.BackgroundTransparency = itemDetails2.Creator.CreatorType == "Group"
			and 1
			or 0
		itemDetails.Info.Creator.ImageLabel.UICorner.CornerRadius = itemDetails2.Creator.CreatorType == "Group"
			and UDim.new(0.2, 0)
			or UDim.new(1, 0)
	else
		itemDetails.Info.Creator.CreatorNameTextBox.Text = "By " .. (itemDetails2.CreatorName or "N/A")
		itemDetails.Info.Creator.ImageLabel.Image = "rbxthumb://type=" .. (itemDetails2.CreatorType == "Group" and "GroupIcon" or "AvatarHeadShot") .. "&id=" .. (itemDetails2.CreatorTargetId or 0) .. "&w=150&h=150"
		itemDetails.Info.Creator.ImageLabel.BackgroundTransparency = itemDetails2.CreatorType == "Group" and 1 or 0
		itemDetails.Info.Creator.ImageLabel.UICorner.CornerRadius = itemDetails2.CreatorType == "Group"
			and UDim.new(0.2, 0)
			or UDim.new(1, 0)
	end

	table.insert(
		v,
		itemDetails.Info.Creator.CreatorNameTextBox:GetPropertyChangedSignal("CursorPosition"):Connect(function()
			if itemDetails.Info.Creator.CreatorNameTextBox.CursorPosition == -1 then
				return
			end

			itemDetails.Info.Creator.CreatorNameTextBox.SelectionStart = 4
			itemDetails.Info.Creator.CreatorNameTextBox.CursorPosition = #itemDetails.Info.Creator.CreatorNameTextBox.Text + 1
		end)
	)
	table.insert(
		v,
		itemDetails.Info.Creator.CreatorNameTextBox:GetPropertyChangedSignal("SelectionStart"):Connect(function()
			if itemDetails.Info.Creator.CreatorNameTextBox.SelectionStart == -1 then
				return
			end

			itemDetails.Info.Creator.CreatorNameTextBox.SelectionStart = 4
			itemDetails.Info.Creator.CreatorNameTextBox.CursorPosition = #itemDetails.Info.Creator.CreatorNameTextBox.Text + 1
		end)
	)
	local text = itemDetails.Info.Creator.CreatorNameTextBox.Text
	table.insert(v, itemDetails.Info.Creator.CreatorNameTextBox:GetPropertyChangedSignal("Text"):Connect(function()
		itemDetails.Info.Creator.CreatorNameTextBox.Text = text
	end))
	itemDetails.Info.Creator.CreatorNameTextButton.Text = itemDetails.Info.Creator.CreatorNameTextBox.Text
	table.insert(v, itemDetails.Info.Creator.CreatorNameTextButton.Activated:Connect(function()
		game.ReplicatedStorage.Events.ClientSetCustomCatalogSearchOption:Fire({
			CreatorName = itemDetails2.CreatorName or itemDetails2.Creator and itemDetails2.Creator.Name,
			CreatorType = itemDetails2.CreatorType or itemDetails2.Creator and itemDetails2.Creator.CreatorType
		})
		Exit()
	end))

	if game.ReplicatedStorage.Events.ClientIsCatalogOpen:Invoke() then
		itemDetails.Info.Creator.CreatorNameTextBox.Visible = false
		itemDetails.Info.Creator.CreatorNameTextButton.Visible = true
	else
		itemDetails.Info.Creator.CreatorNameTextBox.Visible = true
		itemDetails.Info.Creator.CreatorNameTextButton.Visible = false
	end

	itemDetails.Info.Description.TextHolder.CanvasSize = UDim2.fromScale(0, 100)
	itemDetails.Info.Description.TextHolder.DescriptionText.Text = itemDetails2.Description
		or "No description available."
	task.wait()
	itemDetails.Info.Description.TextHolder.DescriptionText.Size = UDim2.new(
		1,
		0,
		0,
		itemDetails.Info.Description.TextHolder.DescriptionText.AbsoluteSize.Y
	)
	itemDetails.Info.Description.TextHolder.CanvasSize = UDim2.fromScale(0, 0)

	if
		v3
		and (CatalogModule:GetAssetType(productInfo.AssetTypeId) == Enum.AssetType.Image or CatalogModule:GetAssetType(productInfo.AssetTypeId) == Enum.AssetType.Decal)
	then
		itemDetails.Info.TryShirtPantsTemplate.Visible = true
		itemDetails.Info.Price.Visible = false
		itemDetails.ItemImage.BottomRightButtons.Visible = false
		table.insert(v, itemDetails.Info.TryShirtPantsTemplate.TryShirtTemplate.Activated:Connect(function()
			local shirt = LocalPlayer.Character:FindFirstChildOfClass("Shirt")

			if not shirt then
				warn("Could not find Shirt to apply template onto.")
				return
			end

			local shirtTemplate = "rbxthumb://type=Asset&id=" .. id2 .. "&w=420&h=420"

			if shirt.ShirtTemplate == shirtTemplate then
				shirt.ShirtTemplate = shirt:GetAttribute("OriginalTemplate") or ""
				shirt:SetAttribute("OriginalTemplate", nil)
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Shirt template removed")
			else
				shirt:SetAttribute("OriginalTemplate", shirt:GetAttribute("OriginalTemplate") or shirt.ShirtTemplate)
				shirt.ShirtTemplate = shirtTemplate
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Shirt template added onto character")
			end
		end))
		table.insert(v, itemDetails.Info.TryShirtPantsTemplate.TryPantsTemplate.Activated:Connect(function()
			local pants = LocalPlayer.Character:FindFirstChildOfClass("Pants")

			if not pants then
				warn("Could not find Pants to apply template onto.")
				return
			end

			local pantsTemplate = "rbxthumb://type=Asset&id=" .. id2 .. "&w=420&h=420"

			if pants.PantsTemplate == pantsTemplate then
				pants.PantsTemplate = pants:GetAttribute("OriginalTemplate") or ""
				pants:SetAttribute("OriginalTemplate", nil)
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Pants template removed")
			else
				pants:SetAttribute("OriginalTemplate", pants:GetAttribute("OriginalTemplate") or pants.PantsTemplate)
				pants.PantsTemplate = pantsTemplate
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Pants template added onto character")
			end
		end))
	else
		itemDetails.Info.Price.Visible = true
		itemDetails.ItemImage.BottomRightButtons.Visible = true
		itemDetails.Info.TryShirtPantsTemplate.Visible = false
		itemDetails.Info.Price.Amount.Text = CatalogModule:GetPriceLabelTextFromItemDetails(itemDetails2, false)
	end

	itemDetails.Favorites.Amount.Text = not itemDetails2.FavoriteCount and "N/A"
		or NumbersUtil:addComas(itemDetails2.FavoriteCount)
		or "N/A"
	local sales = productInfo.Sales or itemDetails2.PurchaseCount or itemDetails2.Sales

	if sales and tonumber(sales) and sales > 0 then
		itemDetails.Favorites.Amount.Text = itemDetails.Favorites.Amount.Text .. ` | {NumbersUtil:addComas(productInfo.Sales or itemDetails2.PurchaseCount or itemDetails2.Sales)} Sales`
	end

	if
		itemDetails2.UnitsAvailableForConsumption
		and itemDetails2.TotalQuantity
		and table.find(itemDetails2.ItemRestrictions, "Collectible")
	then
		local v4 = itemDetails2.UnitsAvailableForConsumption / itemDetails2.TotalQuantity
		itemDetails.Info.Creator.LimitedQuantity.Bar.Fill.Size = UDim2.fromScale(v4, 1)
		itemDetails.Info.Creator.LimitedQuantity.Bar.TextLabel.Text = `Stock Remaining:\n{NumbersUtil:addComas(itemDetails2.UnitsAvailableForConsumption)}/{NumbersUtil:addComas(itemDetails2.TotalQuantity)}`
		itemDetails.Info.Creator.LimitedQuantity.Bar.Visible = true
	else
		itemDetails.Info.Creator.LimitedQuantity.Bar.Visible = false
	end

	local activatedConnection = itemDetails.Info.Price.BuyButton.Activated:Connect(function()
		PurchasePrompter:PromptItemPurchase(id2, itemType)
	end)
	table.insert(v, activatedConnection)

	local function UpdateTryButtonText()
		tryOn.Text = (v2 and CatalogModule:IsPlayerWearingBundle(LocalPlayer, id2) or assetType == Enum.AssetType.Gear and CatalogModule:DoesPlayerHaveGear(LocalPlayer, id2) or CatalogModule:DoesHumanDescHave(
				LocalPlayer.Character.Humanoid:GetAppliedDescription(),
				id2
			))
			and "Take Off"
			or "Try On"
	end

	local activatedConnection2 = tryOn.Activated:Connect(function()
		if tryOn.Text == "Try On" then
			CatalogModule:TryItem(
				id2,
				itemType,
				itemType == Enum.AvatarItemType.Asset and assetType or nil,
				itemDetails2
			)
		elseif tryOn.Text == "Take Off" then
			if v2 then
				CatalogModule:TakeOffItem(id2, Enum.AvatarItemType.Bundle)
			else
				CatalogModule:TakeOffItem(id2)
			end
		end
	end)
	table.insert(v, activatedConnection2)
	table.insert(v, LocalPlayer.Character.Humanoid.ApplyDescriptionFinished:Connect(UpdateTryButtonText))
	UpdateTryButtonText()
	local favoriteButton = itemDetails.Favorites.FavoriteButton

	local function UpdateFavoriteButtonImage()
		favoriteButton.Image = LocalPlayer:FindFirstChild("FavoriteItems")
			and LocalPlayer.FavoriteItems:FindFirstChild(`{itemType.Name}:{id2}`) ~= nil
			and favoriteButton:GetAttribute("FavoritedImage")
			or favoriteButton:GetAttribute("UnfavoritedImage")
	end

	UpdateFavoriteButtonImage()
	local activatedConnection3 = favoriteButton.Activated:Connect(function()
		if
			LocalPlayer:FindFirstChild("FavoriteItems")
			and LocalPlayer.FavoriteItems:FindFirstChild(`{itemType.Name}:{id2}`) ~= nil
		then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Removed from favorites.")
			game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "UnfavoriteItem",
				Id = id2,
				ItemType = itemType
			})
		else
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Added to favorites!")
			game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "FavoriteItem",
				Id = id2,
				ItemType = itemType,
				ItemInfo = itemDetails2
			})
		end

		UpdateFavoriteButtonImage()
	end)
	table.insert(v, activatedConnection3)
	pcall(function()
		if
			table.find(Configs.DevOutfitExportWhitelist, LocalPlayer.UserId)
			or LocalPlayer:GetRankInGroup(15102943) >= 200
		then
			list.ItemLink.Text = `https://www.roblox.com/{v3 and "library" or itemType == Enum.AvatarItemType.Bundle and "bundles" or "catalog"}/{id2}`
			list.ItemLink.Visible = true
		else
			list.ItemLink.Visible = false
		end
	end)
	local clone = nil
	local flag2 = false
	local flag3 = false
	local id = nil
	local v4 = itemDetails2.BundleType == "DynamicHead"
	local visible = itemDetails2.BundleType == "Animations"

	if itemDetails2.AssetType then
		local v5 = Enum.AvatarAssetType[itemDetails2.AssetType]
		local accessoryType = AvatarEditorService:GetAccessoryType(v5)

		if accessoryType and accessoryType ~= Enum.AccessoryType.Unknown then
			clone = scriptTemplates.RobloxGirlHumanoidDescription:Clone()
			clone:SetAccessories({
				{ AccessoryType = accessoryType, AssetId = itemDetails2.Id, Order = 1 }
			}, true)
			flag2 = true
			flag3 = true
		elseif v5 == Enum.AvatarAssetType.EmoteAnimation then
			clone = scriptTemplates.GreyBlockyHumanoidDescription
			id = itemDetails2.Id
		end
	elseif itemDetails2.ItemType == "Bundle" then
		for _, v5 in pairs(itemDetails2.BundledItems or {}) do
			if v5.Type ~= "UserOutfit" then
				continue
			end

			clone = game.Players:GetHumanoidDescriptionFromOutfitIdAsync(v5.Id)
			break
		end
	end

	if clone then
		toggle3DView.Visible = true
		local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(clone, Enum.HumanoidRigType.R15)
		local npc = draggableVPFNPC:WaitForChild("WorldModel"):WaitForChild("NPC")
		draggableVPFNPC:AddTag(script:GetFullName())

		if flag2 then
			draggableVPFNPC:SetAttribute("Zoom", draggableVPFNPC:GetAttribute("Zoom") * 0.65)
			draggableVPFNPC:SetAttribute("ZoomIncrement", 10)
			draggableVPFNPC:SetAttribute("ZoomMin", 10)

			for _, child in pairs(npc:GetChildren()) do
				if child:IsA("BasePart") then
					child.Transparency = 1
				elseif child:IsA("Accessory") and child:FindFirstChild("Handle") then
					draggableVPFNPC.Target.Value = child.Handle
				end
			end
		elseif v4 then
			draggableVPFNPC:SetAttribute("Zoom", 20)
			draggableVPFNPC:SetAttribute("ZoomIncrement", 5)
			draggableVPFNPC:SetAttribute("ZoomMin", 5)
			draggableVPFNPC:SetAttribute("CameraOffset", createVector(0, 0.2, 0))

			for _, part in pairs(npc:GetChildren()) do
				if not part:IsA("BasePart") then
					continue
				end

				if part.Name == "Head" then
					draggableVPFNPC.Target.Value = part
				else
					part.Transparency = 1
				end
			end
		end

		if flag3 then
			task.spawn(function()
				npc:WaitForChild("Animate"):Destroy()
				local animator = npc.Humanoid.Animator

				for _, v5 in pairs(animator:GetPlayingAnimationTracks()) do
					v5:Stop()
				end
			end)
		end

		if id then
			task.defer(function()
				local v5 = game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
					Action = "InsertEmoteAnimation",
					Id = id
				})
				local track = npc.Humanoid.Animator:LoadAnimation(v5)
				track.Name = "EmotePreview"
				track.Looped = true
				track.Priority = Enum.AnimationPriority.Action
				track:Play()
			end)
		end

		animationPackAnimationSelector.Visible = visible

		if visible then
			local v5 = {}

			local function ClearTempInstances()
				for _, v6 in pairs(v5) do
					if v6.Parent then
						v6:Destroy()
					end
				end

				table.clear(v5)
			end

			local _cframe = npc.HumanoidRootPart.CFrame

			local function SelectAnimation(name: string)
				for _, button in pairs(animationPackAnimationSelector:GetChildren()) do
					if button:IsA("GuiButton") then
						button.ImageLabel.Image = button.Name == name and button:GetAttribute("SelectedImage")
							or button:GetAttribute("UnselectedImage")
					end
				end

				local animator = npc.Humanoid.Animator

				for _, v6 in pairs(animator:GetPlayingAnimationTracks()) do
					if v6.Name == "AnimationOverride" then
						v6:Stop()
					end
				end

				local animate = npc:FindFirstChild("Animate")
				local animation = animate
					and animate:FindFirstChild(name:lower())
					and animate[name:lower()]:FindFirstChildOfClass("Animation")

				if animation and name ~= "Idle" then
					local track = animator:LoadAnimation(animation)
					track.Name = "AnimationOverride"
					track.Priority = Enum.AnimationPriority.Action
					track.Looped = true
					track:Play(0.2)
				end

				ClearTempInstances()

				if name == "Climb" then
					local trussPart = Instance.new("TrussPart")
					trussPart.Anchored = true
					trussPart.Size = createVector(2, 20, 2)
					trussPart.CFrame = npc.HumanoidRootPart.CFrame + npc.HumanoidRootPart.CFrame.LookVector * 2.25
					trussPart.BrickColor = BrickColor.new("Dark stone grey")
					trussPart.Name = "TrussPart"
					trussPart.Transparency = 0
					trussPart.Parent = npc.Parent
					table.insert(v5, trussPart)
					TweenService:Create(
						trussPart,
						TweenInfo.new(5 / 14, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false),
						{
							Position = trussPart.Position - createVector(0, 4, 0)
						}
					):Play()
					draggableVPFNPC:SetAttribute("CamAngleAdditionalOffset", createVector(0, -120, 0))
				else
					draggableVPFNPC:SetAttribute("CamAngleAdditionalOffset", createVector(0, 0, 0))
				end

				if name == "Fall" then
					for i = -1, 1 do
						local part = Instance.new("Part")
						part.Size = createVector(0.19, 2.75, 0.19)
						part.BrickColor = BrickColor.new("Institutional white")
						part.Transparency = 0.5
						part.CFrame = npc.HumanoidRootPart.CFrame + npc.HumanoidRootPart.CFrame.lookVector * -0.5 + npc.HumanoidRootPart.CFrame.rightVector * i * 2 + npc.HumanoidRootPart.CFrame.upVector * -5 * (i + 2)
						part.Parent = npc.Parent
						TweenService:Create(
							part,
							TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false),
							{
								Position = part.Position + createVector(0, 35, 0)
							}
						):Play()
						table.insert(v5, part)
					end
				elseif name == "Swim" then
					local part = Instance.new("Part")
					part.Anchored = true
					part.Transparency = 0.5
					part.BrickColor = BrickColor.new("Cyan")
					part.Material = Enum.Material.Glacier
					part.Size = createVector(512, 1, 512)
					part.CFrame = npc.HumanoidRootPart.CFrame * CFrame.new(0, -1.75, 0)
					part.TopSurface = Enum.SurfaceType.Smooth
					part.BottomSurface = Enum.SurfaceType.Smooth
					table.insert(v5, part)
				elseif name == "Walk" or name == "Run" then
					local clone2 = scriptTemplates.DefaultBaseplate:Clone()
					clone2.Anchored = true
					clone2.Size = createVector(512, 1, 512)
					clone2.CFrame = npc.HumanoidRootPart.CFrame * CFrame.new(
						0,
						-npc.HumanoidRootPart.Size.Y / 2 - npc.Humanoid.HipHeight,
						0
					) + createVector(8, 0, 8)
					TweenService:Create(
						clone2,
						TweenInfo.new(
							animation == "Walk" and 5 or 2,
							Enum.EasingStyle.Linear,
							Enum.EasingDirection.Out,
							-1
						),
						{
							Position = clone2.Position + createVector(0, 0, 32)
						}
					):Play()
					table.insert(v5, clone2)
				end
			end

			for _, button in pairs(animationPackAnimationSelector:GetChildren()) do
				if not button:IsA("GuiButton") then
					continue
				end

				local v6 = button
				table.insert(v, button.Activated:Connect(function()
					SelectAnimation(v6.Name)
				end))
			end

			task.defer(SelectAnimation, "Idle")
		end

		draggableVPFNPC.Parent = list.ItemDetails.ItemImage["3DView"]
		draggableVPFNPC.Parent.Visible = toggle3DView.Text == "2D"

		if itemDetails2.BundleType == "Animations" or itemDetails2.AssetType == "EmoteAnimation" then
			if toggle3DView.Text ~= "2D" then
				flag = true
				draggableVPFNPC.Parent.Visible = true
				toggle3DView.Text = "2D"
			end
		elseif flag then
			flag = false
			draggableVPFNPC.Parent.Visible = false
			toggle3DView.Text = "3D"
		end

		table.insert(v, toggle3DView.Activated:Connect(function()
			draggableVPFNPC.Parent.Visible = toggle3DView.Text == "3D"
			toggle3DView.Text = toggle3DView.Text == "3D" and "2D" or "3D"
			flag = false
		end))
	else
		toggle3DView.Visible = false
		list.ItemDetails.ItemImage["3DView"].Visible = false
		animationPackAnimationSelector.Visible = false
	end

	task.defer(function()
		local v5 = {}
		local v6 = {}
		local v7 = {}
		local v8 = {}

		for k in string.gmatch(itemDetails2.Description or "", "catalog/(%d+)") do
			table.insert(v5, (tonumber(k)))
		end

		for k in string.gmatch(itemDetails2.Description or "", "bundles/(%d+)") do
			table.insert(v6, (tonumber(k)))
		end

		if v2 then
			for _, v9 in pairs(itemDetails2.BundledItems or {}) do
				if v9.Type ~= "Asset" then
					continue
				end

				table.insert(v5, v9.Id)
				v7[v9.Id] = true
				v8[v9.Id] = true
			end
		else
			local bundleIdFromAssetId = ItemDetailsFetcher:GetBundleIdFromAssetId(id2)

			if bundleIdFromAssetId then
				table.insert(v6, bundleIdFromAssetId)
			end
		end

		local v9 = not (#v5 > 0) and {} or ItemDetailsFetcher:GetBatchItemDetails(v5, Enum.AvatarItemType.Asset) or {}

		if #v6 > 0 then
			for _, v10 in pairs(ItemDetailsFetcher:GetBatchItemDetails(v6, Enum.AvatarItemType.Bundle) or {}) do
				table.insert(v9, v10)
			end
		end

		if not (#v9 > 0) then
			linkedItems.Visible = false
			return
		end

		for k, v10 in pairs(v9) do
			local asset = AssetButtonFactory:CreateAsset(v10, true)
			asset.Size = UDim2.fromScale(0.75, 1)
			asset.SizeConstraint = Enum.SizeConstraint.RelativeYY
			asset.LayoutOrder = k

			if v8[v10.Id] then
				asset.LayoutOrder += 100
			end

			CollectionService:AddTag(asset, script:GetFullName())
			asset.Parent = linkedItems.List

			if v7[v10.Id] then
				AssetButtonFactory:UpdateAssetButtonPricing(asset, itemDetails2, "*")
			end
		end

		linkedItems.Visible = true
	end)
	task.defer(function()
		similarItems.Visible = false

		if v3 == false and itemType == Enum.AvatarItemType.Asset then
			task.defer(function()
				local v5 = ItemRetextures:Find(itemDetails2)

				if #v5 >= 3 then
					for _, v6 in pairs(v5) do
						local asset = AssetButtonFactory:CreateAsset(v6)
						asset.Size = UDim2.fromScale(0.75, 1)
						asset.SizeConstraint = Enum.SizeConstraint.RelativeYY
						CollectionService:AddTag(asset, script:GetFullName())
						asset.Parent = similarItems.List
					end

					similarItems.Visible = true
				end
			end)
		end
	end)
	task.defer(function()
		recommendedItems.Visible = false

		if v3 == false then
			task.defer(function()
				local success, result = pcall(function()
					return v2 and AvatarEditorService:GetRecommendedBundles(id2)
						or AvatarEditorService:GetRecommendedAssets(Enum.AvatarAssetType[assetType.Name], id2, 50, true)
						or {}
				end)

				if not success then
					return
				end

				recommendedItems.List.CanvasPosition = Vector2.new(0, 0)

				for k, v5 in pairs(result) do
					local v6 = {
						Id = v5.Id or v5.Item.AssetId,
						Name = v5.Name or v5.Item.Name,
						Price = v5.LowestPrice or v5.Price or v5.Item and v5.Item.Price or v5.Product and v5.Product.PriceInRobux,
						PriceStatus = v5.PriceStatus or v5.Product and v5.Product.NoPriceText,
						ItemType = v2 and "Bundle" or "Asset",
						AssetType = 0
					}
					local assetType2

					if not v2 then
						assetType2 = v5.AssetType or assetType or nil
					end

					v6.AssetType = assetType2
					local asset = AssetButtonFactory:CreateAsset(v6)
					asset.Size = UDim2.fromScale(0.75, 1)
					asset.SizeConstraint = Enum.SizeConstraint.RelativeYY
					asset.LayoutOrder = k
					CollectionService:AddTag(asset, script:GetFullName())
					asset.Parent = recommendedItems.List
				end

				recommendedItems.Visible = #result > 0
			end)
		end
	end)
	list.ConfettiButton.Visible = false
	list.ConfettiButtonPadding.Visible = false
	task.delay(1, function()
		if list.RecommendedItems.Visible and (list.LinkedItems.Visible or list.SimilarItems.Visible) then
			list.ConfettiButton.Visible = true
			list.ConfettiButtonPadding.Visible = true
			local v5 = true
			table.insert(v, list.ConfettiButton.Activated:Connect(function()
				if not v5 then
					return
				end

				v5 = false
				game.ReplicatedStorage.Events.ClientConfettiParticles:Fire()
				local clone2 = script["confetti Sound effect"]:Clone()
				clone2.PlayOnRemove = true
				clone2.Parent = game.ReplicatedStorage
				clone2:Destroy()
				task.wait(0.2)
				v5 = true
			end))
		end
	end)
	main.LoadingOverlay.Visible = false
end)
main.Exit.Activated:Connect(Exit)