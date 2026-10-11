return {
	Name = "giveaway",
	Aliases = {},
	Description = "Grants a resource-limited giveaway reward to a user ID, including offline players.",
	Group = "Developer",
	Args = {
		{
			Type = "integer",
			Name = "UserId",
			Description = "The user ID receiving the giveaway reward."
		},
		{
			Type = "giveawayRewardType",
			Name = "RewardType",
			Description = "The giveaway reward to grant."
		},
		function(p)
			if (p.Arguments[2] and p.Arguments[2]:GetValue()) == "DLC" then
				return { Type = "dlc", Name = "DLC", Description = "The DLC item to grant." }
			end

			return nil
		end
	}
}