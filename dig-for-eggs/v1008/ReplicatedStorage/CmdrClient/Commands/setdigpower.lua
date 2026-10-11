return {
	Name = "setdigpower",
	Description = "Set a player's saved Dig Power total exactly.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "player",
			Name = "player",
			Description = "Player whose Dig Power to set (me works)."
		},
		{
			Type = "powerAmount",
			Name = "amount",
			Description = "New total Dig Power; scientific notation works (1e18 = 1Qi)."
		}
	}
}