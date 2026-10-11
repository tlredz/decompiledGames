return {
	Name = "giveegg",
	Description = "Give an egg stack to a player's inventory.",
	Group = "GameAdmin",
	Args = {
		{ Type = "player", Name = "player", Description = "Player receiving the eggs." },
		{ Type = "eggType", Name = "egg", Description = "Egg type; use Tab for suggestions." },
		{
			Type = "grantAmount",
			Name = "amount",
			Description = "Number of eggs to give.",
			Default = 1
		}
	}
}