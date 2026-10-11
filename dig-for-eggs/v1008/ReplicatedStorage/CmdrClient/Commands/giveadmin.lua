return {
	Name = "giveadmin",
	Description = "While live, give any Roblox username one global event choice, just like winning Collect for Admin.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "string",
			Name = "username",
			Description = "Exact Roblox username (with or without @), in any server or offline."
		}
	}
}