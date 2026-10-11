require("./Types")
local v = {
	{ Key = "All Time", Label = "All Time" },
	{ Key = "Monthly", Label = "Monthly" },
	{ Key = "Weekly", Label = "Weekly" }
}
local v2 = {}

for _, v3 in ipairs(v) do
	v2[v3.Key] = v3
end

local v3 = {
	List = table.freeze(v),
	ByKey = table.freeze(v2),
	StartingOption = v2.Weekly,
	IsValid = function(p: string)
		return v2[p] ~= nil
	end
}
return table.freeze(v3)