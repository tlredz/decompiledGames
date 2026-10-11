local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EggCatalog = require(ReplicatedStorage.Shared.EggCatalog)
local AstronomicalProfiles = require(script.Parent.AstronomicalProfiles)
local fromRGB = Color3.fromRGB
local EggProfiles = {
	Paradox = {
		Tier = 12,
		Template = "TranscendentRift",
		Tint = fromRGB(255, 112, 230),
		PlaybackSpeed = 0.65,
		Footprint = 1.8,
		Opacity = 0.85
	},
	Cataclysm = {
		Tier = 13,
		Template = "ZeroEclipse",
		Tint = fromRGB(0, 0, 0),
		PlaybackSpeed = 0.6,
		Footprint = 2,
		Opacity = 0.85
	},
	Unfathomable = {
		Tier = 11,
		Template = "UnfathomableCosmos",
		PlaybackSpeed = 0.65,
		Footprint = 1.2,
		Opacity = 0.85
	},
	Soil = { Tier = 1, Template = "LootShine", Tint = fromRGB(210, 179, 133) },
	Moss = { Tier = 2, Template = "MagicEssence", Tint = fromRGB(105, 242, 121) },
	Stone = { Tier = 3, Template = "MineralSwirls", Tint = fromRGB(164, 190, 211) },
	Amber = { Tier = 4, Template = "AmberSwirls", PlaybackSpeed = 0.25 },
	Crystal = { Tier = 5, Template = "StaticOrb", Tint = fromRGB(75, 181, 255) },
	Fossil = { Tier = 6, Template = "CrimsonRift", Tint = fromRGB(255, 25, 40) },
	Ember = { Tier = 7, Template = "CoreFlame" },
	Void = { Tier = 8, Template = "Singularity", Tint = fromRGB(170, 65, 255) },
	Astral = { Tier = 9, Template = "CelestialNova" },
	Divine = { Tier = 10, Template = "Sunburst", Tint = fromRGB(255, 216, 123) },
	Empyrean = {
		Tier = 11,
		Template = "EtherAscension",
		Tint = fromRGB(140, 215, 255),
		PlaybackSpeed = 0.5,
		Footprint = 1.65,
		Opacity = 0.5
	}
}

for k, kind in EggCatalog.Types do
	EggProfiles[k] = AstronomicalProfiles[kind.BaseEgg or k] or EggProfiles[kind.VFXId]
end

return EggProfiles