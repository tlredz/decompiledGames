local LocalPlayer = game.Players.LocalPlayer
require(game.ReplicatedStorage.Configs)
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local PurchasePrompter = require(game.ReplicatedStorage.CatalogModule.PurchasePrompter)
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local shoppingCartRemoteFunction = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("ShoppingCartRemoteFunction")
local shoppingCartRemoteEvent = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("ShoppingCartRemoteEvent")
local clientCheckoutShoppingCart = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("ClientCheckoutShoppingCart")
local shoppingCart = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons"):WaitForChild("TopBarAlignedRight"):WaitForChild("ShoppingCart")
game:GetService("AvatarEditorService")
game:GetService("MarketplaceService")
local GuiService = game:GetService("GuiService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local shoppingCartCheckout = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ShoppingCartCheckout")
local scriptTemplates = shoppingCartCheckout:WaitForChild("ScriptTemplates")
local holder = shoppingCartCheckout:WaitForChild("Holder")
local main = holder:WaitForChild("Main")
local shoppingCartList = main:WaitForChild("ShoppingCartList")
local details = main:WaitForChild("Details")
local promptBulkPurchaseMaxItems = game.ReplicatedStorage.Configs:GetAttribute("PromptBulkPurchaseMaxItems")
local connections = {}
holder.Visible = false
local topbarKeepOutPadding = holder:WaitForChild("TopbarKeepOutPadding")

function Clear()
	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	table.clear(connections)

	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v:Destroy()
	end
end

function DockMenu()
	local mainsByHolder = {
		[LocalPlayer.PlayerGui.CatalogGUI.Holder] = LocalPlayer.PlayerGui.CatalogGUI.Holder.Main,
		[LocalPlayer.PlayerGui.SavedOutfitsV3.Holder] = LocalPlayer.PlayerGui.SavedOutfitsV3.Holder.Main,
		[LocalPlayer.PlayerGui.CommunityOutfits.Holder] = LocalPlayer.PlayerGui.CommunityOutfits.Holder.Main,
		[LocalPlayer.PlayerGui.CommunityStores.Holder] = LocalPlayer.PlayerGui.CommunityStores.Holder.Main
	}
	local v = nil

	for k, v2 in pairs(mainsByHolder) do
		if not k.Visible then
			continue
		end

		v = v2
		break
	end

	if not script:GetAttribute("OrigMenuStyleSaved") then
		script:SetAttribute("OrigMenuStyleSaved", true)
		script:SetAttribute("OrigIgnoreGuiInset", shoppingCartCheckout.IgnoreGuiInset)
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

	if v then
		holder.BackgroundTransparency = 1
		topbarKeepOutPadding.PaddingTop = UDim.new(0, 0)

		local function SnapToTarget()
			shoppingCartCheckout.IgnoreGuiInset = false
			holder.AnchorPoint = Vector2.new(0, 0)
			holder.Size = UDim2.fromOffset(v.AbsoluteSize.X, v.AbsoluteSize.Y)
			holder.Position = UDim2.fromOffset(v.AbsolutePosition.X, v.AbsolutePosition.Y)
			main.UIAspectRatioConstraint.AspectRatio = v.AbsoluteSize.X / v.AbsoluteSize.Y
			main.Size = UDim2.fromScale(1, 1)
			main.AnchorPoint = Vector2.new(0.5, 0.5)
			main.Position = UDim2.fromScale(0.5, 0.5)
		end

		table.insert(connections, v:GetPropertyChangedSignal("AbsolutePosition"):Connect(SnapToTarget))
		table.insert(connections, v:GetPropertyChangedSignal("AbsoluteSize"):Connect(SnapToTarget))
		SnapToTarget()
	else
		holder.BackgroundTransparency = script:GetAttribute("OrigHolderBackgroundTransparency")
		holder.Size = script:GetAttribute("OrigHolderSize")
		holder.Position = script:GetAttribute("OrigHolderPosition")
		holder.AnchorPoint = script:GetAttribute("OrigHolderAnchorPoint")
		main.UIStroke.Enabled = script:GetAttribute("OrigUIStrokeEnabled")
		topbarKeepOutPadding.PaddingTop = UDim.new(0, GuiService.TopbarInset.Max.Y)
		shoppingCartCheckout.IgnoreGuiInset = script:GetAttribute("OrigIgnoreGuiInset")
		main.UIAspectRatioConstraint.AspectRatio = script:GetAttribute("OrigAspectRatio")
		main.Size = script:GetAttribute("OrigSize")
		main.Position = script:GetAttribute("OrigPosition")
		main.AnchorPoint = script:GetAttribute("OrigAnchorPoint")
	end
