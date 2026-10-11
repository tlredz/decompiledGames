local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local ITEM_SET = require(script.Parent.ITEM_SET)

local function GetSearchParamsFromCategoryName(p, p2)
	local catalogSearchParams = CatalogSearchParams.new()

	for _, subcategory in pairs(CatalogCategories[p].Subcategories) do
		if subcategory.DisplayName ~= p2 then
			continue
		end

		for k, searchParam in pairs(subcategory.SearchParams) do
			catalogSearchParams[k] = searchParam
		end

		break
	end

	catalogSearchParams.SearchKeyword = string.gsub(catalogSearchParams.SearchKeyword, "^,", "")
	return catalogSearchParams
end

function IsModified(p, p2: string)
	return p[p2] ~= CatalogSearchParams.new()[p2]
end

return {
	GetItemsToProject = function(_, p: string, p2, data)
		if script:GetAttribute("ProjectionDisabled") then
			return {}
		end

		for _, v in pairs({
			"SortType",
			"SortAggregation",
			"CreatorName",
			"CreatorType",
			"CreatorId"
		}) do
			if IsModified(data, v) then
				return {}
			end
		end

		local success, result = pcall(function()
			if p == "Featured" then
				local v = script.Parent.GetAnimPacksConfig:InvokeServer("featured_animation_packs")
				local ids = {}

				for _, v2 in pairs(v or {}) do
					table.insert(ids, v2.Id)
				end

				local clone = table.clone(ids)

				for _, v2 in pairs({
					86907655498707,
					136303278015801,
					97685576100677,
					77936009668234
				}) do
					table.insert(clone, v2)
				end

				local result = {}

				if data.SearchKeyword == "" then
					for _, featuredRobloxItem in pairs(ITEM_SET.FeaturedRobloxItems) do
						table.insert(result, featuredRobloxItem)
					end
				end

				for _, v2 in pairs(ITEM_SET:FilterIdsAndName(clone, data.SearchKeyword)) do
					table.insert(result, v2)
				end

				return result
			else
				if p == "Hair" and p2.DisplayName == "All Hair" then
					return ITEM_SET:FilterAssetTypeAndName(Enum.AssetType.HairAccessory, data.SearchKeyword)
				end

				if p == "Animations" then
					if p2.DisplayName == "All" then
						return ITEM_SET:FilterAssetAndBundleTypesAndName(
							{ Enum.BundleType.Animations, Enum.AssetType.EmoteAnimation },
							data.SearchKeyword,
							"ByItemType"
						)
					end

					if p2.DisplayName == "Emotes" then
						return ITEM_SET:FilterAssetTypeAndName(Enum.AssetType.EmoteAnimation, data.SearchKeyword)
					end

					if p2.DisplayName == "Anim Packs" then
						return ITEM_SET:FilterBundleTypeAndName(Enum.BundleType.Animations, data.SearchKeyword)
					end
				elseif p == "Backgrounds" then
					return ITEM_SET:FilterAssetTypeAndName(Enum.AssetType.AvatarBackground, data.SearchKeyword)
				else
					return {}
				end
			end
		end)
		local result2 = {}

		for _, v in pairs(not success and {} or result) do
			if v.IsOffSale then
				local RunService = game:GetService("RunService")

				if RunService:IsStudio() then
					print("Skipping", v.Name, "as it is an off-sale projection.")
				end
			elseif v.Price >= data.MinPrice and v.Price <= data.MaxPrice then
				table.insert(result2, v)
			end
		end

		return result2
	end
}