local items = {}
local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
os.date("!*t")
local HttpService = game:GetService("HttpService")
table.insert(
	items,
	(HttpService:JSONDecode("{\"TotalQuantity\":0,\"CreatorTargetId\":61648063,\"Owned\":true,\"AssetType\":\"EmoteAnimation\",\"ExpectedSellerId\":61648063,\"ItemRestrictions\":[],\"ItemStatus\":[],\"ProductId\":6129613700522786,\"IsPurchasable\":false,\"SaleLocationType\":\"ShopAndAllExperiences\",\"FavoriteCount\":0,\"ItemType\":\"Asset\",\"HasResellers\":false,\"Id\":93777414456517,\"Description\":\"You're gonna get dizzy!!!\",\"UnitsAvailableForConsumption\":0,\"CreatorHasVerifiedBadge\":true,\"Price\":50,\"Name\":\"Spinning\",\"LowestResalePrice\":0,\"CollectibleItemId\":\"3e87179a-3f8c-4280-9678-336d673ed40c\",\"LowestPrice\":50,\"CreatorName\":\"itsMuneeeb\",\"CreatorType\":\"User\"}"))
)
local catalogSearchParams = CatalogSearchParams.new()

for _, subcategory in pairs(CatalogCategories.Featured.Subcategories) do
	if subcategory.DisplayName ~= "Featured" then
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
	Items = items,
	StartLayoutOrder = 3
}