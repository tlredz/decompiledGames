local CatalogCategories = require(game.ReplicatedStorage.Data.CatalogCategories)
local HttpService = game:GetService("HttpService")
local items = {}

for _, v in pairs(HttpService:JSONDecode("[{\"Description\":\"White faceless mask with a gradient blush!\\n\\nfind more colors here: https://www.roblox.com/catalog?Keyword=faceless%20blush&Category=1&CreatorName=-pastels-&salesTypeFilter=1&IncludeNotForSale\",\"Genres\":[\"All\"],\"Price\":15,\"AssetType\":\"FaceAccessory\",\"ProductId\":1579820092,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"NotApplicable\",\"ItemType\":\"Asset\",\"Id\":14054018030,\"PurchaseCount\":1,\"Name\":\"Light Skin Faceless Blush Face Mask\",\"CreatorHasVerifiedBadge\":false,\"CreatorTargetId\":6312451,\"CreatorName\":\"-pastels-\",\"CreatorType\":\"Group\"},{\"Description\":\"Thin black round glasses!\\n\\nFind more colors here: https://www.roblox.com/catalog?Keyword=round&Category=1&CreatorName=-pastels-&salesTypeFilter=1\\n\\nJoin my group here!!: https://www.roblox.com/groups/6312451/pastels\",\"Genres\":[\"All\"],\"Price\":20,\"AssetType\":\"FaceAccessory\",\"ProductId\":1579719882,\"ItemRestrictions\":[],\"ItemStatus\":[],\"SaleLocationType\":\"NotApplicable\",\"ItemType\":\"Asset\",\"Id\":14047952878,\"PurchaseCount\":1,\"Name\":\"Black Round Glasses\",\"CreatorHasVerifiedBadge\":false,\"CreatorTargetId\":6312451,\"CreatorName\":\"-pastels-\",\"CreatorType\":\"Group\"}]")) do
	table.insert(items, v)
end

local HttpService2 = game:GetService("HttpService")

