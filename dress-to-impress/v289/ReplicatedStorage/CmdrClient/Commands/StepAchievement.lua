return {
	Name = "stepachievement",
	Aliases = {},
	Description = "Progresses all statistic requirements for a player.",
	Group = "Management",
	Args = {
		{
			Type = "players",
			Name = "Players",
			Description = "The players to step achievements for."
		},
		{
			Type = "number",
			Name = "Increment",
			Description = "The amount to increment all requirements by."
		}
	}
}