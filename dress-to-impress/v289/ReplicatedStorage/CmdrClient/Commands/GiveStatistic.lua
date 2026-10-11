return {
	Name = "givestatistic",
	Aliases = {},
	Description = "Gives specified player(s) user ID(s) a specified statistic.",
	Group = "Programmer",
	Args = {
		{
			Type = "integers",
			Name = "Player ID(s)",
			Description = "The player ID(s) to grant the statistic to."
		},
		{
			Type = "statistic",
			Name = "Statistic",
			Description = "The name of the statistic to give the player(s)."
		},
		{ Type = "number", Name = "Value", Description = "The value of the statistic." },
		{
			Type = "boolean",
			Name = "Increment",
			Description = "Whether or not to add onto their already existing statistic value.",
			Default = false
		}
	}
}