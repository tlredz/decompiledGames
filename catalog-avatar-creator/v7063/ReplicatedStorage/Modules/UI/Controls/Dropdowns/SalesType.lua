require("./Types")
local v = {
	{ Key = "All", Label = "All" },
	{ Key = "Collectibles", Label = "Collectibles" },
	{ Key = "Premium", Label = "Premium" }
}
local v2 = {}

for _, v3 in ipairs(v) do
	v2[v3.Key] = v3
end

local v3 = {
	List = table.freeze(v),
	ByKey = table.freeze(v2),
	StartingOption = v2.All,
	IsValid = function(p: string)
		return v2[p] ~= nil
	end
}
return table.freeze(v3)