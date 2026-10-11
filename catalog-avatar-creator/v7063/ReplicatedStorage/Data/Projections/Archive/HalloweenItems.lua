local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local HttpService = game:GetService("HttpService")
local items = {}

for _, v in pairs(HttpService:JSONDecode("[{\"FavoriteCount\":739802,\"ItemType\":\"Bundle\",\"CreatorTargetId\":1,\"CreatorHasVerifiedBadge\":true,\"Id\":201,\"Description\":\"\\\"No, you must believe me. It was a horseman, a dead one. Headless.\\\"\",\"Price\":31000,\"BundleType\":\"BodyParts\",\"Name\":\"Headless Horseman\",\"ItemRestrictions\":[],\"ProductId\":369653854,\"ItemStatus\":[],\"CreatorName\":\"Roblox\",\"CreatorType\":\"User\"},{\"FavoriteCount\":5986,\"ItemType\":\"Bundle\",\"CreatorTargetId\":1,\"CreatorHasVerifiedBadge\":true,\"Id\":203,\"Description\":\"\\\"In Witchcraft, each of us must reveal our own truth.\\\"\",\"Price\":250,\"BundleType\":\"BodyParts\",\"Name\":\"Halloween Witch\",\"ItemRestrictions\":[],\"ProductId\":369653856,\"ItemStatus\":[],\"CreatorName\":\"Roblox\",\"CreatorType\":\"User\"},{\"FavoriteCount\":345825,\"ItemType\":\"Bundle\",\"CreatorTargetId\":1,\"CreatorHasVerifiedBadge\":true,\"Id\":295,\"Description\":\"The toe bone's connected to the foot bone,\\r\\nThe foot bone's connected to the ankle bone,\\r\\nThe ankle bone's connected to the leg bone ....etc etc etc\",\"Price\":500,\"BundleType\":\"BodyParts\",\"Name\":\"Skeleton  \",\"ItemRestrictions\":[],\"ProductId\":369653961,\"ItemStatus\":[],\"CreatorName\":\"Roblox\",\"CreatorType\":\"User\"},{\"FavoriteCount\":218533,\"ItemType\":\"Bundle\",\"CreatorTargetId\":1,\"CreatorHasVerifiedBadge\":true,\"Id\":291,\"Description\":\"\\\"It is a truth universally acknowledged that a zombie in possession of brains must be in want of more brains.\\\"\",\"Price\":550,\"BundleType\":\"BodyParts\",\"Name\":\"Zombie\",\"ItemRestrictions\":[],\"ProductId\":369653956,\"ItemStatus\":[],\"CreatorName\":\"Roblox\",\"CreatorType\":\"User\"}]")) do
	table.insert(items, v)
end

local HttpService2 = game:GetService("HttpService")

for _, v in pairs(HttpService2:JSONDecode("[{\"Description\":\"messy black to orange halloween boy hair!!\",\"CreatorTargetId\":6312451,\"Price\":70,\"AssetType\":\"HairAccessory\",\"ProductId\":1631431557,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"NotApplicable\",\"FavoriteCount\":247,\"ItemType\":\"Asset\",\"Id\":14647935557,\"PurchaseCount\":0,\"Name\":\"🎃 Halloween Boy Hair\",\"CreatorHasVerifiedBadge\":false,\"CreatorName\":\"-Pastel UGC-\",\"CreatorType\":\"Group\"},{\"Description\":\"affordable & cheap shoulder bat animal wings to go with your halloween costumes wing\\n\\nshop more whosetrade & Plaything accessories https://www.roblox.com/catalog?Keyword=whosetrade&Category=11&Subcategory=19&salesTypeFilter=1&SortType=2&SortAggregation=3\",\"CreatorTargetId\":1157409,\"Price\":55,\"AssetType\":\"ShoulderAccessory\",\"ProductId\":1651089411,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"NotApplicable\",\"FavoriteCount\":86,\"ItemType\":\"Asset\",\"Id\":14860848825,\"PurchaseCount\":0,\"Name\":\"halloween bat wings\",\"CreatorHasVerifiedBadge\":true,\"CreatorName\":\"WhoseTrade\",\"CreatorType\":\"User\"}]")) do
	table.insert(items, v)
