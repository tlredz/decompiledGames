return {
	Name = "eggtimer",
	Aliases = { "eggeventtimer" },
	Description = "Set one digsite egg event's remaining seconds for its next spawn only.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "integer",
			Name = "slot",
			Description = "Current row by rarity: 1 = top/lowest, 2 = middle, 3 = bottom/highest."
		},
		{
			Type = "integer",
			Name = "seconds",
			Description = "Whole seconds remaining; 0 makes this egg due now. Later spawns keep normal timers."
		}
	}
}