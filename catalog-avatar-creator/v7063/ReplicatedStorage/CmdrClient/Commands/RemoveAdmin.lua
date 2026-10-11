return {
	Name = "removeAdmin",
	Aliases = { "ra" },
	Description = "Removes admin commands from a user.",
	Group = "Admin",
	Args = {
		{
			Type = "number",
			Name = "userId",
			Description = "The UserId of the player to remove admin from"
		}
	}
}