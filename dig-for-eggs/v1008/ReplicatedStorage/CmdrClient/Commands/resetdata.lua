return {
	Name = "resetdata",
	Description = "Wipe one online player's saved profile and visit history; their next join counts as a first visit. Game passes remain owned.",
	Group = "GameAdmin",
	Args = {
		{ Type = "player", Name = "player", Description = "One online player to reset (me works)." },
		{
			Type = "string",
			Name = "confirmation",
			Description = "Type confirm to wipe this player's saved profile and visit history.",
			Default = ""
		}
	}
}