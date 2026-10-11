local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local HttpService = game:GetService("HttpService")
local jsonDecode = HttpService:JSONDecode("[{\"Description\":\"Matching Pants:\\nhttps://www.roblox.com/catalog/14950235090/Halloween-Pants\\n\\nJoin the group for more clothes ✨\\nhttps://www.roblox.com/groups/17387002/Kalis-Store\",\"CreatorTargetId\":17387002,\"Price\":7,\"AssetType\":\"Shirt\",\"ProductId\":1658635797,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"NotApplicable\",\"FavoriteCount\":0,\"ItemType\":\"Asset\",\"Id\":14950245233,\"PurchaseCount\":0,\"Name\":\"Halloween Shirt\",\"CreatorHasVerifiedBadge\":false,\"CreatorName\":\"Kali's Store\",\"CreatorType\":\"Group\"},{\"Description\":\"Matching Shirt:\\nhttps://www.roblox.com/catalog/14950245233/Halloween-Shirt\\n\\nJoin the group for more clothes ✨\\nhttps://www.roblox.com/groups/17387002/Kalis-Store\",\"CreatorTargetId\":17387002,\"Price\":7,\"AssetType\":\"Pants\",\"ProductId\":1658634173,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"NotApplicable\",\"FavoriteCount\":0,\"ItemType\":\"Asset\",\"Id\":14950235090,\"PurchaseCount\":0,\"Name\":\"Halloween Pants\",\"CreatorHasVerifiedBadge\":false,\"CreatorName\":\"Kali's Store\",\"CreatorType\":\"Group\"},{\"Description\":\"Join the group for more clothes ✨\\nhttps://www.roblox.com/groups/17387002/Kalis-Store\",\"CreatorTargetId\":17387002,\"Price\":7,\"AssetType\":\"Pants\",\"ProductId\":1658549267,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"NotApplicable\",\"FavoriteCount\":0,\"ItemType\":\"Asset\",\"Id\":14839941033,\"PurchaseCount\":0,\"Name\":\"Halloween\",\"CreatorHasVerifiedBadge\":false,\"CreatorName\":\"Kali's Store\",\"CreatorType\":\"Group\"},{\"Description\":\"Join the group for more clothes ✨\\nhttps://www.roblox.com/groups/17387002/Kalis-Store\",\"CreatorTargetId\":17387002,\"Price\":7,\"AssetType\":\"Shirt\",\"ProductId\":1658550286,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"NotApplicable\",\"FavoriteCount\":0,\"ItemType\":\"Asset\",\"Id\":14947972282,\"PurchaseCount\":0,\"Name\":\"Spooky Top\",\"CreatorHasVerifiedBadge\":false,\"CreatorName\":\"Kali's Store\",\"CreatorType\":\"Group\"}]")
local HttpService2 = game:GetService("HttpService")

for _, v in pairs(HttpService2:JSONDecode("[{\"Description\":\"ʚ join the group for more clothes:\\nhttps://www.roblox.com/groups/8945837/aneuric#!/store\\n\\nʚ made by Kaliodus\",\"CreatorTargetId\":8945837,\"Price\":7,\"AssetType\":\"Shirt\",\"ProductId\":1208843678,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"NotApplicable\",\"FavoriteCount\":280,\"ItemType\":\"Asset\",\"Id\":7610264261,\"PurchaseCount\":0,\"Name\":\"witch shirt ★\",\"CreatorHasVerifiedBadge\":false,\"CreatorName\":\"Nightly Apparel\",\"CreatorType\":\"Group\"},{\"Description\":\"ʚ join the group for more clothes:\\nhttps://www.roblox.com/groups/8945837/aneuric#!/store\\n\\nʚ made by Kaliodus\",\"CreatorTargetId\":8945837,\"Price\":7,\"AssetType\":\"Shirt\",\"ProductId\":1208842276,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"NotApplicable\",\"FavoriteCount\":24,\"ItemType\":\"Asset\",\"Id\":7610216421,\"PurchaseCount\":0,\"Name\":\"pumpkin bear shirt ★\",\"CreatorHasVerifiedBadge\":false,\"CreatorName\":\"Nightly Apparel\",\"CreatorType\":\"Group\"}]")) do
	table.insert(jsonDecode, v)
end

local catalogSearchParams = CatalogSearchParams.new()

for _, subcategory in pairs(CatalogCategories.Halloween.Subcategories) do
	if subcategory.DisplayName ~= "2D Clothing" then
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
	StartLayoutOrder = 7
}