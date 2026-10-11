return {
	Name = "nearmax",
	Description = "Grant a saved late-game setup: placed pets, artifact stacks, upgrades and currency. Adds another collection each run.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "player",
			Name = "player",
			Description = "Player receiving the near-max setup; use me for yourself."
		}
	}
}