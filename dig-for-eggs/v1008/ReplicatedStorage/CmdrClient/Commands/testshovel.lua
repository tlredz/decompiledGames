return {
	Name = "testshovel",
	Description = "Dig up to 1000 blocks in a straight line per hit with your equipped shovel. Session-only; false restores normal digging.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "boolean",
			Name = "enabled",
			Description = "Enable the testing shovel; false turns it off.",
			Default = true
		}
	}
}