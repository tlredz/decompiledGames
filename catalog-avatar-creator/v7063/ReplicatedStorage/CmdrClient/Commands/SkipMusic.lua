return {
	Name = "skipMusic",
	Aliases = { "sm" },
	Description = "Skips to the next song in the queue if there is one.",
	Group = "Admin",
	Args = {
		{ Type = "number", Name = "count", Description = "Number of songs to skip", Default = 1 }
	}
}