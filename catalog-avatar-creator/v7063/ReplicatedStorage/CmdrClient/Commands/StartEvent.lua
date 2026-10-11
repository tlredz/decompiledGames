return {
	Name = "startEvent",
	Aliases = { "start" },
	Description = "Starts an event across all servers.",
	Group = "Admin",
	Args = {
		{ Type = "event", Name = "event", Description = "The event to start" },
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