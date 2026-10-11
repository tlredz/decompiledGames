return {
	Name = "hatchall",
	Description = "Skip growth and open all planted eggs for one player in this server.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "player",
			Name = "player",
			Description = "Player whose planted eggs to hatch (me works)."
		}
	}
}