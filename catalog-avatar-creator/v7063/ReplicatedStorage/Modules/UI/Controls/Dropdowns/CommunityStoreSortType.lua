require("./Types")
local v = {
	{ Key = "Recently Popular", Label = "Popular" },
	{ Key = "Most Visited", Label = "Most Visited" },
	{ Key = "Up & Coming", Label = "Up & Coming" },
	{ Key = "Recently Top Earning", Label = "Top Earning" },
	{ Key = "Top Rated", Label = "Top Rated" },
	{ Key = "Newest", Label = "Newest" },
	{ Key = "Favorited", Label = "Favorited" }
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