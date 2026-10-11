local createVector = vector.create
local AssetButtonFactory = {}
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
game:GetService("HttpService")
local AvatarEditorService = game:GetService("AvatarEditorService")
local CollectionService = game:GetService("CollectionService")
local Assets = game.ReplicatedStorage:WaitForChild("Assets")
local CatalogGuiRemote = game.ReplicatedStorage.Events.CatalogGuiRemote
local CatalogGuiBindableEvent = game.ReplicatedStorage.Events.CatalogGuiBindableEvent
local Configs = require(game.ReplicatedStorage.Configs)
local parentModule = require(script.Parent)
local PurchasePrompter = require(game.ReplicatedStorage.CatalogModule.PurchasePrompter)
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local success, result = pcall(function()
	return game.ReplicatedStorage.Events.GetConfig:InvokeServer("asset_button_options_layout_v3")
end)

if success then
	print("asset_button_options_layout_v3:", result)
else
	result = false
end

game.TextChatService.ChatCommands.UseAssetButtonV3.Triggered:Connect(function()
	result = not result
	print("asset_button_options_layout_v3:", result)
end)

local function UpdateAssetButtonEquippedState(p)
	local localPlayer = game.Players.LocalPlayer

	if not (localPlayer and localPlayer.Character) then
		return
	end

	local _, v = parentModule:GetEquippedAssetIds((localPlayer.Character.Humanoid:GetAppliedDescription()))

	for _, v2 in pairs(localPlayer.Backpack:QueryDescendants("Tool")) do
		if tonumber(v2.Name) then
			v[tonumber(v2.Name)] = true
		end
	end

	for _, v2 in pairs(localPlayer.Character:QueryDescendants("Tool")) do
		if tonumber(v2.Name) then
			v[tonumber(v2.Name)] = true
		end
	end

	pcall(function()
		for _, v2 in pairs(localPlayer.Character.Humanoid.Animator:GetPlayingAnimationTracks()) do
			if tonumber(v2.Name) then
				v[tonumber(v2.Name)] = true
			end
		end
	end)
	local avatarBackground = localPlayer:GetAttribute("AvatarBackground")
		and tonumber(localPlayer:GetAttribute("AvatarBackground"))

	if avatarBackground then
		v[avatarBackground] = true
	end

	local v2 = p or CollectionService:GetTagged("CatalogItemButton")

	for _, v3 in pairs(v2) do
		local visible

		if v3:GetAttribute("ItemType") == "Bundle" then
			visible = parentModule:IsPlayerWearingBundle(localPlayer, v3:GetAttribute("Id"))
		else
			visible = v[v3:GetAttribute("Id")]
		end

		if
			visible and v3.AssetImage.EquippedCheckmark.ImageTransparency ~= 0
			or not visible and v3.AssetImage.EquippedCheckmark.ImageTransparency ~= 1
		then
			TweenService:Create(v3.AssetImage.EquippedCheckmark, TweenInfo.new(0.25, Enum.EasingStyle.Sine), {
				ImageTransparency = visible and 0 or 1
			}):Play()
		end

		if v3:GetAttribute("AssetButtonVersion") == 2 or v3:GetAttribute("AssetButtonVersion") == 3 then
			if v3:GetAttribute("AssetButtonVersion") == 2 then
				v3.AssetInfo.Buttons.Try.Visible = not visible
				v3.AssetInfo.Buttons.TakeOff.Visible = visible
			end

			v3.AssetImage.Options.Try.Visible = not visible
			v3.AssetImage.Options.TakeOff.Visible = visible
		else
			v3.AssetImage.Options.Row1.Try.Text = visible and "TAKE OFF" or "TRY"
		end
	end
end

local RunService2 = game:GetService("RunService")

if RunService2:IsClient() then
	local localPlayer = game.Players.LocalPlayer

	local function OnCharacterAdded(instance)
		local humanoid = instance:WaitForChild("Humanoid")
		humanoid.ApplyDescriptionFinished:Connect(function(_)
			UpdateAssetButtonEquippedState()
		end)

		if humanoid:WaitForChild("HumanoidDescription", 1) then
			UpdateAssetButtonEquippedState()
		end

		humanoid:WaitForChild("Animator").AnimationPlayed:Connect(function(_)
			UpdateAssetButtonEquippedState()
		end)
	end

	localPlayer.CharacterAdded:Connect(OnCharacterAdded)

	if localPlayer.Character then
		task.defer(OnCharacterAdded, localPlayer.Character)
	end

	local v = {}
	localPlayer.Backpack.ChildAdded:Connect(function(tool)
		if tool:IsA("Tool") and not v[tool] then
			v[tool] = true
			UpdateAssetButtonEquippedState()
		end
	end)
	localPlayer.Backpack.ChildRemoved:Connect(function(tool)
		if tool:IsA("Tool") and tool.Parent == nil then
			v[tool] = nil
			UpdateAssetButtonEquippedState()
		end
	end)
	game.ReplicatedStorage.Events.StopEmotesRemoteEvent.OnClientEvent:Connect(function()
		task.wait(0.2)
		UpdateAssetButtonEquippedState()
	end)
	localPlayer:GetAttributeChangedSignal("AvatarBackground"):Connect(function()
		UpdateAssetButtonEquippedState()
	end)
end

function AssetButtonFactory:UpdateAssetButtonPricing(instance, data, p: string?)
	local _localPlayer = game.Players.LocalPlayer

	if not instance:FindFirstChild("AssetInfo") then
		return
	end

	if instance:GetAttribute("AssetButtonVersion") == 2 then
		local buttons = instance.AssetInfo.Buttons

		local function ShowButton(p2)
			for _, v in pairs(buttons:QueryDescendants("TextButton")) do
				if v ~= buttons.Try and v ~= buttons.TakeOff then
					v.Visible = v == p2
				end
			end
		end

		if data.Owned then
			ShowButton(buttons.Owned)
		elseif data.IsOffSale and not (data.IsPurchasable or data.HasResellers) then
			ShowButton(buttons.OffSale)
		elseif data.PriceStatus then
			if data.PriceStatus == "Free" then
				buttons.Buy.FreeIcon.Visible = true
				buttons.Buy.RobuxIcon.Visible = false
				buttons.Buy.TextLabel.Text = "Free"
				ShowButton(buttons.Buy)
			else
				buttons.PriceStatus.TextLabel.Text = data.PriceStatus
				ShowButton(buttons.PriceStatus)
			end
		else
			local priceFromItemDetails = parentModule:GetPriceFromItemDetails(data)
			buttons.Buy.TextLabel.Text = priceFromItemDetails and NumbersUtil:addComas(priceFromItemDetails) or "-"
			ShowButton(buttons.Buy)

			if p then
				buttons.Buy.TextLabel.Text = buttons.Buy.TextLabel.Text .. p
			end
		end
	else
		instance.AssetInfo.Price.RobuxIcon.Image = data.PriceStatus == nil and "rbxassetid://6994404152"
			or data.IsOffSale and "rbxassetid://11865080162"
			or data.PriceStatus and "rbxassetid://11865080036"

		if data.PriceStatus then
			instance.AssetInfo.Price.Amount.Text = data.PriceStatus

			if data.HasObtainedTimePriceStatus then
				instance.AssetInfo.Price.Amount.Size = UDim2.fromScale(0.8, 1)
				instance.AssetInfo.Price.Amount.SizeConstraint = Enum.SizeConstraint.RelativeXY
				instance.AssetInfo.Price.RobuxIcon.Image = "rbxassetid://11894488750"
			end
		else
			local priceFromItemDetails = parentModule:GetPriceFromItemDetails(data)
			instance.AssetInfo.Price.Amount.Text = priceFromItemDetails
				and NumbersUtil:addComas(priceFromItemDetails)
				or "-"
		end

		if p then
			instance.AssetInfo.Price.Amount.Text = instance.AssetInfo.Price.Amount.Text .. p
		end
	end
end

local function UpdateOptionsFrameButtonSizing(options)
	local uiGridLayout = options.UIGridLayout
	local count = 0

	for _, guiObject in pairs(options:GetChildren()) do
		if guiObject:IsA("GuiObject") and guiObject.Visible then
			count += 1
		end
	end

	if count <= 2 then
		return
	end

	if count == 3 then
		uiGridLayout.CellPadding = UDim2.fromScale(0, 0.05)
		uiGridLayout.CellSize = UDim2.fromScale(0.9, 0.25)
	elseif count == 4 then
		uiGridLayout.CellPadding = UDim2.fromScale(0, 0.03)
		uiGridLayout.CellSize = UDim2.fromScale(0.9, 0.21)
	end
end

