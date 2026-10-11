return {
	Name = "setplotlevel",
	Description = "Set and save a player's plot level (1–5) without charging Cash.",
	Group = "GameAdmin",
	Args = {
		{ Type = "player", Name = "player", Description = "Owner of the plot." },
		{ Type = "plotLevel", Name = "level", Description = "New plot level, from 1 to 5." }
	}
}