for _, v in pairs(HttpService2:JSONDecode("[{\"SaleLocationType\":\"NotApplicable\",\"Description\":\"𝘾𝙝𝙧𝙞𝙨𝙩𝙤𝙛𝙡𝙚 𝘾𝙧𝙤𝙬𝙣 ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬ The crown represents royalty, honesty and virtue. A wink to Christofle famous clients such as King Louis-Philippe or Empress Eugénie. This elegant accessory is perfect for anyone who wants to add a touch of royalty to their wardrobe. It can also be worn as a statement piece with a more casual outfit to add a touch of glamour and sophistication. ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬  𝙅𝙤𝙞𝙣 𝙩𝙝𝙚 𝙤𝙛𝙛𝙞𝙘𝙞𝙖𝙡 𝘾𝙝𝙧𝙞𝙨𝙩𝙤𝙛𝙡𝙚 𝙜𝙧𝙤𝙪𝙥 𝙝𝙚𝙧𝙚! https://www.roblox.com/groups/32528261/Christofle#!/about ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬ Designed by Prince & Christofle\",\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Id\":13701717230,\"Price\":80,\"AssetType\":\"Hat\",\"CreatorHasVerifiedBadge\":true,\"CreatorTargetId\":16898640,\"Name\":\"Golden Crown of Royalty\",\"ProductId\":1556248886,\"ItemRestrictions\":[],\"ItemStatus\":[],\"CreatorName\":\"Prince Accessories\",\"CreatorType\":\"Group\"},{\"SaleLocationType\":\"NotApplicable\",\"Description\":\"𝘾𝙝𝙧𝙞𝙨𝙩𝙤𝙛𝙡𝙚 𝘾𝙃𝙍𝙄-𝘾𝙃𝙍𝙄 𝙨𝙝𝙤𝙪𝙡𝙙𝙚𝙧 𝙗𝙖𝙜 ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬ The Chri Chri handbag is a must-have in your wardrobe for a fun, trendy look loaded with symbols. ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬ 𝙅𝙤𝙞𝙣 𝙩𝙝𝙚 𝙤𝙛𝙛𝙞𝙘𝙞𝙖𝙡 𝘾𝙝𝙧𝙞𝙨𝙩𝙤𝙛𝙡𝙚 𝙜𝙧𝙤𝙪𝙥 𝙝𝙚𝙧𝙚! https://www.roblox.com/groups/32528261/Christofle#!/about ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬ Designed by Prince & Christofle\",\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Id\":13702056167,\"Price\":15,\"AssetType\":\"ShoulderAccessory\",\"CreatorHasVerifiedBadge\":true,\"CreatorTargetId\":16898640,\"Name\":\"Christofle Chri Chri Handbag\",\"ProductId\":1556251391,\"ItemRestrictions\":[],\"ItemStatus\":[],\"CreatorName\":\"Prince Accessories\",\"CreatorType\":\"Group\"},{\"SaleLocationType\":\"NotApplicable\",\"Description\":\"𝘾𝙝𝙧𝙞𝙨𝙩𝙤𝙛𝙡𝙚 𝘾𝙧𝙤𝙬𝙣 ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬ The crown represents royalty, honesty and virtue. A wink to Christofle famous clients such as King Louis-Philippe or Empress Eugénie. This elegant accessory is perfect for anyone who wants to add a touch of royalty to their wardrobe. It can also be worn as a statement piece with a more casual outfit to add a touch of glamour and sophistication. ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬  𝙅𝙤𝙞𝙣 𝙩𝙝𝙚 𝙤𝙛𝙛𝙞𝙘𝙞𝙖𝙡 𝘾𝙝𝙧𝙞𝙨𝙩𝙤𝙛𝙡𝙚 𝙜𝙧𝙤𝙪𝙥 𝙝𝙚𝙧𝙚! https://www.roblox.com/groups/32528261/Christofle#!/about ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬ Designed by Prince & Christofle\",\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Id\":13701736146,\"Price\":80,\"AssetType\":\"Hat\",\"CreatorHasVerifiedBadge\":true,\"CreatorTargetId\":16898640,\"Name\":\"Silver Crown of Royalty\",\"ProductId\":1556248873,\"ItemRestrictions\":[],\"ItemStatus\":[],\"CreatorName\":\"Prince Accessories\",\"CreatorType\":\"Group\"},{\"SaleLocationType\":\"NotApplicable\",\"Description\":\"𝘾𝙝𝙧𝙞𝙨𝙩𝙤𝙛𝙡𝙚 𝙈𝙤𝙤𝙙 𝙜𝙡𝙖𝙨𝙨𝙚𝙨 ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬ The perfect sunglasses to complete your look! The pure and iconic oval shape of the Mood, reinterpreted on various metallic colors. Taking a classis design and merging it with a timeless metal is what creates an iconic fashion piece. ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬ 𝙅𝙤𝙞𝙣 𝙩𝙝𝙚 𝙤𝙛𝙛𝙞𝙘𝙞𝙖𝙡 𝘾𝙝𝙧𝙞𝙨𝙩𝙤𝙛𝙡𝙚 𝙜𝙧𝙤𝙪𝙥 𝙝𝙚𝙧𝙚! https://www.roblox.com/groups/32528261/Christofle#!/about ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬ Designed by Prince & Christofle\",\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Id\":13701798165,\"Price\":15,\"AssetType\":\"FaceAccessory\",\"CreatorHasVerifiedBadge\":true,\"CreatorTargetId\":16898640,\"Name\":\"Luxury Black Shades\",\"ProductId\":1556249342,\"ItemRestrictions\":[],\"ItemStatus\":[],\"CreatorName\":\"Prince Accessories\",\"CreatorType\":\"Group\"}]")) do
	table.insert(items, v)
end

local HttpService3 = game:GetService("HttpService")

for _, v in pairs(HttpService3:JSONDecode("[{\"Description\":\"Cute aesthetic preppy y2k white and golden bag!\\n\\nMade by Prince Accessories\\n🔴 More colors: https://www.roblox.com/catalog?Category=11&Subcategory=24&CreatorName=Prince%20Accessories&CreatorType=Group&salesTypeFilter=1\",\"CreatorHasVerifiedBadge\":false,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Id\":12346686926,\"Price\":22,\"AssetType\":\"FrontAccessory\",\"PurchaseCount\":4414,\"CreatorTargetId\":4046112,\"Name\":\"Beige Strapped Bag\",\"ProductId\":1369712040,\"ItemRestrictions\":[],\"ItemStatus\":[],\"CreatorName\":\"Muneeb3D\",\"CreatorType\":\"Group\"},{\"Description\":\"Designed by Prince Accessories\\n\\n🔴 More colors: https://www.roblox.com/catalog?Category=11&Subcategory=23&CreatorName=Prince%20Accessories&CreatorType=Group&salesTypeFilter=1\",\"CreatorHasVerifiedBadge\":false,\"ItemType\":\"Asset\",\"Genres\":[\"All\"],\"Id\":12663072734,\"Price\":15,\"AssetType\":\"ShoulderAccessory\",\"PurchaseCount\":152,\"CreatorTargetId\":4046112,\"Name\":\"Black and Gold Purse\",\"ProductId\":1386783460,\"ItemRestrictions\":[],\"ItemStatus\":[],\"CreatorName\":\"Muneeb3D\",\"CreatorType\":\"Group\"}]")) do
	table.insert(items, v)
end

local catalogSearchParams = CatalogSearchParams.new()

for _, subcategory in pairs(CatalogCategories.Accessories.Subcategories) do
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
	StartLayoutOrder = 11
}