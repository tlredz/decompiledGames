return {
	Name = "announce",
	Aliases = {},
	Description = "Announces a message to all running servers.",
	Group = "Management",
	Args = {
		{ Type = "string", Name = "Message", Description = "The message to send to all servers." },
		{
			Type = "string",
			Name = "Speaker",
			Description = "The name of the speaker to display.",
			Default = ""
		}
	}
}