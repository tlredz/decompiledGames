local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local HttpService = game:GetService("HttpService")
local items = {}

for _, v in pairs(HttpService:JSONDecode("[{\"ProductId\":1342660256,\"ItemRestrictions\":[],\"Genres\":[\"All\"],\"Description\":\"🎄 This hat was made to fit well on most hair accessories!!! \\n✨ Dress up in style this Christmas with this fabulous Red Santa Hat! Also comes with soft, white fluffy fur and a pom-pom :D\",\"IsPurchasable\":false,\"CreatorTargetId\":6312451,\"ExpectedSellerId\":1630317023,\"Owned\":true,\"AssetType\":\"Hat\",\"ItemStatus\":[],\"FavoriteCount\":2,\"ItemType\":\"Asset\",\"Id\":11722545347,\"PurchaseCount\":0,\"Price\":50,\"Name\":\"Santa Hat [Fits Most Hair!]\",\"CreatorHasVerifiedBadge\":false,\"CreatorName\":\"-pastels-\",\"CreatorType\":\"Group\"}]")) do
	table.insert(items, v)
end

local HttpService2 = game:GetService("HttpService")
table.insert(
	items,
	HttpService2:JSONDecode("[{\"Description\":\"enjoy the holly jolly holiday christmas season with this santa hat\",\"CreatorTargetId\":1157409,\"Price\":50,\"AssetType\":\"Hat\",\"ProductId\":1687899991,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"NotApplicable\",\"FavoriteCount\":567,\"ItemType\":\"Asset\",\"Id\":15352219418,\"PurchaseCount\":0,\"Name\":\"christmas hat\",\"CreatorHasVerifiedBadge\":true,\"CreatorName\":\"WhoseTrade\",\"CreatorType\":\"User\"},{\"Description\":\"it's a santa hat for the holidays! xmas navidad or christmas whatever it is, north pole in december is ready for this winter classic.\\n\\nshop more whosetrade & Plaything accessories https://www.roblox.com/catalog?Keyword=whosetrade&Category=11&Subcategory=19&salesTypeFilter=1&SortType=2&SortAggregation=3\",\"CreatorTargetId\":1157409,\"Price\":50,\"AssetType\":\"Hat\",\"ProductId\":1581310785,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"NotApplicable\",\"FavoriteCount\":422,\"ItemType\":\"Asset\",\"Id\":14075042214,\"PurchaseCount\":0,\"Name\":\"🎄 santa hat 🎅\",\"CreatorHasVerifiedBadge\":true,\"CreatorName\":\"WhoseTrade\",\"CreatorType\":\"User\"}]")[math.random(1, 2)]
)
local catalogSearchParams = CatalogSearchParams.new()

for _, subcategory in pairs(CatalogCategories.Christmas.Subcategories) do
	if subcategory.DisplayName ~= "Accessories" then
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
	StartLayoutOrder = 4
}