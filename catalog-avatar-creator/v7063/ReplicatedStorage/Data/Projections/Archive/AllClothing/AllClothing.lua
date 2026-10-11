local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local HttpService = game:GetService("HttpService")
local items = {}

for _, v in pairs(HttpService:JSONDecode("[{\"FavoriteCount\":1845,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Description\":\"ʚ matching shorts:\\nhttps://www.roblox.com/catalog/6731731137/baby-blue-shorts\\n\\nʚ join the group for more clothes:\\nhttps://www.roblox.com/groups/8945837/aneuric#!/store\\n\\nʚ made by aneuric\",\"Id\":6731696135,\"CreatorTargetId\":8945837,\"AssetType\":\"Shirt\",\"Price\":10,\"Name\":\"baby blue top ♡\",\"ItemRestrictions\":[],\"ProductId\":1167671518,\"ItemStatus\":[],\"CreatorName\":\"Nightly Apparel\",\"CreatorType\":\"Group\"},{\"FavoriteCount\":3695,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Description\":\"ʚ matching top:\\nhttps://www.roblox.com/catalog/6731696135/baby-blue-top\\n\\nʚ join the group for more clothes:\\nhttps://www.roblox.com/groups/8945837/aneuric#!/store\\n\\nʚ made by aneuric\",\"Id\":6731731137,\"CreatorTargetId\":8945837,\"AssetType\":\"Pants\",\"Price\":10,\"Name\":\"baby blue shorts ♡\",\"ItemRestrictions\":[],\"ProductId\":1167673857,\"ItemStatus\":[],\"CreatorName\":\"Nightly Apparel\",\"CreatorType\":\"Group\"},{\"FavoriteCount\":2382,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Description\":\"Thanks for purchasing :3\",\"Id\":7153722654,\"CreatorTargetId\":6312451,\"AssetType\":\"Shirt\",\"Price\":5,\"Name\":\"Black Vest with Gray Undershirt and Gloves\",\"ItemRestrictions\":[],\"ProductId\":1192396114,\"ItemStatus\":[],\"CreatorName\":\"-pastels-\",\"CreatorType\":\"Group\"},{\"FavoriteCount\":597,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Description\":\"thanks for purchasing :3\",\"Id\":7151398874,\"CreatorTargetId\":6312451,\"AssetType\":\"Pants\",\"Price\":5,\"Name\":\"Vintage Jeans w Black Belt\",\"ItemRestrictions\":[],\"ProductId\":1192293773,\"ItemStatus\":[],\"CreatorName\":\"-pastels-\",\"CreatorType\":\"Group\"},{\"FavoriteCount\":1092,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Description\":\"ʚ matching pants:\\nhttps://www.roblox.com/catalog/6736834862/ice-valk-pants\\n\\nʚ other versions:\\nhttps://www.roblox.com/catalog/6722417074/off-white-valk-shirt\\nhttps://www.roblox.com/catalog/6722651172/off-white-violet-valk-shirt\\n\\nʚ join the group for more clothes:\\nhttps://www.roblox.com/groups/8945837/aneuric#!/store\\n\\nʚ made by Kaliodus\",\"Id\":6736818379,\"CreatorTargetId\":8945837,\"AssetType\":\"Shirt\",\"Price\":10,\"Name\":\"off white ice valk shirt ★\",\"ItemRestrictions\":[],\"ProductId\":1167960853,\"ItemStatus\":[],\"CreatorName\":\"Nightly Apparel\",\"CreatorType\":\"Group\"},{\"FavoriteCount\":740,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Description\":\"ʚ matching shirt:\\nhttps://www.roblox.com/catalog/6736818379/off-white-ice-valk-shirt\\n\\nʚ other versions:\\nhttps://www.roblox.com/catalog/6722649949/violet-valk-pants\\nhttps://www.roblox.com/catalog/6722415596/valk-pants\\n\\nʚ join the group for more clothes:\\nhttps://www.roblox.com/groups/8945837/aneuric#!/store\\n\\nʚ made by Kaliodus\",\"Id\":6736834862,\"CreatorTargetId\":8945837,\"AssetType\":\"Pants\",\"Price\":10,\"Name\":\"ice valk pants ★\",\"ItemRestrictions\":[],\"ProductId\":1167960832,\"ItemStatus\":[],\"CreatorName\":\"Nightly Apparel\",\"CreatorType\":\"Group\"}]")) do
	table.insert(items, v)
end

local HttpService2 = game:GetService("HttpService")

