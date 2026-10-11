return {
	Name = "watchnew",
	Group = "GameAdmin",
	Description = "Live spectate first-time players: next, list, stop, or a listed user ID/name. Exact OS is unavailable.",
	Args = {
		{
			Type = "watchInput",
			Name = "input",
			Description = "Primary input, not OS. Keyboard includes mouse.",
			Default = "any"
		},
		{
			Type = "string",
			Name = "target",
			Description = "next, list, stop, or user ID/name from the list.",
			Default = "next"
		},
		{
			Type = "string",
			Name = "os",
			Description = "Only any is supported; Roblox does not expose exact OS.",
			Default = "any"
		}
	}
}