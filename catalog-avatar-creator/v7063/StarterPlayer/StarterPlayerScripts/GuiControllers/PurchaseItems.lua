local LocalPlayer = game.Players.LocalPlayer
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local PurchasePrompter = require(game.ReplicatedStorage.CatalogModule.PurchasePrompter)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local GuiService = game:GetService("GuiService")
local purchaseItems = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PurchaseItems")
local scriptTemplates = purchaseItems:WaitForChild("ScriptTemplates")
local holder = purchaseItems:WaitForChild("Holder")
local main = holder:WaitForChild("Main")
local topbarKeepOutPadding = holder:WaitForChild("TopbarKeepOutPadding")
local list = main:WaitForChild("ItemsToPurchase"):WaitForChild("List")
local list2 = main:WaitForChild("ItemsInInventory"):WaitForChild("List")
local MarketplaceService = game:GetService("MarketplaceService")
game:GetService("CollectionService")
game:GetService("AvatarEditorService")
local v = nil
game.TextChatService.ChatCommands.PurchaseItems.Triggered:Connect(function(_, _: string)
	game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(purchaseItems)
	game.ReplicatedStorage.Events.ClientPurchaseItems:Fire(LocalPlayer.Character.Humanoid:FindFirstChildOfClass("HumanoidDescription") or LocalPlayer.Character.Humanoid:GetAppliedDescription())
end)

function UpdateNothingInListTextVisibilities()
	for _, v2 in pairs({ list, list2 }) do
		local visible = false

		for _, button in pairs(v2:GetChildren()) do
			if not (button:IsA("GuiButton") and button.Name ~= "BuyAll") then
				continue
			end

			visible = true
			break
		end

		v2.Parent.NothingInListText.Visible = not visible

		if v2:FindFirstChild("BuyAll") then
			v2.BuyAll.Visible = visible
		end
	end
end

local v2 = nil
game.ReplicatedStorage.Events.ClientPurchaseItems.Event:Connect(function(p, p2, p3)
	if holder.Visible and v2 == p then
		return
	end

	v2 = p
	main.LoadingOverlay.Visible = true
	main.Position = p3 or UDim2.fromScale(0.5, 0.5)
	topbarKeepOutPadding.PaddingTop = UDim.new(0, GuiService.TopbarInset.Max.Y)
	Transitions.Show(holder, main)
	v = p2

	local function RemoveItemButtonsIn(list3)
		for _, button in pairs(list3:GetChildren()) do
			if button:IsA("GuiButton") and button ~= main.ItemsToPurchase.List.BuyAll then
				button:Destroy()
			end
		end
	end

	RemoveItemButtonsIn(main.ItemsInInventory.List)
	RemoveItemButtonsIn(main.ItemsToPurchase.List)
	LocalPlayer.Character.Humanoid:UnequipTools()
	local names = {}

	for _, tool in pairs(LocalPlayer.Backpack:GetChildren()) do
		if tool:IsA("Tool") and tonumber(tool.Name) then
			table.insert(names, (tonumber(tool.Name)))
		end
	end

	local ownedAndUnownedItems, v3, v4, v5, _, v6 = CatalogModule:GetOwnedAndUnownedItems(p, names)

	local function SetPriceText(clone, data) -- 2 equivalent calls inferred from this helper
		local priceFromItemDetails = CatalogModule:GetPriceFromItemDetails(data)
		clone.ItemImage.Price.RobuxIcon.Visible = data.PriceStatus == nil
		clone.ItemImage.Price.Amount.Text = data.PriceStatus
			or priceFromItemDetails and NumbersUtil:addComas(priceFromItemDetails)
			or "-"
	end

	local function ListItem(clone, p4)
		if p4 then
			clone.Info.OwnershipStatus.Text = "Item Owned"
			clone.Info.OwnershipStatus.TextColor3 = Color3.fromRGB(85, 255, 127)
			clone.Parent = list2
		else
			clone.Parent = list
			clone.Activated:Connect(function()
				if clone.Parent == list then
					if clone:GetAttribute("PurchaseMethod") == "PromptPurchase" then
						PurchasePrompter:PromptItemPurchase(clone:GetAttribute("PurchaseId"), Enum.AvatarItemType.Asset)
					elseif clone:GetAttribute("PurchaseMethod") == "PromptBundlePurchase" then
						PurchasePrompter:PromptItemPurchase(
							clone:GetAttribute("PurchaseId"),
							Enum.AvatarItemType.Bundle
						)
					elseif clone:GetAttribute("PurchaseAttemptText") then
						game.ReplicatedStorage.Events.ClientPopupMessage:Fire(clone:GetAttribute("PurchaseAttemptText"))
					end
				end
			end)
		end
	end

	local function DisplayAsset(data, p4)
		local clone = scriptTemplates.PurchaseItemsFrameListItem:Clone()
		clone.ItemImage.Image = "rbxthumb://type=Asset&id=" .. data.Id .. "&w=150&h=150"
		clone.Info.ItemName.Text = data.Name or ""
		SetPriceText(clone, data) -- inferred equivalent call

		if data.IsOffSale then
			clone:SetAttribute("PurchaseAttemptText", "This item is currently offsale.")
		elseif
			data.ItemRestrictions
			and (table.find(data.ItemRestrictions, "Limited") or table.find(data.ItemRestrictions, "LimitedUnique"))
		then
			clone:SetAttribute("PurchaseAttemptText", "Limiteds are not purchasable in-game.")
		elseif data.IsPurchasable then
			clone:SetAttribute("PurchaseId", data.Id)
			clone:SetAttribute("PurchaseMethod", "PromptPurchase")
			clone:SetAttribute("ItemId", data.Id)
			clone:SetAttribute("ItemType", "Asset")
		else
			clone:SetAttribute("PurchaseAttemptText", "This item is not purchasable in-game.")
		end

		ListItem(clone, p4)
	end

	local function DisplayBundle(data, p4)
		local clone = scriptTemplates.PurchaseItemsFrameListItem:Clone()
		clone.ItemImage.Image = "rbxthumb://type=BundleThumbnail&id=" .. data.Id .. "&w=150&h=150"
		clone.Info.ItemName.Text = data.Name or "N/A"
		SetPriceText(clone, data) -- inferred equivalent call

		if data.IsOffSale then
			clone:SetAttribute("PurchaseAttemptText", "This bundle is currently offsale.")
		else
			clone:SetAttribute("PurchaseId", data.Id)
			clone:SetAttribute("PurchaseMethod", "PromptBundlePurchase")
			clone:SetAttribute("ItemId", data.Id)
			clone:SetAttribute("ItemType", "Bundle")
		end

		ListItem(clone, p4)
	end

	for _, ownedAndUnownedItem in pairs(ownedAndUnownedItems) do
		DisplayAsset(ownedAndUnownedItem, true)
	end

	for _, v7 in pairs(v3) do
		DisplayBundle(v7, true)
	end

	for _, v7 in pairs(v4) do
		DisplayAsset(v7, false)
	end

	for _, v7 in pairs(v5) do
		DisplayBundle(v7, false)
	end

	main.ItemsToPurchaseTitle.Text = "Items to Purchase (" .. NumbersUtil:addComas(v6) .. " Total):"
	UpdateNothingInListTextVisibilities()
	main.LoadingOverlay.Visible = false
end)

