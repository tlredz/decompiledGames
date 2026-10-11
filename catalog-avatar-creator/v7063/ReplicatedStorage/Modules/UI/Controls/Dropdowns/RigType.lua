require("./Types")
local v = {
	{ Key = "R6 & R15", Label = "R6 & R15" },
	{ Key = "R6", Label = "R6" },
	{ Key = "R15", Label = "R15" }
}
local v2 = {}

for _, v3 in ipairs(v) do
	v2[v3.Key] = v3
end

local v3 = {
	List = table.freeze(v),
	ByKey = table.freeze(v2),
	StartingOption = v2["R6 & R15"],
	IsValid = function(p: string)
		return v2[p] ~= nil
	end
}
return table.freeze(v3)