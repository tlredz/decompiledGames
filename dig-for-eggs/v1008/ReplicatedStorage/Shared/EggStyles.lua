local EggCatalog = require(script.Parent.EggCatalog)
local fromRGB = Color3.fromRGB
local EggStyles = {
	Starlight = {
		Shell = fromRGB(12, 22, 61),
		Accent = fromRGB(123, 235, 255),
		Trim = fromRGB(85, 93, 235),
		Astronomical = "Starlight",
		Glow = 6
	},
	Supernova = {
		Shell = fromRGB(57, 13, 48),
		Accent = fromRGB(255, 167, 88),
		Trim = fromRGB(223, 57, 141),
		Astronomical = "Supernova",
		Glow = 6
	},
	Paradox = {
		Shell = fromRGB(33, 12, 43),
		Accent = fromRGB(255, 125, 232),
		Trim = fromRGB(230, 188, 233),
		Frontier = "Paradox",
		Glow = 6
	},
	Zenith = {
		Shell = fromRGB(241, 215, 237),
		Accent = fromRGB(246, 106, 226),
		Trim = fromRGB(235, 196, 232),
		Frontier = "Zenith",
		Glow = 6
	},
	Cataclysm = {
		Shell = fromRGB(4, 4, 6),
		Accent = fromRGB(22, 23, 28),
		Trim = fromRGB(12, 12, 16),
		Zero = "Null",
		Glow = 0
	},
	Unfathomable = {
		Shell = fromRGB(18, 29, 89),
		Accent = fromRGB(64, 231, 255),
		Glow = 5,
		Unfathomable = true
	},
	Soil = {
		Shell = fromRGB(176, 128, 83),
		Accent = fromRGB(220, 185, 126),
		Detail = "Speckles",
		Glow = 0
	},
	Moss = {
		Shell = fromRGB(81, 135, 67),
		Accent = fromRGB(169, 227, 95),
		Detail = "Leaves",
		Glow = 0
	},
	Stone = {
		Shell = fromRGB(99, 126, 143),
		Accent = fromRGB(192, 223, 225),
		Detail = "Bands",
		Glow = 0
	},
	Amber = {
		Shell = fromRGB(208, 109, 32),
		Accent = fromRGB(255, 211, 82),
		Detail = "Gems",
		Glow = 3
	},
	Crystal = {
		Shell = fromRGB(38, 104, 202),
		Accent = fromRGB(155, 247, 255),
		Detail = "Crystals",
		Glow = 3
	},
	Fossil = {
		Shell = fromRGB(103, 74, 54),
		Accent = fromRGB(241, 216, 160),
		Detail = "Ribs",
		Glow = 1
	},
	Ember = {
		Shell = fromRGB(53, 39, 44),
		Accent = fromRGB(255, 119, 30),
		Detail = "Cracks",
		Glow = 3
	},
	Void = {
		Shell = fromRGB(30, 20, 52),
		Accent = fromRGB(204, 84, 255),
		Detail = "Runes",
		Glow = 3
	},
	Astral = {
		Shell = fromRGB(36, 77, 152),
		Accent = fromRGB(140, 246, 255),
		Detail = "Stars",
		Glow = 4
	},
	Divine = {
		Shell = fromRGB(247, 239, 216),
		Accent = fromRGB(255, 205, 62),
		Detail = "Crown",
		Glow = 5
	},
	Empyrean = {
		Shell = fromRGB(18, 35, 68),
		Accent = fromRGB(118, 231, 255),
		Trim = fromRGB(239, 231, 205),
		Godly = "Wings",
		Glow = 5
	},
	Genesis = {
		Shell = fromRGB(234, 229, 249),
		Accent = fromRGB(148, 237, 255),
		Trim = fromRGB(146, 109, 220),
		Godly = "Orbits",
		Glow = 5
	}
}

for k, v in {
	Clay = { fromRGB(195, 108, 82), fromRGB(255, 206, 165), "ClayFacet" },
	Fern = { fromRGB(36, 106, 84), fromRGB(174, 244, 160), "FernBud" },
	Slate = { fromRGB(62, 78, 112), fromRGB(162, 179, 224), "SlateFacet" },
	Honey = { fromRGB(235, 156, 32), fromRGB(255, 236, 158), "HoneyComb" },
	Prism = { fromRGB(117, 76, 206), fromRGB(255, 161, 237), "PrismFacet" },
	Relic = { fromRGB(47, 112, 100), fromRGB(227, 197, 115), "RelicSeal" },
	Magma = { fromRGB(102, 29, 31), fromRGB(255, 200, 54), "MagmaVent" },
	Eclipse = { fromRGB(22, 28, 51), fromRGB(255, 165, 65), "EclipseSeal" },
	Nebula = { fromRGB(98, 43, 149), fromRGB(255, 160, 226), "NebulaStar" },
	Seraph = { fromRGB(235, 180, 106), fromRGB(255, 250, 226), "SeraphFeather" }
} do
	local v2 = EggStyles[EggCatalog.Types[k].VFXId]
	EggStyles[k] = {
		Shell = v[1],
		Accent = v[2],
		Detail = v2.Detail,
		Glow = v2.Glow,
		Inset = v[3]
	}
end

return EggStyles