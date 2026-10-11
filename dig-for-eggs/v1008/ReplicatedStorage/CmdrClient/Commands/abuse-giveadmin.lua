return {
	Name = "abuse-giveadmin",
	Description = "While live, reset every server's mine and run Dig for Admin. The deepest miner wins one global event choice.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "integer",
			Name = "seconds",
			Description = "Contest duration, 30–3600 seconds (default 300).",
			Default = 300
		}
	}
}