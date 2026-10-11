return {
	Name = "giveAdmin",
	Aliases = { "ga" },
	Description = "Gives admin commands to a user temporarily.",
	Group = "Admin",
	Args = {
		{
			Type = "number",
			Name = "userId",
			Description = "The UserId of the player to give admin to"
		},
		{
			Type = "number",
			Name = "duration",
			Description = "How long they'll have admin commands",
			Default = 60
		}
	}
}