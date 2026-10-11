local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local parentModule = require(script.Parent)
local CatalogConstants = require(game.ReplicatedStorage.Data.CatalogConstants)
local v = {}
local BuggedAssetsDetector = {}

for _, defaultClothingId in pairs(CatalogConstants.DefaultClothingIds) do
	v[tonumber(defaultClothingId)] = true
end

local v2 = {}

function BuggedAssetsDetector.GetBuggedAssetIds(_, p)
	local v3 = {}

	for _, v4 in pairs(CatalogModule:GetEquippedAssetIds(p)) do
		if not v[tonumber(v4)] then
			table.insert(v3, v4)
		end
	end

	if #v3 == 0 then
		return {}
	end

	local batchItemDetails = parentModule:GetBatchItemDetails(v3, Enum.AvatarItemType.Asset, 2)

	if batchItemDetails == nil then
		warn("GetBuggedAssetIds: Failed to fetch ItemDetails. Not treating any assets as bugged.")
		return {}
	end

	local v4 = {}

	for _, batchItemDetail in pairs(batchItemDetails) do
		v4[tonumber(batchItemDetail.Id)] = true
	end

	local result = {}

	for _, v5 in pairs(v3) do
		if v4[tonumber(v5)] then
			continue
		end

		if v2[v5] == nil then
			v2[v5] = parentModule:GetItemDetails(v5, Enum.AvatarItemType.Asset, 1) == nil
		end

		if v2[v5] then
			table.insert(result, v5)
		end
	end

	return result
end

return BuggedAssetsDetector