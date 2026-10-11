return {
	Name = "minetimer",
	Aliases = { "refreshtimer", "digsitetimer" },
	Description = "Set this server's remaining seconds until the next digsite refill only.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "integer",
			Name = "seconds",
			Description = "Whole seconds remaining; 0 makes the refill due now. Later refills keep normal timers."
		}
	}
}