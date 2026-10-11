require("./Types")
local v = {
	{ Key = "A-Z", Label = "Alphabetical (A-Z)" },
	{ Key = "Favorited", Label = "Favorited" },
	{ Key = "Newest to Oldest", Label = "Newest to Oldest" },
	{ Key = "Not In Any Folders", Label = "Not In Any Folders" },
	{ Key = "Oldest to Newest", Label = "Oldest to Newest" },
	{ Key = "Recently Updated", Label = "Recently Updated" },
	{ Key = "Z-A", Label = "Alphabetical (Z-A)" }
}
local v2 = {}

for _, v3 in ipairs(v) do
	v2[v3.Key] = v3
end

local v3 = {
	List = table.freeze(v),
	ByKey = table.freeze(v2),
	StartingOption = v2["Recently Updated"],
	IsValid = function(p: string)
		return v2[p] ~= nil
	end
}
return table.freeze(v3)