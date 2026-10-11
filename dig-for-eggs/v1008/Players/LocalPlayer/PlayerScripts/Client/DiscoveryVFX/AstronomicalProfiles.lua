local fromRGB = Color3.fromRGB
return {
	Starlight = {
		Tier = 14,
		Template = "CelestialNova",
		Tint = fromRGB(102, 222, 255),
		PlaybackSpeed = 0.55,
		Footprint = 1.55,
		Opacity = 0.7,
		Weight = 0.5,
		Companions = {
			{
				Template = "CelestialSpiral",
				Tint = fromRGB(108, 106, 255),
				Footprint = 1.6,
				Opacity = 0.22,
				Weight = 0.3
			},
			{
				Template = "Wisps",
				Tint = fromRGB(161, 233, 255),
				Footprint = 1.7,
				Opacity = 0.8,
				Weight = 0.2
			}
		}
	},
	Supernova = {
		Tier = 14,
		Template = "CoreFlame",
		Tint = fromRGB(255, 111, 50),
		PlaybackSpeed = 0.65,
		Footprint = 1.3,
		Opacity = 0.8,
		Weight = 0.5,
		OmitTextures = { ["rbxassetid://85578837814201"] = true },
		Companions = {
			{
				Template = "Radiance",
				Tint = fromRGB(255, 70, 136),
				Footprint = 1.6,
				Opacity = 0.65,
				Weight = 0.3
			},
			{
				Template = "EnergySurge",
				Tint = fromRGB(255, 224, 175),
				Footprint = 1.65,
				Opacity = 0.75,
				Weight = 0.2
			}
		}
	}
}