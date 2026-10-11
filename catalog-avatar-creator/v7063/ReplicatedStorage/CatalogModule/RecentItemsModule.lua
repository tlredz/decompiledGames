local RecentItemsModule = {}
require(script.Parent)
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local batchItemDetails = {}

function RecentItemsModule.AddRecentItem(_, instance, p: number, name)
	if typeof(name) == "EnumItem" then
		name = name.Name or name
	end

	local formatted = `{name}:{p}`
	local v = not instance:GetAttribute("RecentItems") and {}
		or string.split(instance:GetAttribute("RecentItems"), ",")
		or {}
	local index = table.find(v, formatted)

	if index then
		table.remove(v, index)
	end

	table.insert(v, 1, formatted)

	for _ = 101, #v do
		table.remove(v, 101)
	end

	instance:SetAttribute("RecentItems", table.concat(v, ","))
end

function RecentItemsModule.RemoveRecentItem(_, instance, p: number, name)
	if typeof(name) == "EnumItem" then
		name = name.Name or name
	end

	local formatted = `{name}:{p}`
	local v

	if instance:GetAttribute("RecentItems") then
		v = string.split(instance:GetAttribute("RecentItems"), ",")

		if not v then
			v = {}
		end
	else
		v = {}
	end

	repeat
		local index = table.find(v, formatted)

		if index then
			print("Removed!")
			table.remove(v, index)
		end
	until not index

	instance:SetAttribute("RecentItems", table.concat(v, ","))
end

function RecentItemsModule.GetRecentItems(_, p)
	local v = {}
	local v2 = {}
	local v3 = {}

	for k, v4 in pairs(string.split((p or game.Players.LocalPlayer):GetAttribute("RecentItems") or "", ",")) do
		local v5 = tonumber(string.match(v4, "%d+"))

		if string.match(v4, "Asset:") then
			table.insert(v, v5)
		elseif string.match(v4, "Bundle:") then
			table.insert(v3, v5)
		end

		v2[v4] = k
	end

	local batchItemDetails2 = ItemDetailsFetcher:GetBatchItemDetails(v, Enum.AvatarItemType.Asset) or {}
	local batchItemDetails3 = ItemDetailsFetcher:GetBatchItemDetails(v3, Enum.AvatarItemType.Bundle) or {}
	table.clear(batchItemDetails)

	for _, batchItemDetail in pairs(batchItemDetails2) do
		batchItemDetails[v2["Asset:" .. batchItemDetail.Id]] = batchItemDetail
	end

	for _, batchItemDetail in pairs(batchItemDetails3) do
		batchItemDetails[v2["Bundle:" .. batchItemDetail.Id]] = batchItemDetail
	end

	return batchItemDetails
end

return RecentItemsModule