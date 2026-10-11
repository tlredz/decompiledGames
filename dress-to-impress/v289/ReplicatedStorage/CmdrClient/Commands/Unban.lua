return {
	Name = "unban",
	Aliases = {},
	Description = "Unbans specified player(s) from the experience.",
	Group = "Moderator",
	Args = {
		{
			Type = "integers",
			Name = "Player ID",
			Description = "The player ID(s) to unban from the experience."
		},
		{ Type = "string", Name = "Reason", Description = "The reason for the unban." }
	}
}