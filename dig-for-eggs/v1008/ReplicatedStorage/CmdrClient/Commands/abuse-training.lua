return {
	Name = "abuse-training",
	Description = "While live, lift everyone with hammer lightning, land them on their training bed and train 5x faster.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "integer",
			Name = "seconds",
			Description = "5x training rate duration, 1–3600 seconds (default 300).",
			Default = 300
		}
	}
}