function AssetButtonFactory:CreateAssetV3(state, _)
	local localPlayer = game.Players.LocalPlayer
	local v = nil
	state.Id = state.Id or state.AssetId
	state.Name = state.Name or ""
	state.Price = parentModule:GetPriceFromItemDetails(state)
	state.ItemType = state.ItemType or state.BundleType == nil and "Asset" or "Bundle"
	state.AssetType = parentModule:GetAssetType(state.AssetType or state.AssetTypeId)
	state.BundleType = parentModule:GetBundleType(state.BundleType)
	local clone = Assets.UIs.AssetButtonV3:Clone()
	clone.Name = state.Name
	clone.AssetInfo.AssetName.Text = state.Name
	clone.AssetImage.Image = "rbxthumb://type=" .. (state.ItemType == "Bundle" and "BundleThumbnail" or state.ItemType) .. "&id=" .. state.Id .. "&w=150&h=150"
	CollectionService:AddTag(clone, "CatalogItemButton")
	local options = clone.AssetImage.Options
	local inspect = options.Inspect
	local toggleCart = options.ToggleCart
	options.Visible = false
	clone:SetAttribute("Id", state.Id)
	clone:SetAttribute("Name", state.Name)
	clone:SetAttribute("Price", state.Price)
	clone:SetAttribute("ItemType", state.ItemType)
	local v2

	if state.AssetType then
		v2 = state.AssetType.Name or nil
	end

	clone:SetAttribute("AssetType", v2)
	clone:SetAttribute("Owned", state.Owned)
	clone:SetAttribute("Sponsored", state.Sponsored)
	AssetButtonFactory:UpdateAssetButtonPricing(clone, state)

	if state.Sponsored then
		local clone2 = Assets.UIs.AssetButtonAddOns.SponsoredLabel:Clone()
		clone2.Parent = clone.AssetImage
		clone:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
			clone2.Visible = not clone:GetAttribute("OptionsOpen")
		end)
	end

	if state.NewLabel then
		local clone2 = Assets.UIs.AssetButtonAddOns.NewLabel:Clone()
		clone2.Parent = clone.AssetImage
		clone:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
			clone2.Visible = not clone:GetAttribute("OptionsOpen")
		end)
	end

	local flag = false

	if state.ItemRestrictions and table.find(state.ItemRestrictions, "Limited") or state.IsLimited then
		local clone_2 = Assets.UIs.AssetButtonAddOns.Limited:Clone()
		clone_2.Parent = clone.AssetImage
		flag = true
	elseif state.ItemRestrictions and table.find(state.ItemRestrictions, "LimitedUnique") or state.IsLimitedUnique then
		local clone_2 = Assets.UIs.AssetButtonAddOns.LimitedUnique:Clone()
		clone_2.Parent = clone.AssetImage
		flag = true
	elseif state.ItemRestrictions and table.find(state.ItemRestrictions, "Collectible") then
		local clone_2 = Assets.UIs.AssetButtonAddOns.LimitedUnique:Clone()
		clone_2.Parent = clone.AssetImage
	end

	if flag then
		task.defer(function()
			if game.ReplicatedStorage.Events.ClientGetSetting:Invoke("RolimonsItemValues") then
				local v3 = CatalogGuiRemote:InvokeServer({
					Action = "GetLimitedItemDetails",
					Id = state.Id
				}) or {}
				local value = v3.Value or v3.DefaultValue

				if value and clone and clone.Parent then
					local clone2 = Assets.UIs.AssetButtonAddOns.RolimonsValueLabel:Clone()
					clone2.TextLabel.Text = NumbersUtil:addComas(value)
					clone2.Parent = clone.AssetImage
					clone:GetAttributeChangedSignal("IsHovering"):Connect(function()
						if clone:GetAttribute("IsHovering") then
							TweenService:Create(clone2.TextLabel, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
								TextTransparency = 1
							}):Play()
							TweenService:Create(clone2.ImageLabel, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
								ImageTransparency = 1
							}):Play()
						else
							TweenService:Create(clone2.TextLabel, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
								TextTransparency = 0
							}):Play()
							TweenService:Create(clone2.ImageLabel, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
								ImageTransparency = 0
							}):Play()
						end
					end)
				end
			end
		end)
	end

	clone.AncestryChanged:Once(function()
		if string.match(clone:GetFullName(), "MainFrames%.MainCatalogDisplayList") then
			local catalog = clone:FindFirstAncestor("Catalog")
			local categories = catalog and catalog:FindFirstChild("Categories")
			local recent = categories and categories:FindFirstChild("Main") and categories.Main:FindFirstChild("Recent")

			if recent and recent.SelectedLine.Visible then
				local clone2 = Assets.UIs.AssetButtonAddOns.RemoveRecent:Clone()
				clone2.Parent = clone.AssetImage
				clone2.Activated:Once(function()
					clone:Destroy()
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Item removed from recents.", 1.5)
					game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
						Action = "RemoveRecentItem",
						Id = state.Id,
						ItemType = state.ItemType
					})
				end)
				local additionalInfo = clone.AssetImage:FindFirstChild("AdditionalInfo")

				if additionalInfo then
					additionalInfo.Position -= UDim2.fromScale(clone2.Size.X.Scale + 0.075)
				end
			end
		end
	end)
	clone:SetAttribute("OptionsOpen", false)
	clone:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
		if clone:GetAttribute("OptionsOpen") then
			clone:SetAttribute("IsHovering", false)

			for _, button in pairs(options:GetDescendants()) do
				if button:IsA("ImageButton") then
					button.ImageTransparency = 1
					TweenService:Create(button, TweenInfo.new(0.35, Enum.EasingStyle.Sine), {
						ImageTransparency = 0
					}):Play()
				elseif button:IsA("TextButton") then
					button:SetAttribute("OrigBGT", button:GetAttribute("OrigBGT") or button.BackgroundTransparency)
					button.TextTransparency = 1
					button.BackgroundTransparency = 1
					TweenService:Create(button, TweenInfo.new(0.35, Enum.EasingStyle.Sine), {
						BackgroundTransparency = button:GetAttribute("OrigBGT"),
						TextTransparency = 0
					}):Play()
				end
			end

			options.Position = UDim2.fromScale(0.5, 1.5)
			options:SetAttribute("OrigBGT", options:GetAttribute("OrigBGT") or options.BackgroundTransparency)
			options.BackgroundTransparency = 1
			options.Visible = true
			TweenService:Create(options, TweenInfo.new(0.35, Enum.EasingStyle.Quint), {
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = options:GetAttribute("OrigBGT")
			}):Play()
		else
			TweenService:Create(options, TweenInfo.new(0.35, Enum.EasingStyle.Cubic), {
				Position = UDim2.fromScale(0.5, 1.5),
				BackgroundTransparency = 1
			}):Play()

			for _, button in pairs(options:GetDescendants()) do
				if button:IsA("GuiButton") then
					TweenService:Create(button, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {
						BackgroundTransparency = button:IsA("TextButton") and 1 or nil,
						TextTransparency = button:IsA("TextButton") and 1 or nil,
						ImageTransparency = button:IsA("ImageButton") and 1 or nil
					}):Play()
				end
			end
		end
	end)
	clone.Activated:Connect(function()
		clone:SetAttribute("OptionsOpen", not clone:GetAttribute("OptionsOpen"))

		for _, v3 in pairs(CollectionService:GetTagged("CatalogItemButton")) do
			if v3:GetAttribute("OptionsOpen") and v3 ~= clone then
				v3:SetAttribute("OptionsOpen", false)
			end
		end
	end)

	if
		localPlayer:GetAttribute("Moderator")
		and state.ItemType == "Asset"
		and (Configs.ModsCanReportNonClassicClothingAssets or table.find(
			{ Enum.AssetType.Shirt, Enum.AssetType.TShirt, Enum.AssetType.Pants },
			state.AssetType
		) ~= nil)
	then
		local clone2 = Assets.UIs.AssetButtonAddOns.Flag:Clone()
		clone2.Parent = clone.AssetImage
		clone2.Visible = false
		clone2:AddTag("ReportAsset_FlagButton")
		clone.MouseEnter:Connect(function()
			clone2.Visible = true

			for _, v3 in pairs(CollectionService:GetTagged("ReportAsset_FlagButton")) do
				if v3 ~= clone2 then
					v3.Visible = false
				end
			end
		end)
		clone:GetAttributeChangedSignal("IsHovering"):Connect(function()
			if not clone:GetAttribute("IsHovering") then
				clone2.Visible = false
			end
		end)
		clone2.Activated:Connect(function()
			local v3 = game.ReplicatedStorage.Events.ModeratorPanelRemote:InvokeServer({
				Action = "CheckAssetHasBeenReported",
				Id = state.Id
			})
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v3.Message)

			if v3.Success and v3.HasBeenReported then
				return
			end

			local promptTextInput = ModalPrompt.PromptTextInput({
				Title = "Report asset",
				Text = "Describe why this asset should be deleted by Roblox.",
				Image = "rbxthumb://type=Asset&id=" .. state.Id .. "&w=150&h=150",
				PlaceholderText = "Enter reason...",
				MultiLine = true,
				ConfirmText = "Report"
			})

			if promptTextInput then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Reporting asset...")
				local v4 = game.ReplicatedStorage.Events.ModeratorPanelRemote:InvokeServer({
					Action = "ReportAsset",
					Id = state.Id,
					Reason = promptTextInput
				})

				if v4 and v4.Message then
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v4.Message)
				else
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> An error occurred whilst trying to report this asset. Please try again.")
				end
			end
		end)
	end

	local equippedPreview = clone.AssetImage.EquippedPreview

	local function UpdateEquippedPreviewViewportFrame(value: string, p: number?)
		local appliedDescription = localPlayer.Character.Humanoid:GetAppliedDescription()

		if not string.match(value, "Animation$") then
			if value == "LayeredClothing" then
				appliedDescription:SetAccessories({
					{
						AccessoryType = AvatarEditorService:GetAccessoryType(Enum.AvatarAssetType[typeof(state.AssetType) == "EnumItem" and state.AssetType.Name or state.AssetType]),
						AssetId = state.Id,
						Order = 10
					}
				}, false)
			elseif value == "Makeup" then
				if not parentModule:DoesHumanDescHave(appliedDescription, state.Id) then
					local makeupDescription = Instance.new("MakeupDescription")
					makeupDescription.Order = 999
					makeupDescription.AssetId = state.Id
					makeupDescription.Parent = appliedDescription
				end
			elseif not parentModule:DoesHumanDescHave(appliedDescription, state.Id) then
				if state.AssetType ~= Enum.AssetType.HairAccessory then
					if typeof(appliedDescription[value]) == "number" or appliedDescription[value] == "" then
						appliedDescription[value] = state.Id
					else
						appliedDescription[value] ..= "," .. state.Id
					end
				else
					appliedDescription[value] = state.Id
				end
			end
		end

		equippedPreview.PreviewHolder:ClearAllChildren()
		local worldModel = Instance.new("WorldModel", equippedPreview.PreviewHolder)
		local humanoidModelFromDescription = game.Players:CreateHumanoidModelFromDescription(
			appliedDescription,
			localPlayer.Character.Humanoid.RigType,
			Enum.AssetTypeVerification.Always
		)
		local humanoid = humanoidModelFromDescription:WaitForChild("Humanoid")
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

		for _, luaSourceContainer in pairs(humanoidModelFromDescription:GetChildren()) do
			if luaSourceContainer:IsA("LuaSourceContainer") then
				luaSourceContainer.Enabled = false
			end
		end

		humanoidModelFromDescription.Parent = worldModel

		if string.match(value, "Animation$") then
			local v3 = game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "InsertEmoteAnimation",
				Id = p or state.Id
			})

			if v3 then
				local track = humanoidModelFromDescription:WaitForChild("Humanoid"):WaitForChild("Animator"):LoadAnimation(v3)
				track.Looped = true
				track.Priority = Enum.AnimationPriority.Action
				track:Play()
			else
				warn("No animation inserted for AssetInfo:", state, "AssetId:", state.Id, "AssetType:", state.AssetType)
			end
		end

		local camera = equippedPreview:FindFirstChildOfClass("Camera") or Instance.new("Camera", equippedPreview)
		equippedPreview.CurrentCamera = camera
		camera.CFrame = GetCameraCFrameToLookAtAssetOnNPC(
				humanoidModelFromDescription,
				value,
				p and Enum.AssetType.IdleAnimation or state.AssetType
			)
			or GetCameraCFrameToLookAtAssetOnNPC(
				humanoidModelFromDescription,
				"FaceAccessory",
				Enum.AssetType.FaceAccessory
			)
	end

	local favorite = clone.AssetImage.Favorite
	clone:GetAttributeChangedSignal("IsHovering"):Connect(function()
		if clone:GetAttribute("IsHovering") then
			favorite.Position = UDim2.new(0.03, 0, -0.25, 0)
			favorite:TweenPosition(
				UDim2.new(0.03, 0, 0.03, 0),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Quint,
				0.35,
				true
			)

			if _G.EquippedPreviewsOnHoverEnabled then
				local propertyNameForAssetType = parentModule:GetPropertyNameForAssetType(state.AssetType)
				local id = nil

				if propertyNameForAssetType == nil then
					if parentModule:IsAssetTypeLayered(state.AssetType) then
						propertyNameForAssetType = "LayeredClothing"
					elseif parentModule:IsAssetTypeMakeup(state.AssetType) then
						propertyNameForAssetType = "Makeup"
					elseif state.AssetType == Enum.AssetType.EmoteAnimation then
						propertyNameForAssetType = "EmoteAnimation"
					else
						if
							parentModule:GetBundleType(state.BundleType) ~= Enum.BundleType.Animations
							or not state.BundledItems
						then
							return
						end

						for _, bundledItem in pairs(state.BundledItems) do
							if bundledItem.AssetType ~= "IdleAnimation" then
								continue
							end

							id = bundledItem.Id
							propertyNameForAssetType = "IdleAnimation"
						end

						if id == nil then
							return
						end
					end
				end

				task.defer(UpdateEquippedPreviewViewportFrame, propertyNameForAssetType, id)
				equippedPreview.ImageTransparency = 1
				equippedPreview.Visible = true
				TweenService:Create(equippedPreview, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
					ImageTransparency = 0
				}):Play()
				TweenService:Create(clone.AssetImage, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
					ImageTransparency = 1
				}):Play()
			end
		else
			favorite:TweenPosition(
				UDim2.new(-0.25, 0, 0.03, 0),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Quint,
				0.35,
				true
			)

			if equippedPreview.ImageTransparency ~= 1 or clone.AssetImage.ImageTransparency ~= 0 then
				TweenService:Create(clone.AssetImage, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
					ImageTransparency = 0
				}):Play()
				local tween = TweenService:Create(equippedPreview, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
					ImageTransparency = 1
				})
				tween:Play()
				tween.Completed:Once(function(p)
					if
						p == Enum.PlaybackState.Completed
						and equippedPreview
						and equippedPreview.ImageTransparency == 1
					then
						equippedPreview.Visible = false

						if equippedPreview:FindFirstChild("PreviewHolder") then
							equippedPreview.PreviewHolder:ClearAllChildren()
						end
					end
				end)
			end
		end
	end)
	UpdateAssetButtonEquippedState({ clone })
	local v3 = { clone.AssetImage.Options.Try }
	local v4 = { clone.AssetImage.Options.TakeOff }

	for _, v5 in pairs(v3) do
		v5.Activated:Connect(function()
			clone:SetAttribute("OptionsOpen", false)

			if state.ItemType == "Asset" then
				parentModule:TryItem(state.Id, Enum.AvatarItemType.Asset, state.AssetType, state)
			elseif state.ItemType == "Bundle" then
				v = v or state.BundleDetails or ItemDetailsFetcher:GetBundleDetails(state.Id)
				parentModule:TryItem(state.Id, Enum.AvatarItemType.Bundle, nil, state)
			end
		end)
	end

	for _, v5 in pairs(v4) do
		v5.Activated:Connect(function()
			clone:SetAttribute("OptionsOpen", false)

			if state.ItemType == "Asset" then
				parentModule:TakeOffItem(state.Id)
			elseif state.ItemType == "Bundle" then
				v = v or state.BundleDetails or ItemDetailsFetcher:GetBundleDetails(state.Id)
				parentModule:TakeOffItem(state.Id, Enum.AvatarItemType.Bundle, v)
			end
		end)
	end

	local v5 = { clone.AssetImage.Options.Buy }

	for _, v6 in pairs(v5) do
		v6.Activated:Connect(function()
			clone:SetAttribute("OptionsOpen", false)
			local id = state.ItemType == "Bundle" and state.Id
				or state.IsOffSale and ItemDetailsFetcher:GetBundleIdFromAssetId(state.Id)

			if id then
				PurchasePrompter:PromptItemPurchase(id, Enum.AvatarItemType.Bundle)
			else
				PurchasePrompter:PromptItemPurchase(state.Id, Enum.AvatarItemType.Asset)
			end
		end)
	end

	clone:SetAttribute("AssetButtonStyle", state.AssetButtonStyle)

	if state.AssetButtonStyle == "Halloween" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 103, 38)
	elseif state.AssetButtonStyle == "Christmas" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 60, 60)
	elseif state.AssetButtonStyle == "Valentines" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 120, 255)
	elseif state.AssetButtonStyle == "StPatricks" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(0, 170, 0)
	elseif state.AssetButtonStyle == "Easter" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 152, 254)
	elseif state.AssetButtonStyle == "Summer" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(156, 221, 249)
	elseif state.AssetButtonStyle == "NewYear" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 215, 0)
	elseif state.AssetButtonStyle == "UnicornAcademy" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(167, 116, 255)
	end

	local favorite2 = clone.AssetImage.Favorite

	local function UpdateFavoritedImage()
		favorite2.Image = localPlayer:FindFirstChild("FavoriteItems")
			and localPlayer.FavoriteItems:FindFirstChild(`{state.ItemType}:{state.Id}`) ~= nil
			and favorite2:GetAttribute("FavoritedImage")
			or favorite2:GetAttribute("UnfavoritedImage")
	end

	UpdateFavoritedImage()

	local function ToggleFavorited()
		if
			localPlayer:FindFirstChild("FavoriteItems")
			and localPlayer.FavoriteItems:FindFirstChild(`{state.ItemType}:{state.Id}`) ~= nil
		then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Removed from favorites.")
			CatalogGuiRemote:InvokeServer({
				Action = "UnfavoriteItem",
				Id = state.Id,
				ItemType = state.ItemType
			})
		else
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Added to favorites!")
			CatalogGuiRemote:InvokeServer({
				Action = "FavoriteItem",
				Id = state.Id,
				ItemType = state.ItemType,
				ItemInfo = state
			})
		end

		UpdateFavoritedImage()
	end

	favorite2.Activated:Connect(ToggleFavorited)

	local function OnHover()
		for _, v6 in pairs(CollectionService:GetTagged("CatalogItemButton")) do
			if v6 == clone then
				if not (v6:GetAttribute("OptionsOpen") or v6:GetAttribute("IsHovering")) then
					v6:SetAttribute("IsHovering", true)
				end
			else
				v6:SetAttribute("IsHovering", false)
			end
		end
	end

	clone.MouseEnter:Connect(OnHover)
	clone.SelectionGained:Connect(OnHover)

	if UserInputService.MouseEnabled or UserInputService.GamepadEnabled then
		clone.MouseLeave:Connect(function()
			clone:SetAttribute("IsHovering", false)
		end)
		clone.SelectionLost:Connect(function()
			clone:SetAttribute("IsHovering", false)
		end)
	end

	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		favorite2.Size = UDim2.fromScale(0.25, 0.25)
	end

	local function ViewItemDetails() -- 1 equivalent call inferred from this helper
		game.ReplicatedStorage.Events.ClientViewItemDetails:Fire(
			state.Id,
			Enum.AvatarItemType[state.ItemType or "Asset"]
		)
	end

	clone.MouseButton2Down:Connect(ViewItemDetails)
	clone.TouchLongPress:Connect(function(_, p)
		if p == Enum.UserInputState.Begin then
			if clone:GetAttribute("OptionsOpen") then
				clone:GetAttribute("OptionsOpen", false)
			end

			ViewItemDetails() -- inferred equivalent call
		end
	end)
	inspect.Activated:Connect(ViewItemDetails)
	local _shoppingCart = Assets.Icons.ShoppingCart

	local function UpdateCartButton(flag2: boolean) -- 2 equivalent calls inferred from this helper
		toggleCart.TextLabel.Text = flag2 and "REMOVE" or "ADD"
	end

	toggleCart.Activated:Connect(function()
		local v6 = toggleCart.TextLabel.Text == "ADD"
		local v7 = game.ReplicatedStorage.Events.ShoppingCartRemoteFunction:InvokeServer({
			Action = v6 and "AddToCart" or "RemoveFromCart",
			ItemId = state.Id,
			ItemType = state.ItemType
		})

		if v7.IsInCart ~= nil then
			UpdateCartButton(v7.IsInCart) -- inferred equivalent call

			if v7.IsInCart then
				game.ReplicatedStorage.Events.ClientOnItemAddedToShoppingCart:Fire(
					state.Id,
					state.ItemType,
					clone.AssetImage
				)
			end
		end

		if v7.Message then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v7.Message, 1)
		end
	end)
	clone:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
		if clone:GetAttribute("OptionsOpen") then
			UpdateCartButton(game.ReplicatedStorage.Events.ShoppingCartRemoteFunction:InvokeServer({ -- inferred equivalent call
				Action = "CheckIfIsInShoppingCart",
				ItemId = state.Id,
				ItemType = state.ItemType
			}))
		end
	end)
	return clone
