return {
	Name = "announce",
	Aliases = { "m" },
	Description = "Show a five-second announcement in the stack and post in chat across all servers, whether live or not.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "string",
			Name = "Text",
			Description = "The announcement text (up to 120 characters)."
		}
	}
}