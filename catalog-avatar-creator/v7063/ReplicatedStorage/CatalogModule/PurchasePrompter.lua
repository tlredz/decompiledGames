local MarketplaceService = game:GetService("MarketplaceService")
local ItemDetailsFetcher = require(script.Parent.ItemDetailsFetcher)
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local PurchasePrompter = {}

function PurchasePrompter.PromptItemPurchase(_, itemId: number, p, flag: boolean?)
	local itemType = p or Enum.AvatarItemType.Asset
	local localPlayer = game.Players.LocalPlayer
	Analytics.FunnelStep("ItemPurchase", "PurchasePrompted", Analytics.ItemSession(itemId))
	local success, result = pcall(function()
		return ItemDetailsFetcher:GetItemDetails(itemId, itemType, 1, true)
	end)

	if success and result then
		game.ReplicatedStorage.Events.ItemDetailsDuringPromptItemPurchase:FireServer(itemId, itemType, result)
	else
		warn("Error fetching Item Details to send to Server during PIP.")
	end

	local success2, result2 = pcall(function()
		if flag then
			return
		end

		local v = game.ReplicatedStorage.Events.ClientGetCurrentlyOpenStoreInfo:Invoke()

		if v and v.Id then
			local id = v.Id
			game.ReplicatedStorage.Events.ViewingStoreDuringPromptItemPurchase:FireServer(itemId, itemType, id)
		end
	end)

	if not success2 then
		warn("PIP Store Purchase Attribution ERROR:", result2)
	end

	if
		success
		and result
		and result.ItemRestrictions
		and typeof(result.ItemRestrictions) == "table"
		and #result.ItemRestrictions > 0
		and (table.find(result.ItemRestrictions, "Collectible") or table.find(result.ItemRestrictions, "Limited") or table.find(result.ItemRestrictions, "LimitedUnique"))
	then
		print("Prompting limited item purchase on the server")
		game.ReplicatedStorage.Events.CatalogGuiRemoteEvent:FireServer({
			Action = "PromptItemPurchase",
			ItemId = itemId,
			ItemType = itemType
		})
	elseif itemType == Enum.AvatarItemType.Bundle or itemType == "Bundle" then
		MarketplaceService:PromptBundlePurchase(localPlayer, itemId)
	else
		MarketplaceService:PromptPurchase(localPlayer, itemId)
	end
end

function PurchasePrompter.PromptBulkPurchase(_, items)
	game.ReplicatedStorage.Events.CatalogGuiRemoteEvent:FireServer({
		Action = "PromptBulkPurchase",
		Items = items
	})
end

return PurchasePrompter