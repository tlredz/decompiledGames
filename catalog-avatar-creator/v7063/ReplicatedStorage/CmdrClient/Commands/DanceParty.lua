return {
	Name = "danceParty",
	Aliases = { "dance", "dp" },
	Description = "Used to start the DanceParty event with a custom soundId.",
	Group = "Admin",
	Args = {
		{ Type = "number", Name = "soundId", Description = "The soundId to play", Optional = true },
		{
			Type = "boolean",
			Name = "allServers",
			Description = "Whether to start the event on all servers or just this one",
			Default = true
		},
		{
			Type = "number",
			Name = "duration",
			Description = "The duration of the event",
			Default = 60
		}
	}
}