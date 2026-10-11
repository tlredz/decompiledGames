local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local HttpService = game:GetService("HttpService")
Items = HttpService:JSONDecode("[{\"CreatorTargetId\":61648063,\"FavoriteCount\":1327,\"ItemType\":\"Asset\",\"PurchaseCount\":8865,\"Description\":\"Messy, long & wavy black hair!\",\"Genres\":[\"All\"],\"Id\":7137529422,\"Price\":60,\"AssetType\":\"HairAccessory\",\"Name\":\"Messy Long Boy Hair (Black)\",\"ItemRestrictions\":[],\"ProductId\":1191690965,\"ItemStatus\":[],\"CreatorName\":\"MuneebParwazMP\",\"CreatorType\":\"User\"}]")
local catalogSearchParams = CatalogSearchParams.new()

for _, subcategory in pairs(CatalogCategories.Hair.Subcategories) do
	if subcategory.DisplayName ~= "All Hair" then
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
	StartLayoutOrder = 10
}