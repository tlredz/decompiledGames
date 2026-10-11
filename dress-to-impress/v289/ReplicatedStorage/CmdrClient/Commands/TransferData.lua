return {
	Name = "transferdata",
	Aliases = {},
	Description = "Transfers a player's data to another account.",
	Group = "Management",
	Args = {
		{
			Type = "integer",
			Name = "User Id From",
			Description = "The user id of the player whose data to take from."
		},
		{
			Type = "integer",
			Name = "User Id To",
			Description = "The user id of the player to transfer data to."
		}
	}
}