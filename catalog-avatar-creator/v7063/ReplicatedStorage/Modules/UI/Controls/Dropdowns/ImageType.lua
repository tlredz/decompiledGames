require("./Types")
local v = {
	{ Key = "Asset", Label = "Asset" },
	{ Key = "Avatar", Label = "Avatar" },
	{ Key = "AvatarHeadShot", Label = "AvatarHeadShot" },
	{ Key = "BadgeIcon", Label = "BadgeIcon" },
	{ Key = "BundleThumbnail", Label = "Bundle" },
	{ Key = "GameIcon", Label = "GameIcon" },
	{ Key = "GamePass", Label = "GamePass" },
	{ Key = "GroupIcon", Label = "GroupIcon" },
	{ Key = "Outfit", Label = "Outfit" }
}
local v2 = {}

for _, v3 in ipairs(v) do
	v2[v3.Key] = v3
end

local v3 = {
	List = table.freeze(v),
	ByKey = table.freeze(v2),
	StartingOption = v2.Asset,
	IsValid = function(p: string)
		return v2[p] ~= nil
	end
}
return table.freeze(v3)