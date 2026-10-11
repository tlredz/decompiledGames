require("./Types")
local v = {
	{ Key = "Bevelled", Label = "Bevelled" },
	{ Key = "Square", Label = "Square" },
	{ Key = "Circle", Label = "Circle" },
	{ Key = "None", Label = "None" }
}
local v2 = {}

for _, v3 in ipairs(v) do
	v2[v3.Key] = v3
end

local v3 = {
	List = table.freeze(v),
	ByKey = table.freeze(v2),
	IsValid = function(p: string)
		return v2[p] ~= nil
	end
}
return table.freeze(v3)