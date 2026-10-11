return {
	Name = "abuse-digfrenzy",
	Description = "While live, smash the hammer, fly above the mine and grant 5x mining damage plus four nearby block hits. Rare event eggs also spawn 15x faster.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "integer",
			Name = "seconds",
			Description = "Dig Frenzy duration, 1–3600 seconds (default 600).",
			Default = 600
		}
	}
}