return {
	Name = "globalShout",
	Aliases = { "gs" },
	Description = "Display a message across all servers.",
	Group = "Admin",
	Args = {
		{ Type = "string", Name = "message", Description = "The message to send" },
		{
			Type = "number",
			Name = "duration",
			Description = "The duration of the message",
			Default = 10
		}
	}
}