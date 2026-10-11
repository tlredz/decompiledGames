return {
	Name = "givedevslot",
	Aliases = {},
	Description = "Gives specified player(s) a Dev Slot.",
	Group = "Programmer",
	Args = {
		{
			Type = "players",
			Name = "Player",
			Description = "The players to grant all of the items to."
		},
		{ Type = "devSlot", Name = "DevSlot", Description = "Type of slot to give the player." }
	}
}