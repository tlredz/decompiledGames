local v = {
	RemoteName = "GearRemotes",
	ShopRemote = "GearShop",
	Reach = 16,
	FuseSeconds = 2.2,
	RadarSeconds = 20,
	RadarCooldown = 22,
	MaxMarkers = 18,
	RadarPlacementScale = 2,
	Order = { "TNT1", "TNT2", "TNT3", "Radar1", "Radar2", "Radar3", "MoonTotem" },
	Types = {
		MoonTotem = {
			Name = "Moon Totem",
			Kind = "MoonTotem",
			Tier = 1,
			Cost = 25000,
			IncomeSeconds = 180,
			Color = { 208, 165, 255 }
		},
		TNT1 = {
			Name = "TNT",
			Kind = "TNT",
			Tier = 1,
			Radius = 10,
			PriceCells = 8,
			Cost = 600,
			ValuePremium = 1.6,
			Color = { 231, 76, 53 }
		},
		TNT2 = {
			Name = "Super TNT",
			Kind = "TNT",
			Tier = 2,
			Radius = 22,
			PriceCells = 18,
			Cost = 1200,
			ValuePremium = 1.45,
			Color = { 249, 144, 43 }
		},
		TNT3 = {
			Name = "Mega TNT",
			Kind = "TNT",
			Tier = 3,
			Radius = 34,
			PriceCells = 32,
			Cost = 2000,
			ValuePremium = 1.3,
			Color = { 177, 99, 250 }
		},
		Radar1 = {
			Name = "Radar",
			Kind = "Radar",
			Tier = 1,
			Radius = 18,
			Cost = 200,
			IncomeSeconds = 4,
			Color = { 177, 133, 78 }
		},
		Radar2 = {
			Name = "Super Radar",
			Kind = "Radar",
			Tier = 2,
			Radius = 30,
			Cost = 500,
			IncomeSeconds = 10,
			Color = { 224, 163, 76 }
		},
		Radar3 = {
			Name = "Mega Radar",
			Kind = "Radar",
			Tier = 3,
			Radius = 42,
			Cost = 900,
			IncomeSeconds = 18,
			Color = { 83, 218, 209 }
		}
	}
}

for _, list in v.Types do
	local label

	if list.Kind == "MoonTotem" then
		label = "5x egg growth · 10 minutes · Own plot"
	elseif list.Kind == "TNT" then
		label = `{list.Radius} stud blast · Clears blocks · 1x dig power to finds`
	else
		label = `{list.Radius} stud scan · 20s`
	end

	list.Label = label
	table.freeze(list.Color)
	table.freeze(list)
end

table.freeze(v.Order)
table.freeze(v.Types)
return table.freeze(v)