for _, v in pairs(HttpService2:JSONDecode("[{\"PurchaseCount\":0,\"Description\":\"Plain Soft White Shirt: www.roblox.com/catalog/11412606203/Plain-Soft-White-Shirt\",\"Genres\":[\"All\"],\"Id\":11412597471,\"CreatorHasVerifiedBadge\":true,\"ItemType\":\"Asset\",\"Price\":5,\"AssetType\":\"Shirt\",\"CreatorTargetId\":61648063,\"Name\":\"Plain Black Shirt\",\"ItemRestrictions\":[],\"ProductId\":1331555119,\"ItemStatus\":[],\"CreatorName\":\"MuneebParwazMP\",\"CreatorType\":\"User\"},{\"PurchaseCount\":0,\"Description\":\"Plain Black Shirt: www.roblox.com/catalog/11412597471/Plain-Black-Shirt\",\"Genres\":[\"All\"],\"Id\":11412606203,\"CreatorHasVerifiedBadge\":true,\"ItemType\":\"Asset\",\"Price\":5,\"AssetType\":\"Shirt\",\"CreatorTargetId\":61648063,\"Name\":\"Plain Soft White Shirt\",\"ItemRestrictions\":[],\"ProductId\":1331555166,\"ItemStatus\":[],\"CreatorName\":\"MuneebParwazMP\",\"CreatorType\":\"User\"},{\"Description\":\"🔴 More colors: https://www.roblox.com/catalog?Category=3&Subcategory=60&CreatorName=Prince%20Clothing&CreatorType=Group\\n\\nDesign by Prince Clothing\",\"Genres\":[\"TownAndCity\"],\"ItemType\":\"Asset\",\"CreatorHasVerifiedBadge\":false,\"Id\":11673832403,\"Price\":52,\"AssetType\":\"PantsAccessory\",\"CreatorTargetId\":2880423,\"Name\":\"✅ Cute white offset warmers winter snow Christmas\",\"ItemRestrictions\":[],\"ProductId\":1340848875,\"ItemStatus\":[],\"CreatorName\":\"Prince Clothing\",\"CreatorType\":\"Group\"},{\"Description\":\"🔴 More colors: https://www.roblox.com/catalog?Category=3&Subcategory=58&CreatorName=Prince%20Clothing&CreatorType=Group&SortType=3\\n\\nDesign by Prince Clothing\",\"Genres\":[\"TownAndCity\"],\"ItemType\":\"Asset\",\"CreatorHasVerifiedBadge\":false,\"Id\":11637908017,\"Price\":50,\"AssetType\":\"TShirtAccessory\",\"CreatorTargetId\":2880423,\"Name\":\"✅ Emo black white Christmas top w net sleeve\",\"ItemRestrictions\":[],\"ProductId\":1339621385,\"ItemStatus\":[],\"CreatorName\":\"Prince Clothing\",\"CreatorType\":\"Group\"},{\"Description\":\"🔴 More colors: https://www.roblox.com/catalog?Category=3&Subcategory=60&CreatorName=Prince%20Clothing&CreatorType=Group\\n\\nDesign by Prince Clothing\",\"Genres\":[\"TownAndCity\"],\"ItemType\":\"Asset\",\"CreatorHasVerifiedBadge\":false,\"Id\":11765555779,\"Price\":52,\"AssetType\":\"PantsAccessory\",\"CreatorTargetId\":2880423,\"Name\":\"✅ Emo black dual goth warmers winter Christmas\",\"ItemRestrictions\":[],\"ProductId\":1344215328,\"ItemStatus\":[],\"CreatorName\":\"Prince Clothing\",\"CreatorType\":\"Group\"},{\"Description\":\"🔴 𝑴𝑶𝑹𝑬 𝑪𝑶𝑳𝑶𝑹𝑺: https://www.roblox.com/catalog?Category=1&CreatorName=Prince%20Clothing&CreatorType=Group&salesTypeFilter=1\\n\\nDesign by Prince Clothing\",\"Genres\":[\"TownAndCity\"],\"ItemType\":\"Asset\",\"CreatorHasVerifiedBadge\":false,\"Id\":11317088196,\"Price\":62,\"AssetType\":\"TShirtAccessory\",\"CreatorTargetId\":2880423,\"Name\":\"✅ black\",\"ItemRestrictions\":[],\"ProductId\":1319201107,\"ItemStatus\":[],\"CreatorName\":\"Prince Clothing\",\"CreatorType\":\"Group\"}]")) do
	table.insert(items, v)
end

local catalogSearchParams = CatalogSearchParams.new()

for _, subcategory in pairs(CatalogCategories.Clothing.Subcategories) do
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
	StartLayoutOrder = 7
}