end

function AssetButtonFactory:CreateAssetV2(state, _)
	local localPlayer = game.Players.LocalPlayer
	local v = nil
	state.Id = state.Id or state.AssetId
	state.Name = state.Name or ""
	state.Price = parentModule:GetPriceFromItemDetails(state)
	state.ItemType = state.ItemType or state.BundleType == nil and "Asset" or "Bundle"
	state.AssetType = parentModule:GetAssetType(state.AssetType or state.AssetTypeId)
	state.BundleType = parentModule:GetBundleType(state.BundleType)
	local clone = Assets.UIs.AssetButtonV2:Clone()
	clone.Name = state.Name
	clone.AssetInfo.AssetName.Text = state.Name
	clone.AssetImage.Image = "rbxthumb://type=" .. (state.ItemType == "Bundle" and "BundleThumbnail" or state.ItemType) .. "&id=" .. state.Id .. "&w=150&h=150"
	CollectionService:AddTag(clone, "CatalogItemButton")
	local options = clone.AssetImage.Options
	local inspect = options.Inspect
	local toggleCart = options.ToggleCart
	options.Visible = false
	clone:SetAttribute("Id", state.Id)
	clone:SetAttribute("Name", state.Name)
	clone:SetAttribute("Price", state.Price)
	clone:SetAttribute("ItemType", state.ItemType)
	local v2

	if state.AssetType then
		v2 = state.AssetType.Name or nil
	end

	clone:SetAttribute("AssetType", v2)
	clone:SetAttribute("Owned", state.Owned)
	clone:SetAttribute("Sponsored", state.Sponsored)
	AssetButtonFactory:UpdateAssetButtonPricing(clone, state)

	if state.Sponsored then
		local clone2 = Assets.UIs.AssetButtonAddOns.SponsoredLabel:Clone()
		clone2.Parent = clone.AssetImage
		clone:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
			clone2.Visible = not clone:GetAttribute("OptionsOpen")
		end)
	end

	if state.NewLabel then
		local clone2 = Assets.UIs.AssetButtonAddOns.NewLabel:Clone()
		clone2.Parent = clone.AssetImage
		clone:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
			clone2.Visible = not clone:GetAttribute("OptionsOpen")
		end)
	end

	local flag = false

	if state.ItemRestrictions and table.find(state.ItemRestrictions, "Limited") or state.IsLimited then
		local clone_2 = Assets.UIs.AssetButtonAddOns.Limited:Clone()
		clone_2.Parent = clone.AssetImage
		flag = true
	elseif state.ItemRestrictions and table.find(state.ItemRestrictions, "LimitedUnique") or state.IsLimitedUnique then
		local clone_2 = Assets.UIs.AssetButtonAddOns.LimitedUnique:Clone()
		clone_2.Parent = clone.AssetImage
		flag = true
	elseif state.ItemRestrictions and table.find(state.ItemRestrictions, "Collectible") then
		local clone_2 = Assets.UIs.AssetButtonAddOns.LimitedUnique:Clone()
		clone_2.Parent = clone.AssetImage
	end

	if flag then
		task.defer(function()
			if game.ReplicatedStorage.Events.ClientGetSetting:Invoke("RolimonsItemValues") then
				local v3 = CatalogGuiRemote:InvokeServer({
					Action = "GetLimitedItemDetails",
					Id = state.Id
				}) or {}
				local value = v3.Value or v3.DefaultValue

				if value and clone and clone.Parent then
					local clone2 = Assets.UIs.AssetButtonAddOns.RolimonsValueLabel:Clone()
					clone2.TextLabel.Text = NumbersUtil:addComas(value)
					clone2.Parent = clone.AssetImage
					clone:GetAttributeChangedSignal("IsHovering"):Connect(function()
						if clone:GetAttribute("IsHovering") then
							TweenService:Create(clone2.TextLabel, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
								TextTransparency = 1
							}):Play()
							TweenService:Create(clone2.ImageLabel, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
								ImageTransparency = 1
							}):Play()
						else
							TweenService:Create(clone2.TextLabel, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
								TextTransparency = 0
							}):Play()
							TweenService:Create(clone2.ImageLabel, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
								ImageTransparency = 0
							}):Play()
						end
					end)
				end
			end
		end)
	end

	clone.AncestryChanged:Once(function()
		if string.match(clone:GetFullName(), "MainFrames%.MainCatalogDisplayList") then
			local catalog = clone:FindFirstAncestor("Catalog")
			local categories = catalog and catalog:FindFirstChild("Categories")
			local recent = categories and categories:FindFirstChild("Main") and categories.Main:FindFirstChild("Recent")

			if recent and recent.SelectedLine.Visible then
				local clone2 = Assets.UIs.AssetButtonAddOns.RemoveRecent:Clone()
				clone2.Parent = clone.AssetImage
				clone2.Activated:Once(function()
					clone:Destroy()
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Item removed from recents.", 1.5)
					game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
						Action = "RemoveRecentItem",
						Id = state.Id,
						ItemType = state.ItemType
					})
				end)
				local additionalInfo = clone.AssetImage:FindFirstChild("AdditionalInfo")

				if additionalInfo then
					additionalInfo.Position -= UDim2.fromScale(clone2.Size.X.Scale + 0.075)
				end
			end
		end
	end)
	clone:SetAttribute("OptionsOpen", false)
	clone:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
		if clone:GetAttribute("OptionsOpen") then
			clone:SetAttribute("IsHovering", false)

			for _, button in pairs(options:GetDescendants()) do
				if button:IsA("ImageButton") then
					button.ImageTransparency = 1
					TweenService:Create(button, TweenInfo.new(0.35, Enum.EasingStyle.Sine), {
						ImageTransparency = 0
					}):Play()
				elseif button:IsA("TextButton") then
					button:SetAttribute("OrigBGT", button:GetAttribute("OrigBGT") or button.BackgroundTransparency)
					button.TextTransparency = 1
					button.BackgroundTransparency = 1
					TweenService:Create(button, TweenInfo.new(0.35, Enum.EasingStyle.Sine), {
						BackgroundTransparency = button:GetAttribute("OrigBGT"),
						TextTransparency = 0
					}):Play()
				end
			end

			options.Position = UDim2.fromScale(0.5, 1.5)
			options:SetAttribute("OrigBGT", options:GetAttribute("OrigBGT") or options.BackgroundTransparency)
			options.BackgroundTransparency = 1
			options.Visible = true
			TweenService:Create(options, TweenInfo.new(0.35, Enum.EasingStyle.Quint), {
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = options:GetAttribute("OrigBGT")
			}):Play()
		else
			TweenService:Create(options, TweenInfo.new(0.35, Enum.EasingStyle.Cubic), {
				Position = UDim2.fromScale(0.5, 1.5),
				BackgroundTransparency = 1
			}):Play()

			for _, button in pairs(options:GetDescendants()) do
				if button:IsA("GuiButton") then
					TweenService:Create(button, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {
						BackgroundTransparency = button:IsA("TextButton") and 1 or nil,
						TextTransparency = button:IsA("TextButton") and 1 or nil,
						ImageTransparency = button:IsA("ImageButton") and 1 or nil
					}):Play()
				end
			end
		end
	end)
	clone.Activated:Connect(function()
		clone:SetAttribute("OptionsOpen", not clone:GetAttribute("OptionsOpen"))

		for _, v3 in pairs(CollectionService:GetTagged("CatalogItemButton")) do
			if v3:GetAttribute("OptionsOpen") and v3 ~= clone then
				v3:SetAttribute("OptionsOpen", false)
			end
		end
	end)

	if
		localPlayer:GetAttribute("Moderator")
		and state.ItemType == "Asset"
		and (Configs.ModsCanReportNonClassicClothingAssets or table.find(
			{ Enum.AssetType.Shirt, Enum.AssetType.TShirt, Enum.AssetType.Pants },
			state.AssetType
		) ~= nil)
	then
		local clone2 = Assets.UIs.AssetButtonAddOns.Flag:Clone()
		clone2.Parent = clone.AssetImage
		clone2.Visible = false
		clone2:AddTag("ReportAsset_FlagButton")
		clone.MouseEnter:Connect(function()
			clone2.Visible = true

			for _, v3 in pairs(CollectionService:GetTagged("ReportAsset_FlagButton")) do
				if v3 ~= clone2 then
					v3.Visible = false
				end
			end
		end)
		clone:GetAttributeChangedSignal("IsHovering"):Connect(function()
			if not clone:GetAttribute("IsHovering") then
				clone2.Visible = false
			end
		end)
		clone2.Activated:Connect(function()
			local v3 = game.ReplicatedStorage.Events.ModeratorPanelRemote:InvokeServer({
				Action = "CheckAssetHasBeenReported",
				Id = state.Id
			})
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v3.Message)

			if v3.Success and v3.HasBeenReported then
				return
			end

			local promptTextInput = ModalPrompt.PromptTextInput({
				Title = "Report asset",
				Text = "Describe why this asset should be deleted by Roblox.",
				Image = "rbxthumb://type=Asset&id=" .. state.Id .. "&w=150&h=150",
				PlaceholderText = "Enter reason...",
				MultiLine = true,
				ConfirmText = "Report"
			})

			if promptTextInput then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Reporting asset...")
				local v4 = game.ReplicatedStorage.Events.ModeratorPanelRemote:InvokeServer({
					Action = "ReportAsset",
					Id = state.Id,
					Reason = promptTextInput
				})

				if v4 and v4.Message then
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v4.Message)
				else
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> An error occurred whilst trying to report this asset. Please try again.")
				end
			end
		end)
	end

	local equippedPreview = clone.AssetImage.EquippedPreview

	local function UpdateEquippedPreviewViewportFrame(value: string, p: number?)
		local appliedDescription = localPlayer.Character.Humanoid:GetAppliedDescription()

		if not string.match(value, "Animation$") then
			if value == "LayeredClothing" then
				appliedDescription:SetAccessories({
					{
						AccessoryType = AvatarEditorService:GetAccessoryType(Enum.AvatarAssetType[typeof(state.AssetType) == "EnumItem" and state.AssetType.Name or state.AssetType]),
						AssetId = state.Id,
						Order = 10
					}
				}, false)
			elseif value == "Makeup" then
				if not parentModule:DoesHumanDescHave(appliedDescription, state.Id) then
					local makeupDescription = Instance.new("MakeupDescription")
					makeupDescription.Order = 999
					makeupDescription.AssetId = state.Id
					makeupDescription.Parent = appliedDescription
				end
			elseif not parentModule:DoesHumanDescHave(appliedDescription, state.Id) then
				if state.AssetType ~= Enum.AssetType.HairAccessory then
					if typeof(appliedDescription[value]) == "number" or appliedDescription[value] == "" then
						appliedDescription[value] = state.Id
					else
						appliedDescription[value] ..= "," .. state.Id
					end
				else
					appliedDescription[value] = state.Id
				end
			end
		end

		equippedPreview.PreviewHolder:ClearAllChildren()
		local worldModel = Instance.new("WorldModel", equippedPreview.PreviewHolder)
		local humanoidModelFromDescription = game.Players:CreateHumanoidModelFromDescription(
			appliedDescription,
			localPlayer.Character.Humanoid.RigType,
			Enum.AssetTypeVerification.Always
		)
		local humanoid = humanoidModelFromDescription:WaitForChild("Humanoid")
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

		for _, luaSourceContainer in pairs(humanoidModelFromDescription:GetChildren()) do
			if luaSourceContainer:IsA("LuaSourceContainer") then
				luaSourceContainer.Enabled = false
			end
		end

		humanoidModelFromDescription.Parent = worldModel

		if string.match(value, "Animation$") then
			local v3 = game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "InsertEmoteAnimation",
				Id = p or state.Id
			})

			if v3 then
				local track = humanoidModelFromDescription:WaitForChild("Humanoid"):WaitForChild("Animator"):LoadAnimation(v3)
				track.Looped = true
				track.Priority = Enum.AnimationPriority.Action
				track:Play()
			else
				warn("No animation inserted for AssetInfo:", state, "AssetId:", state.Id, "AssetType:", state.AssetType)
			end
		end

		local camera = equippedPreview:FindFirstChildOfClass("Camera") or Instance.new("Camera", equippedPreview)
		equippedPreview.CurrentCamera = camera
		camera.CFrame = GetCameraCFrameToLookAtAssetOnNPC(
				humanoidModelFromDescription,
				value,
				p and Enum.AssetType.IdleAnimation or state.AssetType
			)
			or GetCameraCFrameToLookAtAssetOnNPC(
				humanoidModelFromDescription,
				"FaceAccessory",
				Enum.AssetType.FaceAccessory
			)
	end

	local favorite = clone.AssetImage.Favorite
	clone:GetAttributeChangedSignal("IsHovering"):Connect(function()
		if clone:GetAttribute("IsHovering") then
			favorite.Position = UDim2.new(0.03, 0, -0.25, 0)
			favorite:TweenPosition(
				UDim2.new(0.03, 0, 0.03, 0),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Quint,
				0.35,
				true
			)

			if _G.EquippedPreviewsOnHoverEnabled then
				local propertyNameForAssetType = parentModule:GetPropertyNameForAssetType(state.AssetType)
				local id = nil

				if propertyNameForAssetType == nil then
					if parentModule:IsAssetTypeLayered(state.AssetType) then
						propertyNameForAssetType = "LayeredClothing"
					elseif parentModule:IsAssetTypeMakeup(state.AssetType) then
						propertyNameForAssetType = "Makeup"
					elseif state.AssetType == Enum.AssetType.EmoteAnimation then
						propertyNameForAssetType = "EmoteAnimation"
					else
						if
							parentModule:GetBundleType(state.BundleType) ~= Enum.BundleType.Animations
							or not state.BundledItems
						then
							return
						end

						for _, bundledItem in pairs(state.BundledItems) do
							if bundledItem.AssetType ~= "IdleAnimation" then
								continue
							end

							id = bundledItem.Id
							propertyNameForAssetType = "IdleAnimation"
						end

						if id == nil then
							return
						end
					end
				end

				task.defer(UpdateEquippedPreviewViewportFrame, propertyNameForAssetType, id)
				equippedPreview.ImageTransparency = 1
				equippedPreview.Visible = true
				TweenService:Create(equippedPreview, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
					ImageTransparency = 0
				}):Play()
				TweenService:Create(clone.AssetImage, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
					ImageTransparency = 1
				}):Play()
			end
		else
			favorite:TweenPosition(
				UDim2.new(-0.25, 0, 0.03, 0),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Quint,
				0.35,
				true
			)

			if equippedPreview.ImageTransparency ~= 1 or clone.AssetImage.ImageTransparency ~= 0 then
				TweenService:Create(clone.AssetImage, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
					ImageTransparency = 0
				}):Play()
				local tween = TweenService:Create(equippedPreview, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
					ImageTransparency = 1
				})
				tween:Play()
				tween.Completed:Once(function(p)
					if
						p == Enum.PlaybackState.Completed
						and equippedPreview
						and equippedPreview.ImageTransparency == 1
					then
						equippedPreview.Visible = false

						if equippedPreview:FindFirstChild("PreviewHolder") then
							equippedPreview.PreviewHolder:ClearAllChildren()
						end
					end
				end)
			end
		end
	end)
	UpdateAssetButtonEquippedState({ clone })
	local v3 = { clone.AssetImage.Options.Try, clone.AssetInfo.Buttons.Try }
	local v4 = { clone.AssetImage.Options.TakeOff, clone.AssetInfo.Buttons.TakeOff }

	for _, v5 in pairs(v3) do
		v5.Activated:Connect(function()
			clone:SetAttribute("OptionsOpen", false)

			if state.ItemType == "Asset" then
				parentModule:TryItem(state.Id, Enum.AvatarItemType.Asset, state.AssetType, state)
			elseif state.ItemType == "Bundle" then
				v = v or state.BundleDetails or ItemDetailsFetcher:GetBundleDetails(state.Id)
				parentModule:TryItem(state.Id, Enum.AvatarItemType.Bundle, nil, state)
			end
		end)
	end

	for _, v5 in pairs(v4) do
		v5.Activated:Connect(function()
			clone:SetAttribute("OptionsOpen", false)

			if state.ItemType == "Asset" then
				parentModule:TakeOffItem(state.Id)
			elseif state.ItemType == "Bundle" then
				v = v or state.BundleDetails or ItemDetailsFetcher:GetBundleDetails(state.Id)
				parentModule:TakeOffItem(state.Id, Enum.AvatarItemType.Bundle, v)
			end
		end)
	end

	local v5 = { clone.AssetImage.Options.Buy, clone.AssetInfo.Buttons.Buy }

	for _, v6 in pairs(v5) do
		v6.Activated:Connect(function()
			clone:SetAttribute("OptionsOpen", false)
			local id = state.ItemType == "Bundle" and state.Id
				or state.IsOffSale and ItemDetailsFetcher:GetBundleIdFromAssetId(state.Id)

			if id then
				PurchasePrompter:PromptItemPurchase(id, Enum.AvatarItemType.Bundle)
			else
				PurchasePrompter:PromptItemPurchase(state.Id, Enum.AvatarItemType.Asset)
			end
		end)
	end

	clone:SetAttribute("AssetButtonStyle", state.AssetButtonStyle)

	if state.AssetButtonStyle == "Halloween" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 103, 38)
	elseif state.AssetButtonStyle == "Christmas" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 60, 60)
	elseif state.AssetButtonStyle == "Valentines" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 120, 255)
	elseif state.AssetButtonStyle == "StPatricks" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(0, 170, 0)
	elseif state.AssetButtonStyle == "Easter" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 152, 254)
	elseif state.AssetButtonStyle == "Summer" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(156, 221, 249)
	elseif state.AssetButtonStyle == "NewYear" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 215, 0)
	elseif state.AssetButtonStyle == "UnicornAcademy" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(167, 116, 255)
	end

	local favorite2 = clone.AssetImage.Favorite

	local function UpdateFavoritedImage()
		favorite2.Image = localPlayer:FindFirstChild("FavoriteItems")
			and localPlayer.FavoriteItems:FindFirstChild(`{state.ItemType}:{state.Id}`) ~= nil
			and favorite2:GetAttribute("FavoritedImage")
			or favorite2:GetAttribute("UnfavoritedImage")
	end

	UpdateFavoritedImage()

	local function ToggleFavorited()
		if
			localPlayer:FindFirstChild("FavoriteItems")
			and localPlayer.FavoriteItems:FindFirstChild(`{state.ItemType}:{state.Id}`) ~= nil
		then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Removed from favorites.")
			CatalogGuiRemote:InvokeServer({
				Action = "UnfavoriteItem",
				Id = state.Id,
				ItemType = state.ItemType
			})
		else
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Added to favorites!")
			CatalogGuiRemote:InvokeServer({
				Action = "FavoriteItem",
				Id = state.Id,
				ItemType = state.ItemType,
				ItemInfo = state
			})
		end

		UpdateFavoritedImage()
	end

	favorite2.Activated:Connect(ToggleFavorited)

	local function OnHover()
		for _, v6 in pairs(CollectionService:GetTagged("CatalogItemButton")) do
			if v6 == clone then
				if not (v6:GetAttribute("OptionsOpen") or v6:GetAttribute("IsHovering")) then
					v6:SetAttribute("IsHovering", true)
				end
			else
				v6:SetAttribute("IsHovering", false)
			end
		end
	end

	clone.MouseEnter:Connect(OnHover)
	clone.SelectionGained:Connect(OnHover)

	if UserInputService.MouseEnabled or UserInputService.GamepadEnabled then
		clone.MouseLeave:Connect(function()
			clone:SetAttribute("IsHovering", false)
		end)
		clone.SelectionLost:Connect(function()
			clone:SetAttribute("IsHovering", false)
		end)
	end

	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		favorite2.Size = UDim2.fromScale(0.25, 0.25)
	end

	local function ViewItemDetails() -- 1 equivalent call inferred from this helper
		game.ReplicatedStorage.Events.ClientViewItemDetails:Fire(
			state.Id,
			Enum.AvatarItemType[state.ItemType or "Asset"]
		)
	end

	clone.MouseButton2Down:Connect(ViewItemDetails)
	clone.TouchLongPress:Connect(function(_, p)
		if p == Enum.UserInputState.Begin then
			if clone:GetAttribute("OptionsOpen") then
				clone:GetAttribute("OptionsOpen", false)
			end

			ViewItemDetails() -- inferred equivalent call
		end
	end)
	inspect.Activated:Connect(ViewItemDetails)
	local _shoppingCart = Assets.Icons.ShoppingCart

	local function UpdateCartButton(flag2: boolean) -- 2 equivalent calls inferred from this helper
		toggleCart.TextLabel.Text = flag2 and "REMOVE" or "ADD"
	end

	toggleCart.Activated:Connect(function()
		local v6 = toggleCart.TextLabel.Text == "ADD"
		local v7 = game.ReplicatedStorage.Events.ShoppingCartRemoteFunction:InvokeServer({
			Action = v6 and "AddToCart" or "RemoveFromCart",
			ItemId = state.Id,
			ItemType = state.ItemType
		})

		if v7.IsInCart ~= nil then
			UpdateCartButton(v7.IsInCart) -- inferred equivalent call

			if v7.IsInCart then
				game.ReplicatedStorage.Events.ClientOnItemAddedToShoppingCart:Fire(
					state.Id,
					state.ItemType,
					clone.AssetImage
				)
			end
		end

		if v7.Message then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v7.Message, 1)
		end
	end)
	clone:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
		if clone:GetAttribute("OptionsOpen") then
			UpdateCartButton(game.ReplicatedStorage.Events.ShoppingCartRemoteFunction:InvokeServer({ -- inferred equivalent call
				Action = "CheckIfIsInShoppingCart",
				ItemId = state.Id,
				ItemType = state.ItemType
			}))
		end
	end)
	return clone
