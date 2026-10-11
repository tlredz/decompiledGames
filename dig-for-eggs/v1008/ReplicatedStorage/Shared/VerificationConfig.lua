local v = {
	RemoteName = "VerificationRewards",
	Icon = "rbxassetid://119288033722575",
	Order = { "community", "instagram", "discord" },
	Rewards = {
		community = {
			Name = "Roblox Community",
			Reward = "+10% Cash",
			Attribute = "VerifiedCash",
			Tone = "Green",
			Prompt = "Like the game and join our Roblox community",
			IconText = "👍"
		},
		instagram = {
			Name = "Instagram",
			Reward = "+10% Training Gains",
			Attribute = "VerifiedDigPower",
			Tone = "Blue",
			Prompt = "Follow @Myron_RDS on Instagram to claim",
			Icon = "rbxassetid://122720846346598"
		},
		discord = {
			Name = "Discord",
			Reward = "+10% Hatch Luck",
			Attribute = "VerifiedHatchLuck",
			Tone = "Purple",
			Prompt = "Join our Discord through the link on the game's page",
			Icon = "rbxassetid://116750680639656"
		}
	}
}

for _, list in v.Rewards do
	table.freeze(list)
end

table.freeze(v.Order)
table.freeze(v.Rewards)
return table.freeze(v)