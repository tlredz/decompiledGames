return {
	Name = "givecash",
	Description = "Add Cash to a player's saved balance.",
	Group = "GameAdmin",
	Args = {
		{ Type = "player", Name = "player", Description = "Player receiving the Cash (me works)." },
		{
			Type = "cashAmount",
			Name = "amount",
			Description = "Cash to add; scientific notation works (3.2e16 = 32Qa)."
		}
	}
}