end

function AssetButtonFactory.CreateAsset(_, state, p)
	if workspace.UseAssetButtonV2.Value then
		return AssetButtonFactory:CreateAssetV2(state, p)
	end

	if result then
		return AssetButtonFactory:CreateAssetV3(state, p)
	end

	local localPlayer = game.Players.LocalPlayer
	local v = nil
	state.Id = state.Id or state.AssetId
	state.Name = state.Name or ""
	state.Price = parentModule:GetPriceFromItemDetails(state)
	state.ItemType = state.ItemType or state.BundleType == nil and "Asset" or "Bundle"
	state.AssetType = parentModule:GetAssetType(state.AssetType or state.AssetTypeId)
	state.BundleType = parentModule:GetBundleType(state.BundleType)
	local clone = Assets.UIs.Asset:Clone()
	clone.Name = state.Name
	clone.AssetInfo.AssetName.Text = state.Name
	clone.AssetImage.Image = "rbxthumb://type=" .. (state.ItemType == "Bundle" and "BundleThumbnail" or state.ItemType) .. "&id=" .. state.Id .. "&w=150&h=150"
	CollectionService:AddTag(clone, "CatalogItemButton")
	local options = clone.AssetImage.Options
	local try = options.Row1.Try
	local inspect = options.Row1.Inspect
	local buy = options.Row2.Buy
	local toggleCart = options.Row2.ToggleCart
	options.Visible = false
	clone:SetAttribute("Id", state.Id)
	clone:SetAttribute("Name", state.Name)
	clone:SetAttribute("Price", state.Price)
	clone:SetAttribute("ItemType", state.ItemType)
	local v2

	if state.AssetType then
		v2 = state.AssetType.Name or nil
	end

	clone:SetAttribute("AssetType", v2)
	clone:SetAttribute("Owned", state.Owned)
	clone:SetAttribute("Sponsored", state.Sponsored)
	AssetButtonFactory:UpdateAssetButtonPricing(clone, state)

	if state.Sponsored then
		local clone2 = Assets.UIs.AssetButtonAddOns.SponsoredLabel:Clone()
		clone2.Parent = clone.AssetImage
		clone:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
			clone2.Visible = not clone:GetAttribute("OptionsOpen")
		end)
	end

	if state.NewLabel then
		local clone2 = Assets.UIs.AssetButtonAddOns.NewLabel:Clone()
		clone2.Parent = clone.AssetImage
		clone:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
			clone2.Visible = not clone:GetAttribute("OptionsOpen")
		end)
	end

	local flag = false

	if state.ItemRestrictions and table.find(state.ItemRestrictions, "Limited") or state.IsLimited then
		local clone_2 = Assets.UIs.AssetButtonAddOns.Limited:Clone()
		clone_2.Parent = clone.AssetImage
		flag = true
	elseif state.ItemRestrictions and table.find(state.ItemRestrictions, "LimitedUnique") or state.IsLimitedUnique then
		local clone_2 = Assets.UIs.AssetButtonAddOns.LimitedUnique:Clone()
		clone_2.Parent = clone.AssetImage
		flag = true
	elseif state.ItemRestrictions and table.find(state.ItemRestrictions, "Collectible") then
		local clone_2 = Assets.UIs.AssetButtonAddOns.LimitedUnique:Clone()
		clone_2.Parent = clone.AssetImage
	end

	if flag then
		task.defer(function()
			if game.ReplicatedStorage.Events.ClientGetSetting:Invoke("RolimonsItemValues") then
				local v3 = CatalogGuiRemote:InvokeServer({
					Action = "GetLimitedItemDetails",
					Id = state.Id
				}) or {}
				local value = v3.Value or v3.DefaultValue

				if value and clone and clone.Parent then
					local clone2 = Assets.UIs.AssetButtonAddOns.RolimonsValueLabel:Clone()
					clone2.TextLabel.Text = NumbersUtil:addComas(value)
					clone2.Parent = clone.AssetImage
				end
			end
		end)
	end

	clone.AncestryChanged:Once(function()
		if string.match(clone:GetFullName(), "MainFrames%.MainCatalogDisplayList") then
			local catalog = clone:FindFirstAncestor("Catalog")
			local categories = catalog and catalog:FindFirstChild("Categories")

			if categories and categories:FindFirstChild("Main") then
				local recent = categories.Main:FindFirstChild("Recent")

				if recent and recent.SelectedLine.Visible then
					local clone2 = try:Clone()
					clone2.Text = "HIDE RECENT"
					clone2.Name = "HideRecent"
					clone2.Visible = true
					clone2.LayoutOrder = 99
					clone2.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
					clone2.Parent = options
					clone2.Activated:Once(function()
						clone:Destroy()
						game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Item removed from recents", 1.5)
						game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
							Action = "RemoveRecentItem",
							Id = state.Id,
							ItemType = state.ItemType
						})
					end)
					UpdateOptionsFrameButtonSizing(options)
				end
			end
		end
	end)
	clone:SetAttribute("OptionsOpen", false)
	clone:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
		if clone:GetAttribute("OptionsOpen") then
			clone:SetAttribute("IsHovering", false)

			for _, button in pairs(options:GetDescendants()) do
				if button:IsA("ImageButton") then
					button.ImageTransparency = 1
					TweenService:Create(button, TweenInfo.new(0.35, Enum.EasingStyle.Sine), {
						ImageTransparency = 0
					}):Play()
				elseif button:IsA("TextButton") then
					button.TextTransparency = 1
					button.BackgroundTransparency = 1
					TweenService:Create(button, TweenInfo.new(0.35, Enum.EasingStyle.Sine), {
						BackgroundTransparency = 0,
						TextTransparency = 0
					}):Play()
				end
			end

			options.Position = UDim2.fromScale(0.5, 1.5)
			options.BackgroundTransparency = 1
			options.Visible = true
			TweenService:Create(options, TweenInfo.new(0.35, Enum.EasingStyle.Quint), {
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 0.25
			}):Play()
		else
			TweenService:Create(options, TweenInfo.new(0.35, Enum.EasingStyle.Cubic), {
				Position = UDim2.fromScale(0.5, 1.5),
				BackgroundTransparency = 1
			}):Play()

			for _, button in pairs(options:GetDescendants()) do
				if button:IsA("GuiButton") then
					TweenService:Create(button, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {
						BackgroundTransparency = button:IsA("TextButton") and 1 or nil,
						TextTransparency = button:IsA("TextButton") and 1 or nil,
						ImageTransparency = button:IsA("ImageButton") and 1 or nil
					}):Play()
				end
			end
		end
	end)

	if
		localPlayer:GetAttribute("Moderator")
		and state.ItemType == "Asset"
		and (Configs.ModsCanReportNonClassicClothingAssets or table.find(
			{ Enum.AssetType.Shirt, Enum.AssetType.TShirt, Enum.AssetType.Pants },
			state.AssetType
		) ~= nil)
	then
		local clone2 = Assets.UIs.AssetButtonAddOns.Flag:Clone()
		clone2.Parent = clone.AssetImage
		clone2.Visible = false
		clone2:AddTag("ReportAsset_FlagButton")
		clone.MouseEnter:Connect(function()
			clone2.Visible = true

			for _, v3 in pairs(CollectionService:GetTagged("ReportAsset_FlagButton")) do
				if v3 ~= clone2 then
					v3.Visible = false
				end
			end
		end)
		clone:GetAttributeChangedSignal("IsHovering"):Connect(function()
			if not clone:GetAttribute("IsHovering") then
				clone2.Visible = false
			end
		end)
		clone2.Activated:Connect(function()
			local v3 = game.ReplicatedStorage.Events.ModeratorPanelRemote:InvokeServer({
				Action = "CheckAssetHasBeenReported",
				Id = state.Id
			})
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v3.Message)

			if v3.Success and v3.HasBeenReported then
				return
			end

			local promptTextInput = ModalPrompt.PromptTextInput({
				Title = "Report asset",
				Text = "Describe why this asset should be deleted by Roblox.",
				Image = "rbxthumb://type=Asset&id=" .. state.Id .. "&w=150&h=150",
				PlaceholderText = "Enter reason...",
				MultiLine = true,
				ConfirmText = "Report"
			})

			if promptTextInput then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Reporting asset...")
				local v4 = game.ReplicatedStorage.Events.ModeratorPanelRemote:InvokeServer({
					Action = "ReportAsset",
					Id = state.Id,
					Reason = promptTextInput
				})

				if v4 and v4.Message then
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v4.Message)
				else
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> An error occurred whilst trying to report this asset. Please try again.")
				end
			end
		end)
	end

	local equippedPreview = clone.AssetImage.EquippedPreview

	local function UpdateEquippedPreviewViewportFrame(value: string, p2: number?)
		local appliedDescription = localPlayer.Character.Humanoid:GetAppliedDescription()

		if not string.match(value, "Animation$") then
			if value == "LayeredClothing" then
				appliedDescription:SetAccessories({
					{
						AccessoryType = AvatarEditorService:GetAccessoryType(Enum.AvatarAssetType[typeof(state.AssetType) == "EnumItem" and state.AssetType.Name or state.AssetType]),
						AssetId = state.Id,
						Order = 10
					}
				}, false)
			elseif value == "Makeup" then
				if not parentModule:DoesHumanDescHave(appliedDescription, state.Id) then
					local makeupDescription = Instance.new("MakeupDescription")
					makeupDescription.Order = 999
					makeupDescription.AssetId = state.Id
					makeupDescription.Parent = appliedDescription
				end
			elseif not parentModule:DoesHumanDescHave(appliedDescription, state.Id) then
				if state.AssetType ~= Enum.AssetType.HairAccessory then
					if typeof(appliedDescription[value]) == "number" or appliedDescription[value] == "" then
						appliedDescription[value] = state.Id
					else
						appliedDescription[value] ..= "," .. state.Id
					end
				else
					appliedDescription[value] = state.Id
				end
			end
		end

		equippedPreview.PreviewHolder:ClearAllChildren()
		local worldModel = Instance.new("WorldModel", equippedPreview.PreviewHolder)
		local humanoidModelFromDescription = game.Players:CreateHumanoidModelFromDescription(
			appliedDescription,
			localPlayer.Character.Humanoid.RigType,
			Enum.AssetTypeVerification.Always
		)
		local humanoid = humanoidModelFromDescription:WaitForChild("Humanoid")
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

		for _, luaSourceContainer in pairs(humanoidModelFromDescription:GetChildren()) do
			if luaSourceContainer:IsA("LuaSourceContainer") then
				luaSourceContainer.Enabled = false
			end
		end

		humanoidModelFromDescription.Parent = worldModel

		if string.match(value, "Animation$") then
			local v3 = game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
				Action = "InsertEmoteAnimation",
				Id = p2 or state.Id
			})

			if v3 then
				local track = humanoidModelFromDescription:WaitForChild("Humanoid"):WaitForChild("Animator"):LoadAnimation(v3)
				track.Looped = true
				track.Priority = Enum.AnimationPriority.Action
				track:Play()
			else
				warn("No animation inserted for AssetInfo:", state, "AssetId:", state.Id, "AssetType:", state.AssetType)
			end
		end

		local camera = equippedPreview:FindFirstChildOfClass("Camera") or Instance.new("Camera", equippedPreview)
		equippedPreview.CurrentCamera = camera
		camera.CFrame = GetCameraCFrameToLookAtAssetOnNPC(
				humanoidModelFromDescription,
				value,
				p2 and Enum.AssetType.IdleAnimation or state.AssetType
			)
			or GetCameraCFrameToLookAtAssetOnNPC(
				humanoidModelFromDescription,
				"FaceAccessory",
				Enum.AssetType.FaceAccessory
			)
	end

	local favorite = clone.AssetImage.Favorite
	clone:GetAttributeChangedSignal("IsHovering"):Connect(function()
		if clone:GetAttribute("IsHovering") then
			favorite.Position = UDim2.new(0.03, 0, -0.25, 0)
			favorite:TweenPosition(
				UDim2.new(0.03, 0, 0.03, 0),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Quint,
				0.35,
				true
			)

			if _G.EquippedPreviewsOnHoverEnabled then
				local propertyNameForAssetType = parentModule:GetPropertyNameForAssetType(state.AssetType)
				local id = nil

				if propertyNameForAssetType == nil then
					if parentModule:IsAssetTypeLayered(state.AssetType) then
						propertyNameForAssetType = "LayeredClothing"
					elseif parentModule:IsAssetTypeMakeup(state.AssetType) then
						propertyNameForAssetType = "Makeup"
					elseif state.AssetType == Enum.AssetType.EmoteAnimation then
						propertyNameForAssetType = "EmoteAnimation"
					else
						if
							parentModule:GetBundleType(state.BundleType) ~= Enum.BundleType.Animations
							or not state.BundledItems
						then
							return
						end

						for _, bundledItem in pairs(state.BundledItems) do
							if bundledItem.AssetType ~= "IdleAnimation" then
								continue
							end

							id = bundledItem.Id
							propertyNameForAssetType = "IdleAnimation"
						end

						if id == nil then
							return
						end
					end
				end

				task.defer(UpdateEquippedPreviewViewportFrame, propertyNameForAssetType, id)
				equippedPreview.ImageTransparency = 1
				equippedPreview.Visible = true
				TweenService:Create(equippedPreview, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
					ImageTransparency = 0
				}):Play()
				TweenService:Create(clone.AssetImage, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
					ImageTransparency = 1
				}):Play()
			end
		else
			favorite:TweenPosition(
				UDim2.new(-0.25, 0, 0.03, 0),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Quint,
				0.35,
				true
			)

			if equippedPreview.ImageTransparency ~= 1 or clone.AssetImage.ImageTransparency ~= 0 then
				TweenService:Create(clone.AssetImage, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
					ImageTransparency = 0
				}):Play()
				local tween = TweenService:Create(equippedPreview, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
					ImageTransparency = 1
				})
				tween:Play()
				tween.Completed:Once(function(p2)
					if
						p2 == Enum.PlaybackState.Completed
						and equippedPreview
						and equippedPreview.ImageTransparency == 1
					then
						equippedPreview.Visible = false

						if equippedPreview:FindFirstChild("PreviewHolder") then
							equippedPreview.PreviewHolder:ClearAllChildren()
						end
					end
				end)
			end
		end
	end)
	UpdateAssetButtonEquippedState({ clone })
	clone.Activated:Connect(function()
		clone:SetAttribute("OptionsOpen", not clone:GetAttribute("OptionsOpen"))

		for _, v3 in pairs(CollectionService:GetTagged("CatalogItemButton")) do
			if v3 ~= clone and v3:GetAttribute("OptionsOpen") then
				v3:SetAttribute("OptionsOpen", false)
			end
		end
	end)
	try.Activated:Connect(function()
		clone:SetAttribute("OptionsOpen", false)

		if state.ItemType == "Asset" then
			if try.Text == "TRY" then
				parentModule:TryItem(state.Id, Enum.AvatarItemType.Asset, state.AssetType, state)
			else
				parentModule:TakeOffItem(state.Id)
			end
		elseif state.ItemType == "Bundle" then
			v = v or state.BundleDetails or ItemDetailsFetcher:GetBundleDetails(state.Id)

			if try.Text == "TRY" then
				parentModule:TryItem(state.Id, Enum.AvatarItemType.Bundle, nil, state)
			else
				parentModule:TakeOffItem(state.Id, Enum.AvatarItemType.Bundle, v)
			end
		end
	end)
	buy.Activated:Connect(function()
		local id = state.ItemType == "Bundle" and state.Id
			or state.IsOffSale and ItemDetailsFetcher:GetBundleIdFromAssetId(state.Id)

		if id then
			PurchasePrompter:PromptItemPurchase(id, Enum.AvatarItemType.Bundle)
		else
			PurchasePrompter:PromptItemPurchase(state.Id, Enum.AvatarItemType.Asset)
		end
	end)

	if state.ItemType == "Bundle" then
		local clone2 = try:Clone()
		clone2.Text = "SEE ITEMS"
		clone2.Name = "ViewItems"
		clone2.Visible = true
		clone2.LayoutOrder = 50
		clone2.Parent = options
		UpdateOptionsFrameButtonSizing(options)
		clone2.Activated:Connect(function()
			v = v or ItemDetailsFetcher:GetBundleDetails(state.Id)
			game.ReplicatedStorage.Events.ClientInspectHumanoidDescription:Fire({
				HumanoidDescription = parentModule:GetHumanDescFromBundleDetails(v),
				Title = state.Name,
				DisableWearButton = true,
				FramePosition = UDim2.fromScale(0.65, 0.5)
			})
		end)
	end

	clone:SetAttribute("AssetButtonStyle", state.AssetButtonStyle)

	if state.AssetButtonStyle == "Halloween" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 103, 38)
		clone.AssetInfo.Price.RobuxIcon.ImageColor3 = Color3.fromRGB(149, 95, 225)
		clone.AssetInfo.Price.Amount.TextColor3 = Color3.fromRGB(167, 108, 255)
	elseif state.AssetButtonStyle == "Christmas" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 60, 60)
		clone.AssetInfo.Price.RobuxIcon.ImageColor3 = Color3.fromRGB(0, 170, 0)
		clone.AssetInfo.Price.Amount.TextColor3 = Color3.fromRGB(0, 170, 0)
	elseif state.AssetButtonStyle == "Valentines" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 120, 255)
		clone.AssetInfo.Price.RobuxIcon.ImageColor3 = Color3.fromRGB(255, 30, 30)
		clone.AssetInfo.Price.Amount.TextColor3 = Color3.fromRGB(255, 30, 30)
	elseif state.AssetButtonStyle == "StPatricks" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(0, 170, 0)
		clone.AssetInfo.Price.RobuxIcon.ImageColor3 = Color3.fromRGB(255, 184, 3)
		clone.AssetInfo.Price.Amount.TextColor3 = Color3.fromRGB(255, 184, 3)
	elseif state.AssetButtonStyle == "Easter" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 152, 254)
		clone.AssetInfo.Price.RobuxIcon.ImageColor3 = Color3.fromRGB(255, 255, 127)
		clone.AssetInfo.Price.Amount.TextColor3 = Color3.fromRGB(255, 255, 127)
	elseif state.AssetButtonStyle == "Summer" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(156, 221, 249)
		clone.AssetInfo.Price.RobuxIcon.ImageColor3 = Color3.fromRGB(250, 222, 86)
		clone.AssetInfo.Price.Amount.TextColor3 = Color3.fromRGB(250, 222, 86)
	elseif state.AssetButtonStyle == "NewYear" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(255, 215, 0)
		clone.AssetInfo.Price.RobuxIcon.ImageColor3 = Color3.fromRGB(255, 215, 0)
		clone.AssetInfo.Price.Amount.TextColor3 = Color3.fromRGB(255, 215, 0)
	elseif state.AssetButtonStyle == "UnicornAcademy" then
		clone.AssetInfo.AssetName.TextColor3 = Color3.fromRGB(167, 116, 255)
		clone.AssetInfo.Price.RobuxIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
		clone.AssetInfo.Price.Amount.TextColor3 = Color3.fromRGB(255, 255, 255)
		local clone_2 = game.ReplicatedStorage.Assets.UIGradients.UACGoldUIGradient:Clone()
		clone_2.Parent = clone.AssetInfo.Price.RobuxIcon
		local clone_3 = game.ReplicatedStorage.Assets.UIGradients.UACGoldUIGradient:Clone()
		clone_3.Parent = clone.AssetInfo.Price.Amount
	end

	local favorite2 = clone.AssetImage.Favorite

	local function UpdateFavoritedImage()
		favorite2.Image = localPlayer:FindFirstChild("FavoriteItems")
			and localPlayer.FavoriteItems:FindFirstChild(`{state.ItemType}:{state.Id}`) ~= nil
			and favorite2:GetAttribute("FavoritedImage")
			or favorite2:GetAttribute("UnfavoritedImage")
	end

	UpdateFavoritedImage()

	local function ToggleFavorited()
		if
			localPlayer:FindFirstChild("FavoriteItems")
			and localPlayer.FavoriteItems:FindFirstChild(`{state.ItemType}:{state.Id}`) ~= nil
		then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Removed from favorites.")
			CatalogGuiRemote:InvokeServer({
				Action = "UnfavoriteItem",
				Id = state.Id,
				ItemType = state.ItemType
			})
		else
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Added to favorites!")
			CatalogGuiRemote:InvokeServer({
				Action = "FavoriteItem",
				Id = state.Id,
				ItemType = state.ItemType,
				ItemInfo = state
			})
		end

		UpdateFavoritedImage()
	end

	favorite2.Activated:Connect(ToggleFavorited)

	local function OnHover()
		for _, v3 in pairs(CollectionService:GetTagged("CatalogItemButton")) do
			if v3 == clone then
				if not (v3:GetAttribute("OptionsOpen") or v3:GetAttribute("IsHovering")) then
					v3:SetAttribute("IsHovering", true)
				end
			else
				v3:SetAttribute("IsHovering", false)
			end
		end
	end

	clone.MouseEnter:Connect(OnHover)
	clone.SelectionGained:Connect(OnHover)

	if UserInputService.MouseEnabled or UserInputService.GamepadEnabled then
		clone.MouseLeave:Connect(function()
			clone:SetAttribute("IsHovering", false)
		end)
		clone.SelectionLost:Connect(function()
			clone:SetAttribute("IsHovering", false)
		end)
	end

	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		favorite2.Size = UDim2.fromScale(0.25, 0.25)
	end

	local function ViewItemDetails() -- 1 equivalent call inferred from this helper
		game.ReplicatedStorage.Events.ClientViewItemDetails:Fire(
			state.Id,
			Enum.AvatarItemType[state.ItemType or "Asset"]
		)
	end

	clone.MouseButton2Down:Connect(ViewItemDetails)
	clone.TouchLongPress:Connect(function(_, p2)
		if p2 == Enum.UserInputState.Begin then
			if clone:GetAttribute("OptionsOpen") then
				clone:GetAttribute("OptionsOpen", false)
			end

			ViewItemDetails() -- inferred equivalent call
		end
	end)
	inspect.Activated:Connect(ViewItemDetails)
	local shoppingCart = Assets.Icons.ShoppingCart

	local function UpdateCartImage(flag2: boolean) -- 2 equivalent calls inferred from this helper
		toggleCart.Image = flag2 and shoppingCart.RemoveFromCart.Image or shoppingCart.AddToCart.Image
	end

	toggleCart.Activated:Connect(function()
		local v3 = toggleCart.Image == shoppingCart.AddToCart.Image
		local v4 = game.ReplicatedStorage.Events.ShoppingCartRemoteFunction:InvokeServer({
			Action = v3 and "AddToCart" or "RemoveFromCart",
			ItemId = state.Id,
			ItemType = state.ItemType
		})

		if v4.IsInCart ~= nil then
			UpdateCartImage(v4.IsInCart) -- inferred equivalent call

			if v4.IsInCart then
				game.ReplicatedStorage.Events.ClientOnItemAddedToShoppingCart:Fire(
					state.Id,
					state.ItemType,
					clone.AssetImage
				)
			end
		end

		if v4.Message then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v4.Message, 1)
		end
	end)
	clone:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
		if clone:GetAttribute("OptionsOpen") then
			UpdateCartImage(game.ReplicatedStorage.Events.ShoppingCartRemoteFunction:InvokeServer({ -- inferred equivalent call
				Action = "CheckIfIsInShoppingCart",
				ItemId = state.Id,
				ItemType = state.ItemType
			}))
		end
	end)
	return clone
