local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local HttpService = game:GetService("HttpService")
Items = HttpService:JSONDecode("[{\"CreatorTargetId\":61648063,\"FavoriteCount\":9062,\"ItemType\":\"Asset\",\"PurchaseCount\":47199,\"Description\":\"\\\"This adorable little Shiba will be your friend for life!\\n\\nCollaborated with @ZebraRBLX\\\"\",\"Genres\":[\"All\"],\"Id\":5200799092,\"Price\":25,\"AssetType\":\"ShoulderAccessory\",\"Name\":\"Shiba Friend\",\"ItemRestrictions\":[],\"ProductId\":1003828508,\"ItemStatus\":[],\"CreatorName\":\"MuneebParwazMP\",\"CreatorType\":\"User\"}]")
local catalogSearchParams = CatalogSearchParams.new()

for _, subcategory in pairs(CatalogCategories.Accessories.Subcategories) do
	if subcategory.DisplayName ~= "Shoulder" then
		continue
	end

	for k, searchParam in pairs(subcategory.SearchParams) do
		catalogSearchParams[k] = searchParam
	end

	break
end

catalogSearchParams.SearchKeyword = string.gsub(catalogSearchParams.SearchKeyword, "^,", "")
return {
	MeetsCriteria = function(_, p)
		if script:GetAttribute("ProjectionDisabled") then
			return false
		end

		catalogSearchParams.Limit = p.Limit

		if catalogSearchParams == p then
			return true
		end

		catalogSearchParams.IncludeOffSale = not catalogSearchParams.IncludeOffSale

		if catalogSearchParams ~= p then
			return
		end

		catalogSearchParams.IncludeOffSale = not catalogSearchParams.IncludeOffSale
		return true
	end,
	Items = Items,
	StartLayoutOrder = 4
}