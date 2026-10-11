return {
	Name = "giveitems",
	Aliases = {},
	Description = "Gives specified player(s) a set of items by username or user ID.",
	Group = "Management",
	Args = {
		{
			Type = "userIdentifiers",
			Name = "Username(s) or User ID(s)",
			Description = "The username(s) or user ID(s) to grant the items to."
		},
		{ Type = "items", Name = "Items", Description = "A list of items to give the player." }
	}
}