return {
	Name = "shoveltrace",
	Group = "GameAdmin",
	Description = "Temporary shovel-scroll reports: test, recent, or a saved report ID with an optional part number.",
	Args = {
		{
			Type = "string",
			Name = "report",
			Description = "test, recent (this server), or the report ID from a warning."
		},
		{
			Type = "integer",
			Name = "part",
			Description = "JSON part to copy; join parts in order without the header lines.",
			Default = 1
		}
	}
}