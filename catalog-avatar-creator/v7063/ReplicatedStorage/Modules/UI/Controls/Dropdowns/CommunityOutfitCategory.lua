require("./Types")
local v = {
	{ Key = "Recently Popular", Label = "Popular" },
	{ Key = "Trending", Label = "Trending" },
	{ Key = "Most Popular", Label = "Most Worn" },
	{ Key = "Recent", Label = "Recent ⏰" },
	{ Key = "Favorited", Label = "Favorited ⭐" },
	{ Key = "Recently Published", Label = "Newest" },
	{ Key = "Oldest", Label = "Oldest" },
	{ Key = "Recommended", Label = "Recommended" },
	{ Key = "Price Highest to Lowest", Label = "Price (Highest to Lowest)" },
	{ Key = "Price Lowest to Highest", Label = "Price (Lowest to Highest)" }
}
local v2 = {}

for _, v3 in ipairs(v) do
	v2[v3.Key] = v3
end

local v3 = {
	List = table.freeze(v),
	ByKey = table.freeze(v2),
	StartingOption = v2["Recently Popular"],
	IsValid = function(p: string)
		return v2[p] ~= nil
	end
}
return table.freeze(v3)