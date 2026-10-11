local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local HttpService = game:GetService("HttpService")
local jsonDecode = HttpService:JSONDecode("[{\"TotalQuantity\":0,\"CreatorTargetId\":6312451,\"Price\":85,\"AssetType\":\"Hat\",\"ProductId\":7043673761739979,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"ShopAndAllExperiences\",\"FavoriteCount\":3513,\"ItemType\":\"Asset\",\"HasResellers\":false,\"Id\":11722545347,\"CollectibleItemId\":\"e4ba6e81-d834-4626-81c9-9418f841efa4\",\"UnitsAvailableForConsumption\":0,\"PurchaseCount\":0,\"CreatorHasVerifiedBadge\":false,\"Name\":\"Christmas\",\"LowestResalePrice\":0,\"Description\":\"🎄 This hat was made to fit well on most hair, mask, and helmet accessories!!! \\n✨ Dress up in style this Christmas with this fabulous Red Santa Hat! Also comes with soft, white fluffy fur and a pom-pom :D\\n\\nCheck out all of the colours here:\\n❤️ www.roblox.com/catalog/11722545347\\n💚 www.roblox.com/catalog/11859842854\\n🖤 www.roblox.com/catalog/11859845519\",\"LowestPrice\":85,\"CreatorName\":\"-Pastel UGC-\",\"CreatorType\":\"Group\"},{\"TotalQuantity\":0,\"CreatorTargetId\":32825573,\"Price\":60,\"AssetType\":\"ShoulderAccessory\",\"ProductId\":6498747262551691,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"ShopAndAllExperiences\",\"FavoriteCount\":2725,\"ItemType\":\"Asset\",\"HasResellers\":false,\"Id\":15057739388,\"CollectibleItemId\":\"21b4ea5c-d698-460e-94b5-e57f5f143f43\",\"UnitsAvailableForConsumption\":0,\"PurchaseCount\":0,\"CreatorHasVerifiedBadge\":true,\"Name\":\"candy cane swordpack\",\"LowestResalePrice\":0,\"Description\":\"a delicious candy cane sword pack on your back!\\n\\nshop more whosetrade & Plaything accessories https://www.roblox.com/catalog?Keyword=whosetrade&Category=11&Subcategory=19&SortType=3\",\"LowestPrice\":60,\"CreatorName\":\"On Clearance\",\"CreatorType\":\"Group\"},{\"TotalQuantity\":0,\"CreatorTargetId\":17387002,\"Price\":85,\"AssetType\":\"Hat\",\"ProductId\":3017421997159273,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"ShopAndAllExperiences\",\"FavoriteCount\":3,\"ItemType\":\"Asset\",\"HasResellers\":false,\"Id\":78153764102977,\"CollectibleItemId\":\"5837efa6-9b43-4aa0-b534-e2af5d1a114c\",\"UnitsAvailableForConsumption\":0,\"PurchaseCount\":0,\"CreatorHasVerifiedBadge\":false,\"Name\":\"Christmas\",\"LowestResalePrice\":0,\"Description\":\"Other colors 🌟\\nRed - https://www.roblox.com/catalog/78153764102977/Christmas\\nPink - https://www.roblox.com/catalog/100620512428408/Christmas\\nGreen - https://www.roblox.com/catalog/123950928627775/Christmas\\nBlack - https://www.roblox.com/catalog/95840186581833/Christmas\\nPurple - https://www.roblox.com/catalog/130700277774288/Christmas\\nYellow - https://www.roblox.com/catalog/139614118517743/Christmas\\nOrange - https://www.roblox.com/catalog/127758562105303/Christmas\\nBaby Blue - https://www.roblox.com/catalog/121368781499646/Christmas\\nBlue - https://www.roblox.com/catalog/124029623530552/Christmas\\n\\nJoin the group for more UGC ✨\\nhttps://www.roblox.com/groups/17387002/Alorey\",\"LowestPrice\":85,\"CreatorName\":\"Alorey\",\"CreatorType\":\"Group\"}]")
local HttpService2 = game:GetService("HttpService")
local jsonDecode2 = HttpService2:JSONDecode("[{\"TotalQuantity\":0,\"CreatorTargetId\":16723812,\"Price\":60,\"AssetType\":\"HairAccessory\",\"ProductId\":6498177919344831,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"ShopAndAllExperiences\",\"FavoriteCount\":45,\"ItemType\":\"Asset\",\"HasResellers\":false,\"Id\":91030756481014,\"CollectibleItemId\":\"9930eb1b-db86-4925-bfa0-601eb692ae3b\",\"UnitsAvailableForConsumption\":0,\"PurchaseCount\":0,\"CreatorHasVerifiedBadge\":false,\"Name\":\"Christmas\",\"LowestResalePrice\":0,\"Description\":\"Layered blonde hair with a classic Santa hat for a festive style.\\n\\n♡ Other Colors Available:\\nhttps://www.roblox.com/catalog?Keyword=Christmas&Category=1&CreatorName=VYED&CreatorType=Group&salesTypeFilter=1\",\"LowestPrice\":60,\"CreatorName\":\"VYED\",\"CreatorType\":\"Group\"},{\"TotalQuantity\":0,\"CreatorTargetId\":16723812,\"Price\":60,\"AssetType\":\"HairAccessory\",\"ProductId\":4888357921771151,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"ShopAndAllExperiences\",\"FavoriteCount\":29,\"ItemType\":\"Asset\",\"HasResellers\":false,\"Id\":90926455738732,\"CollectibleItemId\":\"f2967b25-c4b8-4ec7-904f-820410b0d011\",\"UnitsAvailableForConsumption\":0,\"PurchaseCount\":0,\"CreatorHasVerifiedBadge\":false,\"Name\":\"Christmas\",\"LowestResalePrice\":0,\"Description\":\"Layered black hair with a classic Santa hat for a festive style.\\n\\n♡ Other Colors Available:\\nhttps://www.roblox.com/catalog?Keyword=Christmas&Category=1&CreatorName=VYED&CreatorType=Group&salesTypeFilter=1\",\"LowestPrice\":60,\"CreatorName\":\"VYED\",\"CreatorType\":\"Group\"},{\"TotalQuantity\":0,\"CreatorTargetId\":16723812,\"Price\":60,\"AssetType\":\"HairAccessory\",\"ProductId\":3497306160327649,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"ShopAndAllExperiences\",\"FavoriteCount\":118,\"ItemType\":\"Asset\",\"HasResellers\":false,\"Id\":78516490113684,\"CollectibleItemId\":\"7d08f4b7-97a9-481d-8251-56e82fd51873\",\"UnitsAvailableForConsumption\":0,\"PurchaseCount\":0,\"CreatorHasVerifiedBadge\":false,\"Name\":\"Christmas\",\"LowestResalePrice\":0,\"Description\":\"Layered brown hair with a classic Santa hat for a festive style.\\n\\n♡ Other Colors Available:\\nhttps://www.roblox.com/catalog?Keyword=Christmas&Category=1&CreatorName=VYED&CreatorType=Group&salesTypeFilter=1\",\"LowestPrice\":60,\"CreatorName\":\"VYED\",\"CreatorType\":\"Group\"}]")
table.insert(jsonDecode, jsonDecode2[math.random(1, #jsonDecode2)])
Random.new():Shuffle(jsonDecode)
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
	Items = jsonDecode,
	StartLayoutOrder = 2
}