local v = { Chance = 0.0002, MaxStack = 999, DrinkSeconds = 2.2, RemoteName = "PotionRemotes" }
v.Order = { "Training", "Cash", "DigSpeed", "HatchLuck", "Growth" }
v.Types = {
	Training = {
		Name = "Training Potion",
		Label = "+50% training",
		Multiplier = 1.5,
		Seconds = 120,
		Color = { 255, 105, 68 },
		Symbol = "Shovel"
	},
	Cash = {
		Name = "Cash Potion",
		Label = "+50% earned cash",
		Multiplier = 1.5,
		Seconds = 120,
		Color = { 255, 197, 58 },
		Symbol = "Coin"
	},
	DigSpeed = {
		Name = "Dig Speed Potion",
		Label = "+50% dig speed",
		Multiplier = 1.5,
		Seconds = 90,
		Color = { 61, 200, 255 },
		Symbol = "Bolt"
	},
	HatchLuck = {
		Name = "Hatch Luck Potion",
		Label = "+50% hatch luck",
		Multiplier = 1.5,
		Seconds = 120,
		Color = { 184, 113, 255 },
		Symbol = "Star"
	},
	Growth = {
		Name = "Growth Potion",
		Label = "+50% growth speed",
		Multiplier = 1.5,
		Seconds = 180,
		Color = { 106, 229, 111 },
		Symbol = "Leaf"
	}
}

for k, v2 in v.Order do
	local kind = v.Types[v2]
	kind.Rarity = "Rare"
	kind.Order = k
	table.freeze(kind.Color)
	table.freeze(kind)
end

table.freeze(v.Order)
table.freeze(v.Types)
return table.freeze(v)