end

function GetCameraCFrameToLookAtAssetOnNPC(p, p2, p3)
	local assetType = parentModule:GetAssetType(p3)
	local position, position2

	if
		p2 == "MoodAnimation"
		or p2 == "Face"
		or p2 == "Head"
		or p2 == "HatAccessory"
		or p2 == "HairAccessory"
		or p2 == "FaceAccessory"
		or assetType == Enum.AssetType.EyebrowAccessory
		or assetType == Enum.AssetType.EyelashAccessory
		or assetType == Enum.AssetType.EyeMakeup
		or assetType == Enum.AssetType.FaceMakeup
		or assetType == Enum.AssetType.LipMakeup
	then
		position = (p.Head.CFrame + p.Head.CFrame.lookVector * 2.5).Position
		position2 = p.Head.Position
	elseif
		p2 == "Torso"
		or p2 == "GraphicTShirt"
		or p2 == "Shirt"
		or p2 == "FrontAccessory"
		or assetType == Enum.AssetType.TShirtAccessory
		or assetType == Enum.AssetType.ShirtAccessory
		or assetType == Enum.AssetType.JacketAccessory
		or assetType == Enum.AssetType.SweaterAccessory
	then
		position = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.lookVector * 3.25).Position + createVector(0, 0.5, 0)
		position2 = p.HumanoidRootPart.Position
	elseif p2 == "NeckAccessory" or p2 == "ShouldersAccessory" then
		position = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.upVector * p.HumanoidRootPart.Size.Y * 0.5 + p.HumanoidRootPart.CFrame.lookVector * 2.25).Position
		position2 = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.upVector * p.HumanoidRootPart.Size.Y * 0.5).Position
	elseif p2 == "WaistAccessory" then
		position = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.upVector * -p.HumanoidRootPart.Size.Y * 0.4 + p.HumanoidRootPart.CFrame.lookVector * 2.25).Position
		position2 = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.upVector * -p.HumanoidRootPart.Size.Y * 0.4).Position
	elseif p2 == "BackAccessory" then
		position = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.lookVector * -3).Position
		position2 = p.HumanoidRootPart.Position
	elseif p2 == "LeftArm" then
		position = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.rightVector * -1.5 + p.HumanoidRootPart.CFrame.lookVector * 2.5).Position
		position2 = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.rightVector * -1).Position
	elseif p2 == "RightArm" then
		position = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.rightVector * 1.5 + p.HumanoidRootPart.CFrame.lookVector * 2.5).Position
		position2 = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.rightVector * 1).Position
	elseif p2 == "LeftLeg" or assetType == Enum.AssetType.LeftShoeAccessory then
		position = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.rightVector * -1.5 + p.HumanoidRootPart.CFrame.upVector * -2 + p.HumanoidRootPart.CFrame.lookVector * 2.5).Position
		position2 = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.rightVector * -1 + p.HumanoidRootPart.CFrame.upVector * -2).Position
	elseif p2 == "RightLeg" or assetType == Enum.AssetType.RightShoeAccessory then
		position = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.rightVector * 1.5 + p.HumanoidRootPart.CFrame.upVector * -2 + p.HumanoidRootPart.CFrame.lookVector * 2.5).Position
		position2 = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.rightVector * 1 + p.HumanoidRootPart.CFrame.upVector * -2).Position
	elseif
		p2 == "Pants"
		or assetType == Enum.AssetType.ShortsAccessory
		or assetType == Enum.AssetType.DressSkirtAccessory
		or assetType == Enum.AssetType.PantsAccessory
	then
		position = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.upVector * 0.25 + p.HumanoidRootPart.CFrame.lookVector * 3.75).Position
		position2 = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.upVector * -p.HumanoidRootPart.Size.Y * 0.5).Position
	elseif assetType == Enum.AssetType.EmoteAnimation or string.match(assetType.Name, "Animation$") then
		position = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.upVector * 0.25 + p.HumanoidRootPart.CFrame.lookVector * 5).Position
		position2 = p.HumanoidRootPart.CFrame.Position
	else
		warn("UNKNOWN PROPERTY NAME TO GET CAMERA CFRAME FOR! PROPERTYNAME:", p2)
		position = (p.HumanoidRootPart.CFrame + p.HumanoidRootPart.CFrame.upVector * 5).Position
		position2 = p.HumanoidRootPart.Position
	end

	return CFrame.lookAt(position, position2)