end

table.remove(items, #items)
local HttpService3 = game:GetService("HttpService")
table.insert(
	items,
	HttpService3:JSONDecode("{\"Description\":\"cheap & affordable but still high quality dragon vampire wings perfect for halloween\",\"CreatorTargetId\":1157409,\"Owned\":false,\"AssetType\":\"ShoulderAccessory\",\"ExpectedSellerId\":1157409,\"ItemRestrictions\":[],\"ItemStatus\":[],\"IsPurchasable\":true,\"SaleLocationType\":\"NotApplicable\",\"FavoriteCount\":58,\"ItemType\":\"Asset\",\"Id\":14987293116,\"Price\":55,\"Name\":\"black halloween dragon wings\",\"ProductId\":1662475418,\"Genres\":[\"All\"],\"CreatorHasVerifiedBadge\":true,\"CreatorName\":\"WhoseTrade\",\"CreatorType\":\"User\"}")
)
local HttpService4 = game:GetService("HttpService")
table.insert(
	items,
	HttpService4:JSONDecode("{\"Description\":\"Thanks for buying! Check out my catalog for more !💜\\n\\nRecolors: https://www.roblox.com/catalog?Category=13&Subcategory=40&CreatorName=miracledrops\\n\\nGroup Catalog:  https://www.roblox.com/catalog?Category=11&Subcategory=19&CreatorName=MiracleDrops&CreatorType=Group\",\"CreatorTargetId\":46997221,\"Owned\":false,\"AssetType\":\"NeckAccessory\",\"ExpectedSellerId\":46997221,\"ItemRestrictions\":[],\"ItemStatus\":[],\"IsPurchasable\":true,\"SaleLocationType\":\"NotApplicable\",\"FavoriteCount\":4,\"ItemType\":\"Asset\",\"Id\":14839723189,\"Price\":55,\"Name\":\"Candy Corn White Beaded Necklace\",\"ProductId\":1649069236,\"Genres\":[\"All\"],\"CreatorHasVerifiedBadge\":true,\"CreatorName\":\"MiracleDrops\",\"CreatorType\":\"User\"}")
)
local HttpService5 = game:GetService("HttpService")

for _, v in pairs(HttpService5:JSONDecode("[{\"TotalQuantity\":0,\"CreatorTargetId\":17387002,\"Price\":70,\"AssetType\":\"HairAccessory\",\"ProductId\":4440584715686843,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"ShopAndAllExperiences\",\"FavoriteCount\":7,\"ItemType\":\"Asset\",\"HasResellers\":false,\"Id\":80603321456376,\"CollectibleItemId\":\"86183feb-8de1-4d4f-8400-c27c069c0b18\",\"UnitsAvailableForConsumption\":0,\"PurchaseCount\":0,\"CreatorHasVerifiedBadge\":false,\"Name\":\"Fluffy Messy Boy Hair (Black to Orange)\",\"LowestResalePrice\":0,\"Description\":\"Other colors 🌟\\nhttps://www.roblox.com/catalog?Category=4&Subcategory=20&CreatorName=Alorey&CreatorType=Group&salesTypeFilter=1&SortType=3\\n\\nJoin the group for more UGC ✨\\nhttps://www.roblox.com/groups/17387002/Alorey\",\"LowestPrice\":70,\"CreatorName\":\"Alorey\",\"CreatorType\":\"Group\"},{\"TotalQuantity\":0,\"CreatorTargetId\":17387002,\"Price\":140,\"AssetType\":\"BackAccessory\",\"ProductId\":952623672057140,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"ShopAndAllExperiences\",\"FavoriteCount\":22,\"ItemType\":\"Asset\",\"HasResellers\":false,\"Id\":120372164866253,\"CollectibleItemId\":\"c1556a86-5082-48b0-8a17-ae8c099075ea\",\"UnitsAvailableForConsumption\":0,\"PurchaseCount\":0,\"CreatorHasVerifiedBadge\":false,\"Name\":\"Vampire Box\",\"LowestResalePrice\":0,\"Description\":\"Join the group for more UGC ✨\\nhttps://www.roblox.com/groups/17387002/Alorey\",\"LowestPrice\":140,\"CreatorName\":\"Alorey\",\"CreatorType\":\"Group\"},{\"TotalQuantity\":0,\"CreatorTargetId\":6312451,\"Price\":85,\"AssetType\":\"Hat\",\"ProductId\":3244072155047967,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"ShopAndAllExperiences\",\"FavoriteCount\":66,\"ItemType\":\"Asset\",\"HasResellers\":false,\"Id\":15920748519,\"CollectibleItemId\":\"16dd2ef8-38f6-4876-8ba2-561e09da0af5\",\"UnitsAvailableForConsumption\":0,\"PurchaseCount\":0,\"CreatorHasVerifiedBadge\":false,\"Name\":\"Orange Space Kitty Helm\",\"LowestResalePrice\":0,\"Description\":\"kitty!!! more stuff: https://www.roblox.com/catalog?Category=1&CreatorName=-pastel%20ugc-&salesTypeFilter=1\",\"LowestPrice\":85,\"CreatorName\":\"-Pastel UGC-\",\"CreatorType\":\"Group\"}]")) do
	table.insert(items, v)
end

local HttpService6 = game:GetService("HttpService")

for _, v in pairs(HttpService6:JSONDecode("[{\"TotalQuantity\":0,\"CreatorTargetId\":1157409,\"Price\":140,\"AssetType\":\"BackAccessory\",\"ProductId\":7223676336566930,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"ShopAndAllExperiences\",\"FavoriteCount\":10,\"ItemType\":\"Asset\",\"HasResellers\":false,\"Id\":118270719136590,\"CollectibleItemId\":\"b55158fb-452e-4113-8a80-de3bfe9774ba\",\"UnitsAvailableForConsumption\":0,\"PurchaseCount\":0,\"CreatorHasVerifiedBadge\":true,\"Name\":\"black vampire coffin backpack\",\"LowestResalePrice\":0,\"Description\":\"vampires need backpacks too\",\"LowestPrice\":140,\"CreatorName\":\"WhoseTrade\",\"CreatorType\":\"User\"},{\"TotalQuantity\":0,\"CreatorTargetId\":34863269,\"Price\":65,\"AssetType\":\"JacketAccessory\",\"ProductId\":671450862422448,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"ShopAndAllExperiences\",\"FavoriteCount\":2,\"ItemType\":\"Asset\",\"HasResellers\":false,\"Id\":84135179104907,\"CollectibleItemId\":\"49529c33-6687-461f-a06e-b983ae4e5ca4\",\"UnitsAvailableForConsumption\":0,\"PurchaseCount\":0,\"CreatorHasVerifiedBadge\":false,\"Name\":\"arm bandages\",\"LowestResalePrice\":0,\"Description\":\"these bandages will protect you\",\"LowestPrice\":65,\"CreatorName\":\"WHOSECORE\",\"CreatorType\":\"Group\"},{\"TotalQuantity\":0,\"CreatorTargetId\":1157409,\"Price\":55,\"AssetType\":\"ShoulderAccessory\",\"ProductId\":1513158029895734,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"ShopAndAllExperiences\",\"FavoriteCount\":19,\"ItemType\":\"Asset\",\"HasResellers\":false,\"Id\":103991380891095,\"CollectibleItemId\":\"0e498800-1385-4e2f-af16-f4a5b374515b\",\"UnitsAvailableForConsumption\":0,\"PurchaseCount\":0,\"CreatorHasVerifiedBadge\":true,\"Name\":\"halloween chainsaw\",\"LowestResalePrice\":0,\"Description\":\"a scary chainsaw\",\"LowestPrice\":55,\"CreatorName\":\"WhoseTrade\",\"CreatorType\":\"User\"}]")) do
	table.insert(items, v)
end

local catalogSearchParams = CatalogSearchParams.new()

for _, subcategory in pairs(CatalogCategories.Halloween.Subcategories) do
	if subcategory.DisplayName ~= "All" then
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
	StartLayoutOrder = 1
}