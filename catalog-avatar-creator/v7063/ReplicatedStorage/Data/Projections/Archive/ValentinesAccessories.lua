local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local HttpService = game:GetService("HttpService")
local jsonDecode = HttpService:JSONDecode("[{\"Description\":\"What’s not to love? It’s the perfect item to complete your outfit! \\n\\nAvailable in pink, red, b/w, blue, teal, orange, sage green, and brown! \\n\\nhttps://www.roblox.com/catalog?Category=11&CreatorName=%E2%80%A2%20kay%E2%80%99s%20apparel%20%E2%80%A2&salesTypeFilter=1 \\n\\nModeled and textured by MiracleDrops!\",\"CreatorHasVerifiedBadge\":false,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Id\":12252278746,\"Price\":65,\"AssetType\":\"Hat\",\"PurchaseCount\":184,\"CreatorTargetId\":13838042,\"Name\":\"Aesthetic Y2K Heart Wave Purple Headphones\",\"ProductId\":1365022413,\"ItemRestrictions\":[],\"ItemStatus\":[],\"CreatorName\":\"• kay’s apparel •\",\"CreatorType\":\"Group\"},{\"Description\":\"Preppy Red Heart Ear Muffs ... with Heart Boppers!! 💝\\n\\n💖 Check out more colours below:\\nRed Version: www.roblox.com/catalog/11837916998\\nBlue Version: www.roblox.com/catalog/11837936980\\nBlack Version: www.roblox.com/catalog/11837945444\\nPink Version [has Smaller Boppers]: www.roblox.com/catalog/8787039677\",\"CreatorHasVerifiedBadge\":false,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Id\":11837916998,\"Price\":50,\"AssetType\":\"Hat\",\"PurchaseCount\":224,\"CreatorTargetId\":4046112,\"Name\":\"Preppy Red Heart Ear Muffs with Heart Boppers\",\"ProductId\":1346829155,\"ItemRestrictions\":[],\"ItemStatus\":[],\"CreatorName\":\"Muneeb3D\",\"CreatorType\":\"Group\"},{\"Description\":\"What’s not to love? It’s the perfect item to complete your outfit! \\n\\nAvailable in pink, red, b/w, blue, teal, yellow, orange, sage green, and brown! \\n\\nhttps://www.roblox.com/catalog?Category=11&CreatorName=%E2%80%A2%20kay%E2%80%99s%20apparel%20%E2%80%A2&salesTypeFilter=1 \\n\\nModeled and textured by MiracleDrops!\",\"CreatorHasVerifiedBadge\":false,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Id\":12252270352,\"Price\":65,\"AssetType\":\"Hat\",\"PurchaseCount\":570,\"CreatorTargetId\":13838042,\"Name\":\"Aesthetic Y2K Heart Wave Pink Headphones\",\"ProductId\":1365022936,\"ItemRestrictions\":[],\"ItemStatus\":[],\"CreatorName\":\"• kay’s apparel •\",\"CreatorType\":\"Group\"},{\"Description\":\"What’s not to love? It’s the perfect item to complete your outfit! \\n\\nAvailable in pink, red, b/w, blue, teal, yellow, orange, sage green, and brown! \\n\\nhttps://www.roblox.com/catalog?Category=11&CreatorName=%E2%80%A2%20kay%E2%80%99s%20apparel%20%E2%80%A2&salesTypeFilter=1 \\n\\nModeled and textured by MiracleDrops!\",\"CreatorHasVerifiedBadge\":false,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Id\":12252274320,\"Price\":65,\"AssetType\":\"Hat\",\"PurchaseCount\":370,\"CreatorTargetId\":13838042,\"Name\":\"Aesthetic Y2K Heart Wave Red Headphones\",\"ProductId\":1365023175,\"ItemRestrictions\":[],\"ItemStatus\":[],\"CreatorName\":\"• kay’s apparel •\",\"CreatorType\":\"Group\"}]")
local HttpService2 = game:GetService("HttpService")
table.insert(
	jsonDecode,
	HttpService2:JSONDecode("{\"Description\":\"Thanks for buying! Check out my catalog for more !💜\\n\\nRecolors: https://www.roblox.com/catalog?Category=13&Subcategory=40&CreatorName=miracledrops\\n\\nGroup Catalog:  https://www.roblox.com/catalog?Category=11&Subcategory=19&CreatorName=MiracleDrops&CreatorType=Group\",\"CreatorTargetId\":46997221,\"Owned\":false,\"AssetType\":\"Hat\",\"ExpectedSellerId\":46997221,\"ItemRestrictions\":[],\"ItemStatus\":[],\"IsPurchasable\":true,\"SaleLocationType\":\"NotApplicable\",\"FavoriteCount\":139,\"ItemType\":\"Asset\",\"Id\":13813832735,\"Price\":53,\"Name\":\"Pink Bow Full of Valentine Heart Balloons\",\"ProductId\":1562805274,\"Genres\":[\"All\"],\"CreatorHasVerifiedBadge\":true,\"CreatorName\":\"MiracleDrops\",\"CreatorType\":\"User\"}")
)
local HttpService3 = game:GetService("HttpService")