end

function AssetButtonFactory.CreateEquippedAsset(_, p)
	local clone = Assets.UIs.EquippedAsset:Clone()
	clone.Name = p.Id
	clone.AssetImage.Image = "rbxthumb://type=Asset&id=" .. p.Id .. "&w=150&h=150"
	CollectionService:AddTag(clone, "CatalogItemEquippedAssetButton")
	clone.Options:WaitForChild("Remove").Activated:Connect(function()
		clone:Destroy()
		parentModule:TakeOffItem(p.Id)
	end)
	clone.Options.Buy.Activated:Connect(function()
		local bundleIdFromAssetId = ItemDetailsFetcher:GetItemDetails(p.Id, Enum.AvatarItemType.Asset).IsOffSale
			and ItemDetailsFetcher:GetBundleIdFromAssetId(p.Id)
			or nil

		if bundleIdFromAssetId then
			PurchasePrompter:PromptItemPurchase(
				bundleIdFromAssetId,
				Enum.AvatarItemType.Bundle,
				"DontAttributeToStoreSale"
			)
		else
			PurchasePrompter:PromptItemPurchase(p.Id, Enum.AvatarItemType.Asset, "DontAttributeToStoreSale")
		end
	end)
	clone:SetAttribute("OptionsOpen", false)
	clone:GetAttributeChangedSignal("OptionsOpen"):Connect(function()
		if not clone:GetAttribute("OptionsOpen") then
			clone.Options:TweenPosition(
				UDim2.new(0.5, 0, 1.5, 0),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Quint,
				0.35,
				true
			)
			return
		end

		clone.Options.Position = UDim2.new(1.5, 0, 0.5, 0)
		clone.Options:TweenPosition(
			UDim2.new(0.5, 0, 0.5, 0),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Back,
			0.35,
			true
		)
	end)
	clone.Activated:Connect(function()
		local x = clone.AbsolutePosition.X
		local v = clone.AbsolutePosition.X + clone.AbsoluteSize.X
		local x2 = clone.Parent.Parent.AbsolutePosition.X
		local v2 = clone.Parent.Parent.AbsolutePosition.X + clone.Parent.Parent.AbsoluteSize.X

		for _, v3 in pairs(CollectionService:GetTagged("CatalogItemEquippedAssetButton")) do
			if v3 ~= clone and v3:GetAttribute("OptionsOpen") then
				v3:SetAttribute("OptionsOpen", false)
			end
		end

		if x < x2 or v2 < v then
			clone:SetAttribute("OptionsOpen", false)
		else
			clone:SetAttribute("OptionsOpen", not clone:GetAttribute("OptionsOpen"))
		end
	end)

	local function ViewItemDetails()
		local bundleIdFromAssetId = p.IsOffSale and ItemDetailsFetcher:GetBundleIdFromAssetId(p.Id) or nil

		if bundleIdFromAssetId then
			game.ReplicatedStorage.Events.ClientViewItemDetails:Fire(bundleIdFromAssetId, Enum.AvatarItemType.Bundle)
		else
			game.ReplicatedStorage.Events.ClientViewItemDetails:Fire(p.Id, Enum.AvatarItemType.Asset)
		end
	end

	clone.MouseButton2Down:Connect(ViewItemDetails)
	clone.TouchLongPress:Connect(function(_, p2)
		if p2 == Enum.UserInputState.Begin then
			if clone:GetAttribute("OptionsOpen") then
				clone:GetAttribute("OptionsOpen", false)
			end

			ViewItemDetails()
		end
	end)
	return clone
end

if RunService:IsClient() then
	task.defer(function()
		require(script.EquippedItemsLists)
	end)
end

return AssetButtonFactory