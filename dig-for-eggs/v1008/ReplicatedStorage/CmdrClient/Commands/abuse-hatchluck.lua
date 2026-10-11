return {
	Name = "abuse-hatchluck",
	Description = "While live, give everyone 2x hatch luck for a limited time across all servers.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "integer",
			Name = "seconds",
			Description = "2x hatch luck duration, 1–3600 seconds (default 300).",
			Default = 300
		}
	}
}