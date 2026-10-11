require("./Types")
local v = {
	{ Key = "InappropriateContent", Label = "Inappropriate content" },
	{ Key = "Harassment", Label = "Harassment / bullying" },
	{ Key = "Exploiting", Label = "Exploiting / cheating" },
	{ Key = "StolenOutfit", Label = "Stole / copied my outfit" },
	{ Key = "Scamming", Label = "Scamming" },
	{ Key = "Other", Label = "Other" }
}
local v2 = {}

for _, v3 in ipairs(v) do
	v2[v3.Key] = v3
end

local v3 = {
	List = table.freeze(v),
	ByKey = table.freeze(v2),
	StartingText = "Select Reason...",
	IsValid = function(p: string)
		return v2[p] ~= nil
	end
}
return table.freeze(v3)