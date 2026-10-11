local v = game.ReplicatedStorage.Events.GetConfig:InvokeServer("community_outfits_config")
local categoryMappings = v and v.CategoryMappings or { Unknown = "Unknown" }

for k, categoryMapping in pairs(categoryMappings) do
	print("com_outfits_exp_grp:", k, categoryMapping)
end