end

local function GetSelectedItems()
	local children = {}

	for _, child in pairs(shoppingCartList:GetChildren()) do
		if child:GetAttribute("Selected") then
			table.insert(children, child)
		end
	end

	return children
end

function UpdateSelectedItemsDetails()
	local selectedItems = GetSelectedItems()
	local total = 0

	for _, v in pairs(selectedItems) do
		total += v:GetAttribute("Price") or 0
	end

	details.SelectedItems.Text = `{#selectedItems}/{promptBulkPurchaseMaxItems} items selected`
	details.TotalPrice.Text = `{NumbersUtil:addComas(total)}`
end

clientCheckoutShoppingCart.Event:Connect(function()
	Clear()
	DockMenu()
	task.defer(function()
		local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC()
		draggableVPFNPC:SetAttribute("ZoomingEnabled", false)
		draggableVPFNPC:AddTag(script:GetFullName())
		draggableVPFNPC.Parent = details.AvatarPreview
	end)
	Transitions.Show(holder, main)
	local v = shoppingCartRemoteFunction:InvokeServer({ Action = "GetShoppingCart" })
	local v2 = {}
	local v3 = {}
	local v4 = {}
	local v5 = {}

	for _, v6 in pairs(v) do
		local v7 = string.split(v6, ":")

		if v7[1] == "Asset" then
			table.insert(v4, (tonumber(v7[2])))
			v5[tonumber(v7[2])] = false
		elseif v7[1] == "Bundle" then
			table.insert(v2, (tonumber(v7[2])))
			v3[tonumber(v7[2])] = false
		end
	end

	local v6 = {}

	for _, v7 in pairs(ItemDetailsFetcher:GetBatchItemDetails(v4, Enum.AvatarItemType.Asset, 1) or {}) do
		table.insert(v6, v7)
		v5[v7.Id] = true
	end

	for _, v7 in pairs(ItemDetailsFetcher:GetBatchItemDetails(v2, Enum.AvatarItemType.Bundle, 1) or {}) do
		table.insert(v6, v7)
		v3[v7.Id] = true
	end

	for k, v7 in pairs(v5) do
		if v7 then
			continue
		end

		warn("Removing Asset:", k, "from shopping cart as it was moderated.")
		shoppingCartRemoteFunction:InvokeServer({
			Action = "RemoveFromCart",
			ItemId = k,
			ItemType = "Asset"
		})
	end

	for k, v7 in pairs(v3) do
		if v7 then
			continue
		end

		warn("Removing Bundle:", k, "from shopping cart as it was moderated.")
		shoppingCartRemoteFunction:InvokeServer({
			Action = "RemoveFromCart",
			ItemId = k,
			ItemType = "Bundle"
		})
	end

	main.EmptyShoppingCartNotice.Visible = #v6 == 0

	for k, v7 in pairs(v6) do
		local clone = scriptTemplates.ShoppingCartListItem:Clone()
		clone.ItemImage.Image = `rbxthumb://type={v7.ItemType == "Bundle" and "BundleThumbnail" or "Asset"}&id={v7.Id}&w=150&h=150`
		clone.ItemName.Text = v7.Name
		clone.ItemPrice.Text = CatalogModule:GetPriceLabelTextFromItemDetails(v7, true)
		clone:SetAttribute("Price", CatalogModule:GetPriceFromItemDetails(v7))
		clone:SetAttribute("Id", v7.Id)
		clone:SetAttribute("ItemType", v7.ItemType)
		clone:AddTag(script:GetFullName())
		clone.LayoutOrder = k
		clone.Parent = shoppingCartList
		local v8 = v7
		clone.RemoveFromCart.Activated:Connect(function()
			clone:Destroy()
			UpdateSelectedItemsDetails()
			local v9 = shoppingCartRemoteFunction:InvokeServer({
				Action = "RemoveFromCart",
				ItemId = v8.Id,
				ItemType = v8.ItemType
			})
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v9.Message, 1)
		end)

		local function ToggleSelected()
			if clone:GetAttribute("Selected") then
				clone:SetAttribute("Selected", false)
			elseif #GetSelectedItems() < promptBulkPurchaseMaxItems then
				clone:SetAttribute("Selected", true)
			else
				return game.ReplicatedStorage.Events.ClientPopupMessage:Fire(`You can only purchase a maximum of {promptBulkPurchaseMaxItems} items at a time`)
			end

			UpdateSelectedItemsDetails()
		end

		clone.Activated:Connect(ToggleSelected)
		clone.ItemImage.Checkbox.Activated:Connect(ToggleSelected)
		clone:GetAttributeChangedSignal("Selected"):Connect(function()
			clone.ItemImage.Checkbox.Image = clone:GetAttribute("Selected")
				and clone.ItemImage.Checkbox:GetAttribute("SelectedImage")
				or clone.ItemImage.Checkbox:GetAttribute("DeselectedImage")
		end)
		clone:SetAttribute("Selected", k <= promptBulkPurchaseMaxItems)
	end

	UpdateSelectedItemsDetails()