for _, v in pairs(HttpService3:JSONDecode("[{\"Description\":\"Thanks for buying! Follow me on twitter @MiracleDropsRBX 💜\\n\\nWant more items?: https://www.roblox.com/catalog?Category=13&Subcategory=40&CreatorName=miracledrops\",\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Id\":7062107004,\"Price\":100,\"AssetType\":\"BackAccessory\",\"CreatorHasVerifiedBadge\":true,\"CreatorTargetId\":46997221,\"Name\":\"Valentine’s Day Bow & Arrow\",\"ProductId\":1188485711,\"ItemRestrictions\":[],\"ItemStatus\":[],\"CreatorName\":\"MiracleDrops\",\"CreatorType\":\"User\"},{\"Description\":\"Thanks for buying! Check out the group store for more! 💜\\n\\nRecolors: https://www.roblox.com/catalog?Category=11&Subcategory=19&CreatorName=MiracleDrops&CreatorType=Group\\n\\nMain Catalog: https://www.roblox.com/catalog?Category=13&Subcategory=40&CreatorName=miracledrops\",\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Id\":11329618970,\"Price\":70,\"AssetType\":\"Hat\",\"CreatorHasVerifiedBadge\":false,\"CreatorTargetId\":4314601,\"Name\":\"Soft Cutesy Hair Bows in Pink\",\"ProductId\":1328114330,\"ItemRestrictions\":[],\"ItemStatus\":[],\"CreatorName\":\"MiracleDrops\",\"CreatorType\":\"Group\"},{\"Description\":\"Thanks for buying! Check out the group store for more ! 💜\\n\\nRecolors: https://www.roblox.com/catalog?Category=11&Subcategory=19&CreatorName=MiracleDrops&CreatorType=Group\\n\\nMain Catalog: https://www.roblox.com/catalog?Category=13&Subcategory=40&CreatorName=miracledrops\",\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Id\":11485855435,\"Price\":15,\"AssetType\":\"FaceAccessory\",\"CreatorHasVerifiedBadge\":false,\"CreatorTargetId\":4314601,\"Name\":\"Red Flaming Heart Shades\",\"ProductId\":1334493995,\"ItemRestrictions\":[],\"ItemStatus\":[],\"CreatorName\":\"MiracleDrops\",\"CreatorType\":\"Group\"},{\"Description\":\"Thanks for buying! Check out the group store for more! 💜\\n\\nRecolors: https://www.roblox.com/catalog?Category=11&Subcategory=19&CreatorName=MiracleDrops&CreatorType=Group\\n\\nMain Catalog: https://www.roblox.com/catalog?Category=13&Subcategory=40&CreatorName=miracledrops\",\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Id\":11382459347,\"Price\":70,\"AssetType\":\"Hat\",\"CreatorHasVerifiedBadge\":false,\"CreatorTargetId\":4314601,\"Name\":\"Valentines Heart Earmuffs Red\",\"ProductId\":1330397892,\"ItemRestrictions\":[],\"ItemStatus\":[],\"CreatorName\":\"MiracleDrops\",\"CreatorType\":\"Group\"}]")) do
	table.insert(jsonDecode, v)
end

local catalogSearchParams = CatalogSearchParams.new()

for _, subcategory in pairs(CatalogCategories.Valentines.Subcategories) do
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
	Items = jsonDecode,
	StartLayoutOrder = 5
}