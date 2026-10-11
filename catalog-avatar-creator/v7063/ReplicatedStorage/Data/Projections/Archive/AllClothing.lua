local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local HttpService = game:GetService("HttpService")
local items = {}

for _, v in pairs(HttpService:JSONDecode("[{\"FavoriteCount\":1845,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Description\":\"ʚ matching shorts:\\nhttps://www.roblox.com/catalog/6731731137/baby-blue-shorts\\n\\nʚ join the group for more clothes:\\nhttps://www.roblox.com/groups/8945837/aneuric#!/store\\n\\nʚ made by aneuric\",\"Id\":6731696135,\"CreatorTargetId\":8945837,\"AssetType\":\"Shirt\",\"Price\":10,\"Name\":\"baby blue top ♡\",\"ItemRestrictions\":[],\"ProductId\":1167671518,\"ItemStatus\":[],\"CreatorName\":\"Nightly Apparel\",\"CreatorType\":\"Group\"},{\"FavoriteCount\":3695,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Description\":\"ʚ matching top:\\nhttps://www.roblox.com/catalog/6731696135/baby-blue-top\\n\\nʚ join the group for more clothes:\\nhttps://www.roblox.com/groups/8945837/aneuric#!/store\\n\\nʚ made by aneuric\",\"Id\":6731731137,\"CreatorTargetId\":8945837,\"AssetType\":\"Pants\",\"Price\":10,\"Name\":\"baby blue shorts ♡\",\"ItemRestrictions\":[],\"ProductId\":1167673857,\"ItemStatus\":[],\"CreatorName\":\"Nightly Apparel\",\"CreatorType\":\"Group\"},{\"FavoriteCount\":2382,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Description\":\"Thanks for purchasing :3\",\"Id\":7153722654,\"CreatorTargetId\":6312451,\"AssetType\":\"Shirt\",\"Price\":5,\"Name\":\"Black Vest with Gray Undershirt and Gloves\",\"ItemRestrictions\":[],\"ProductId\":1192396114,\"ItemStatus\":[],\"CreatorName\":\"-pastels-\",\"CreatorType\":\"Group\"},{\"FavoriteCount\":597,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Description\":\"thanks for purchasing :3\",\"Id\":7151398874,\"CreatorTargetId\":6312451,\"AssetType\":\"Pants\",\"Price\":5,\"Name\":\"Vintage Jeans w Black Belt\",\"ItemRestrictions\":[],\"ProductId\":1192293773,\"ItemStatus\":[],\"CreatorName\":\"-pastels-\",\"CreatorType\":\"Group\"},{\"FavoriteCount\":1092,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Description\":\"ʚ matching pants:\\nhttps://www.roblox.com/catalog/6736834862/ice-valk-pants\\n\\nʚ other versions:\\nhttps://www.roblox.com/catalog/6722417074/off-white-valk-shirt\\nhttps://www.roblox.com/catalog/6722651172/off-white-violet-valk-shirt\\n\\nʚ join the group for more clothes:\\nhttps://www.roblox.com/groups/8945837/aneuric#!/store\\n\\nʚ made by Kaliodus\",\"Id\":6736818379,\"CreatorTargetId\":8945837,\"AssetType\":\"Shirt\",\"Price\":10,\"Name\":\"off white ice valk shirt ★\",\"ItemRestrictions\":[],\"ProductId\":1167960853,\"ItemStatus\":[],\"CreatorName\":\"Nightly Apparel\",\"CreatorType\":\"Group\"},{\"FavoriteCount\":740,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Description\":\"ʚ matching shirt:\\nhttps://www.roblox.com/catalog/6736818379/off-white-ice-valk-shirt\\n\\nʚ other versions:\\nhttps://www.roblox.com/catalog/6722649949/violet-valk-pants\\nhttps://www.roblox.com/catalog/6722415596/valk-pants\\n\\nʚ join the group for more clothes:\\nhttps://www.roblox.com/groups/8945837/aneuric#!/store\\n\\nʚ made by Kaliodus\",\"Id\":6736834862,\"CreatorTargetId\":8945837,\"AssetType\":\"Pants\",\"Price\":10,\"Name\":\"ice valk pants ★\",\"ItemRestrictions\":[],\"ProductId\":1167960832,\"ItemStatus\":[],\"CreatorName\":\"Nightly Apparel\",\"CreatorType\":\"Group\"}]")) do
	table.insert(items, v)
end

for i = #items, 1, -1 do
	if items[i].Id == 6731696135 or items[i].Id == 6731731137 then
		table.remove(items, i)
	end
end

local HttpService2 = game:GetService("HttpService")

for _, v in pairs(HttpService2:JSONDecode("[{\"Description\":\"Plain Soft White Shirt: www.roblox.com/catalog/11412606203/Plain-Soft-White-Shirt\",\"Genres\":[\"All\"],\"Price\":5,\"AssetType\":\"Shirt\",\"ProductId\":1331555119,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"NotApplicable\",\"ItemType\":\"Asset\",\"Id\":15390106580,\"PurchaseCount\":57140,\"Name\":\"Plain Black Shirt\",\"CreatorHasVerifiedBadge\":true,\"CreatorTargetId\":61648063,\"CreatorName\":\"ItsMuneeeb\",\"CreatorType\":\"User\"},{\"Description\":\"Plain Black Shirt: www.roblox.com/catalog/15390106580/Plain-Black-Shirt\",\"Genres\":[\"All\"],\"Price\":5,\"AssetType\":\"Shirt\",\"ProductId\":1331555166,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"NotApplicable\",\"ItemType\":\"Asset\",\"Id\":11412606203,\"PurchaseCount\":17705,\"Name\":\"Plain Soft White Shirt\",\"CreatorHasVerifiedBadge\":true,\"CreatorTargetId\":61648063,\"CreatorName\":\"ItsMuneeeb\",\"CreatorType\":\"User\"}]")) do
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