function MarkAsPurchased(p)
	p.LayoutOrder = -99
	p.Parent = list2
	p.Info.OwnershipStatus.Text = "Just Purchased"
	p.Info.OwnershipStatus.TextColor3 = Color3.fromRGB(0, 255, 255)
	UpdateNothingInListTextVisibilities()
end

MarketplaceService.PromptPurchaseFinished:Connect(function(_, p, p2)
	if p2 then
		local _, result = pcall(function()
			for _, child in pairs(list:GetChildren()) do
				if
					child:GetAttribute("PurchaseMethod") == "PromptPurchase"
					and child:GetAttribute("PurchaseId") == p
				then
					return child
				end
			end
		end)

		if result then
			MarkAsPurchased(result)
		end
	end
end)
MarketplaceService.PromptBundlePurchaseFinished:Connect(function(_, p, p2)
	if p2 then
		local _, result = pcall(function()
			for _, child in pairs(list:GetChildren()) do
				if
					child:GetAttribute("PurchaseMethod") == "PromptBundlePurchase"
					and child:GetAttribute("PurchaseId") == p
				then
					return child
				end
			end
		end)

		if result then
			MarkAsPurchased(result)
		end
	end
end)
MarketplaceService.PromptBulkPurchaseFinished:Connect(function(p, _, p2)
	if LocalPlayer == p then
		for _, item in pairs(p2.Items) do
			item.Id = item.Id or item.id
			item.Type = item.Type or item.type
			item.Status = item.Status or item.status

			if item.Status ~= Enum.MarketplaceItemPurchaseStatus.Success then
				continue
			end

			local v3 = item
			local success, result = pcall(function()
				for _, child in pairs(list:GetChildren()) do
					if
						tostring(child:GetAttribute("ItemId")) == tostring(v3.Id)
						and string.match(v3.Type.Name, child:GetAttribute("ItemType"))
					then
						return child
					end
				end
			end)

			if success and result then
				MarkAsPurchased(result)
			elseif not success then
				warn("Error finding purchased item button:", result)
			end
		end
	end
end)
main.Exit.Activated:Connect(function()
	if v then
		v.Visible = true
	end

	Transitions.Hide(holder, main)
end)
game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if p ~= purchaseItems and holder.Visible then
		v = nil
		Transitions.Hide(holder, main)
	end
end)
list.BuyAll.Activated:Connect(function()
	local v3 = {}

	for _, button in pairs(list:GetChildren()) do
		if button:IsA("GuiButton") and button:GetAttribute("ItemId") and button:GetAttribute("ItemType") then
			table.insert(v3, {
				Type = Enum.MarketplaceProductType["Avatar" .. button:GetAttribute("ItemType")],
				Id = tostring(button:GetAttribute("ItemId"))
			})
		end

		if #v3 == game.ReplicatedStorage.Configs:GetAttribute("PromptBulkPurchaseMaxItems") then
			break
		end
	end

	PurchasePrompter:PromptBulkPurchase(v3)
end)