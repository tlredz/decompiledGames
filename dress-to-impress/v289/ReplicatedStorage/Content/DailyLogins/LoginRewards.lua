local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local Reward = require(Content.Reward)
return {
	{
		LoginXP_Needed = 4,
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "DL DTI Bag" }) }
	},
	{
		LoginXP_Needed = 8,
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "DL Midnight Muse Shoes" }) }
	},
	{
		LoginXP_Needed = 12,
		Rewards = { Reward.new({
				Type = Reward.Type.Item,
				ItemName = "DL Nocturnal Gala Corsage"
			}) }
	},
	{
		LoginXP_Needed = 16,
		Rewards = { Reward.new({
				Type = Reward.Type.Item,
				ItemName = "DL Cyber Bodysuit Bottoms"
			}) }
	},
	{
		LoginXP_Needed = 20,
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "DL Buckle Glam Dress" }) }
	},
	{
		LoginXP_Needed = 24,
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "DL Midnight Muse Scarf" }) }
	},
	{
		LoginXP_Needed = 28,
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "DL Golden Bloom Nails" }) }
	},
	{
		LoginXP_Needed = 32,
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "DL Cyber Bodysuit" }) }
	},
	{
		LoginXP_Needed = 36,
		Rewards = { Reward.new({
				Type = Reward.Type.Item,
				ItemName = "DL Midnight Muse Headband"
			}) }
	},
	{
		LoginXP_Needed = 40,
		Rewards = { Reward.new({
				Type = Reward.Type.Item,
				ItemName = "DL Nocturnal Gala Necklace"
			}) }
	},
	{
		LoginXP_Needed = 44,
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "DL Buckle Glam Boots" }) }
	},
	{
		LoginXP_Needed = 48,
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "DL Midnight Muse Dress" }) }
	},
	{
		LoginXP_Needed = 52,
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "DL Long Wavy Hair" }) }
	},
	{
		LoginXP_Needed = 56,
		Rewards = { Reward.new({ Type = Reward.Type.Item, ItemName = "DL Nocturnal Gala Dress" }) }
	}
}