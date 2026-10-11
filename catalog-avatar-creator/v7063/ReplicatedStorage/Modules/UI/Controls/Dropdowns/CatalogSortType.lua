require("./Types")
local v = {
	{ Key = "Relevance", Label = "Relevance" },
	{ Key = "Bestselling", Label = "Bestselling" },
	{ Key = "MostFavorited", Label = "Most Favorited" },
	{ Key = "RecentlyCreated", Label = "Recently Published" },
	{ Key = "PriceLowToHigh", Label = "Price (Low to High)" },
	{ Key = "PriceHighToLow", Label = "Price (High to Low)" }
}
local v2 = {}

for _, v3 in ipairs(v) do
	v2[v3.Key] = v3
end

local v3 = {
	List = table.freeze(v),
	ByKey = table.freeze(v2),
	StartingOption = v2.Relevance,
	IsValid = function(p: string)
		return v2[p] ~= nil
	end
}
return table.freeze(v3)