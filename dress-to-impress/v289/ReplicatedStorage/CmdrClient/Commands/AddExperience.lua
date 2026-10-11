return {
	Name = "addexperience",
	Aliases = {},
	Description = "Adds experience to a player for the current season.",
	Group = "Programmer",
	Args = {
		{ Type = "player", Name = "Player", Description = "The player to add experience to." },
		{
			Type = "number",
			Name = "Amount",
			Description = "How much experience to add to the player."
		}
	}
}