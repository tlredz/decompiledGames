return {
	Name = "stopEvent",
	Aliases = { "stop" },
	Description = "Stops an event on all servers.",
	Group = "Admin",
	Args = {
		{ Type = "event", Name = "event", Description = "The event to stop" }
	}
}