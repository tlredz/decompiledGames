require("./Types")
local v = {
	{ Key = "AllTime", Label = "All Time" },
	{ Key = "PastMonth", Label = "Past Month" },
	{ Key = "PastWeek", Label = "Past Week" },
	{ Key = "Past3Days", Label = "Past 3 Days" },
	{ Key = "PastDay", Label = "Past Day" },
	{ Key = "Past12Hours", Label = "Past 12 Hours" }
}
local v2 = {}

for _, v3 in ipairs(v) do
	v2[v3.Key] = v3
end

local v3 = {
	List = table.freeze(v),
	ByKey = table.freeze(v2),
	StartingOption = v2.AllTime,
	IsValid = function(p: string)
		return v2[p] ~= nil
	end
}
return table.freeze(v3)