end)
details.Checkout.Activated:Connect(function()
	local selectedItems = GetSelectedItems()
	local v = {}

	for _, v2 in pairs(selectedItems) do
		table.insert(v, {
			Id = tostring(v2:GetAttribute("Id")),
			Type = Enum.MarketplaceProductType["Avatar" .. v2:GetAttribute("ItemType")]
		})
	end

	if #v > 0 then
		PurchasePrompter:PromptBulkPurchase(v)
		return
	end

	Transitions.Hide(holder, main)
	Clear()
end)
main.Exit.Activated:Connect(function()
	Transitions.Hide(holder, main)
	Clear()
end)
shoppingCartRemoteEvent.OnClientEvent:Connect(function(p)
	if
		(p.Action == "ShoppingCartUpdatedAfterPromptBulkPurchaseFinished" or p.Action == "ShoppingCartUpdatedAfterPurchase")
		and holder.Visible
	then
		clientCheckoutShoppingCart:Fire()
	end
end)
game.ReplicatedStorage.Events.ClientOnItemAddedToShoppingCart.Event:Connect(function(_: number, _: string, data)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = data.Image
	imageLabel.Size = UDim2.fromOffset(data.AbsoluteSize.X, data.AbsoluteSize.Y)
	imageLabel.Position = UDim2.fromOffset(data.AbsolutePosition.X, data.AbsolutePosition.Y) + UDim2.fromOffset(
		0,
		shoppingCartCheckout.IgnoreGuiInset and GuiService.TopbarInset.Height or 0
	)
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.Parent = shoppingCartCheckout
	local shoppingCart2 = shoppingCart
	local UIAbsolutelyVisible = require(game.ReplicatedFirst.UIAbsolutelyVisible)

	if not UIAbsolutelyVisible:IsAbsolutelyVisible(shoppingCart2) then
		shoppingCart2 = LocalPlayer.PlayerGui.CatalogGUI.Holder.ShortcutMenu.Buttons.ShoppingCart
	end

	local udim = UDim2.fromOffset(shoppingCart2.AbsoluteSize.X, shoppingCart2.AbsoluteSize.Y)
	local udim2 = UDim2.fromOffset(shoppingCart2.AbsolutePosition.X, shoppingCart2.AbsolutePosition.Y)

	if shoppingCartCheckout.IgnoreGuiInset then
		udim2 += UDim2.fromOffset(0, GuiService.TopbarInset.Height)
	end

	imageLabel:TweenSizeAndPosition(udim, udim2, Enum.EasingDirection.Out, Enum.EasingStyle.Sine, 0.6, true, function()
		imageLabel:Destroy()
	end)
	TweenService:Create(
		imageLabel,
		TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0.3),
		{ ImageTransparency = 1 }
	):Play()
end)
shoppingCart.Activated:Connect(function()
	clientCheckoutShoppingCart:Fire()

	if game.ReplicatedStorage.Events.ClientGetUIVisibility:Invoke() == true then
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(false, nil, true)
		local visibleChangedConnection = nil
		visibleChangedConnection = holder:GetPropertyChangedSignal("Visible"):Connect(function()
			if not holder.Visible then
				visibleChangedConnection:Disconnect()
				game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
			end
		end)
	end
end)