return {
	Name = "joinplayer",
	Aliases = {},
	Description = "Joins a player from their user id, if they are in a server.",
	Group = "Moderator",
	Args = {
		{
			Type = "number",
			Name = "User Id",
			Description = "The user id of the player whose server to join."
		}
	}
}