return {
	Name = "abuse-cashwaves",
	Description = "While live, send three cash tsunamis; the final wave turns pets green and makes them pulse 5x faster.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "integer",
			Name = "seconds",
			Description = "5x pet pulse rate duration, 1–3600 seconds (default 300).",
			Default = 300
		}
	}
}