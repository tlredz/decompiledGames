return {
	Name = "spawnpet",
	Description = "Add a saved pet that roams and earns Cash on the player's plot.",
	Group = "GameAdmin",
	Args = {
		{ Type = "player", Name = "player", Description = "Owner of the new pet." },
		{
			Type = "animalType",
			Name = "animal",
			Description = "Animal species; use Tab for suggestions."
		},
		{
			Type = "animalVariant",
			Name = "variant",
			Description = "Skin and income bonus.",
			Default = "Default"
		}
	}
}