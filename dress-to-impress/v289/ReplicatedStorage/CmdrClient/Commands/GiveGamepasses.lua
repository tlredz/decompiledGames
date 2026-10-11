return {
	Name = "givegamepasses",
	Aliases = {},
	Description = "Gives specified player(s) user ID(s) a specified gamepass.",
	Group = "Management",
	Args = {
		{
			Type = "integers",
			Name = "Player ID(s)",
			Description = "The player ID(s) to grant the statistic to."
		},
		{
			Type = "gamepasses",
			Name = "Gamepass",
			Description = "The gamepasses to give the player(s)."
		}
	}
}