return {
	Name = "AddFlag",
	Aliases = {},
	Description = "Add Flag to a specific Player's data",
	Group = "Programmer",
	Args = {
		{
			Type = "integers",
			Name = "Player ID",
			Description = "The player ID(s) to give the Flag."
		},
		{ Type = "updateFlag", Name = "Flag Name", Description = "The name of the Flag." }
	}
}