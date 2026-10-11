local v = {
	91782095298675,
	136303278015801,
	86907655498707,
	81366453258399,
	74303052369638,
	97685576100677,
	77936009668234,
	72138658034304,
	115687732623271,
	79994338889423,
	124277061474821,
	102461114840979,
	120301574823560,
	72594580399665,
	134358501405344,
	106759881666147,
	120122262998954,
	77292664304305,
	111867717092949,
	128793026136599,
	132767829835091,
	74975550260936,
	123194115881756,
	105354835665331,
	73214646867685,
	93666313144250,
	113919730505150,
	112084079223111,
	84952882806640,
	79013756163598,
	113256486914261,
	94642097969857,
	107717070690952,
	95012204603459,
	116622495302273,
	118341916877622
}
local ids = {}
pcall(function()
	local v2 = script.Parent.GetAnimPacksConfig:InvokeServer("projected_animation_packs")

	for _, v3 in pairs(v2) do
		table.insert(ids, v3.Id)
	end
end)
local success, result = pcall(function()
	local AvatarEditorService = game:GetService("AvatarEditorService")
	return AvatarEditorService:GetBatchItemDetailsAsync(v, Enum.AvatarItemType.Asset)
end)
local allItemDetails = not success and {} or result
pcall(function()
	local AvatarEditorService = game:GetService("AvatarEditorService")

	for _, v2 in pairs(AvatarEditorService:GetBatchItemDetailsAsync(ids, Enum.AvatarItemType.Bundle)) do
		table.insert(allItemDetails, v2)
	end
end)
local featuredRobloxItems = {}
task.spawn(function()
	local catalogSearchParams = CatalogSearchParams.new()
	catalogSearchParams.CreatorName = "Roblox"
	catalogSearchParams.CreatorType = Enum.CreatorTypeFilter.User
	catalogSearchParams.SortType = Enum.CatalogSortType.RecentlyCreated
	catalogSearchParams.IncludeOffSale = false
	catalogSearchParams.Limit = 10
	local AvatarEditorService = game:GetService("AvatarEditorService")
	local currentPage = AvatarEditorService:SearchCatalog(catalogSearchParams):GetCurrentPage()

	for _, v2 in pairs(currentPage) do
		local MarketplaceService = game:GetService("MarketplaceService")
		local productInfo = MarketplaceService:GetProductInfo(v2.Id, Enum.InfoType[v2.ItemType])

		if DateTime.fromIsoDate(productInfo.Created).UnixTimestamp > DateTime.now().UnixTimestamp - 432000 then
			v2.NewLabel = true
			table.insert(featuredRobloxItems, v2)
		else
			break
		end
	end
end)
local ITEMSET = {}
ITEMSET.AllItemDetails = allItemDetails
ITEMSET.FeaturedRobloxItems = featuredRobloxItems

function ITEMSET.FilterIdsAndName(_, list, value: string?)
	local v2 = {}
	local v3 = value or ""

	for _, v4 in pairs(list) do
		v2[v4] = true
	end

	local clones = {}

	for _, v4 in pairs(allItemDetails) do
		if not (v2[v4.Id] and string.match(v4.Name:lower(), v3:lower())) then
			continue
		end

		table.insert(clones, table.clone(v4))
	end

	pcall(function()
		table.sort(clones, function(a, b)
			return table.find(list, a.Id) < table.find(list, b.Id)
		end)
	end)
	return clones
end

function ITEMSET.FilterAssetTypeAndName(_, p, value: string?)
	local v2 = value or ""
	local clones = {}

	for _, v3 in pairs(allItemDetails) do
		if not ((v3.AssetType == p or v3.AssetType == p.Name) and string.match(v3.Name:lower(), v2:lower())) then
			continue
		end

		table.insert(clones, table.clone(v3))
	end

	return clones
end

function ITEMSET.FilterBundleTypeAndName(_, p, value: string?)
	local v2 = value or ""
	local clones = {}

	for _, v3 in pairs(allItemDetails) do
		if not ((v3.BundleType == p or v3.BundleType == p.Name) and string.match(v3.Name:lower(), v2:lower())) then
			continue
		end

		table.insert(clones, table.clone(v3))
	end

	return clones
end

function ITEMSET.FilterAssetAndBundleTypesAndName(_, items, value: string, value2: string)
	local v2 = value or ""
	local v3 = value2 or "None"
	local result2 = {}

	if v3 == "ByItemType" then
		local v4 = {}

		for _, item in pairs(items) do
			v4[item.Name] = {}
		end

		for _, v5 in pairs(allItemDetails) do
			if v4[v5.AssetType] then
				table.insert(v4[v5.AssetType], v5)
			elseif v4[v5.BundleType] then
				table.insert(v4[v5.BundleType], v5)
			end
		end

		for _, item in pairs(items) do
			for _, v5 in pairs(v4[item.Name]) do
				table.insert(result2, v5)
			end
		end

		return result2
	else
		if v3 ~= "None" then
			return result2
		end

		local v4 = {}

		for _, item in pairs(items) do
			v4[item.Name] = true
		end

		for _, v5 in pairs(allItemDetails) do
			if not ((v4[v5.AssetType] or v4[v5.BundleType]) and string.match(v5.Name:lower(), v2:lower())) then
				continue
			end

			table.insert(result2, table.clone(v5))
		end

		return result2
	end
end

return ITEMSET