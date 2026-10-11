local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GiveawayRewardConfiguration = require(ReplicatedStorage.Content.GiveawayRewardConfiguration)
return function(registry)
	registry:RegisterType(
		"giveawayRewardType",
		registry.Cmdr.Util.MakeEnumType("Giveaway reward type", GiveawayRewardConfiguration.RewardTypes)
	)
	registry:RegisterType("dlc", registry.Cmdr.Util.MakeEnumType("DLC", GiveawayRewardConfiguration.GetDLCNames()))
end