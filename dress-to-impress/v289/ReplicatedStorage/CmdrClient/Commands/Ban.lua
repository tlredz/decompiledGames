return {
	Name = "ban",
	Aliases = {},
	Description = "Bans specified player(s) from the experience.",
	Group = "Moderator",
	Args = {
		{
			Type = "integers",
			Name = "Player ID",
			Description = "The player ID(s) to ban from the experience."
		},
		{ Type = "string", Name = "Reason", Description = "The reason for the ban." },
		{
			Type = "duration",
			Name = "Duration",
			Description = "The duration of the ban.",
			Default = -1
		}
	}
}