local v = {
	RemoteName = "UpgradeDigPowerMultiplier",
	Attribute = "DigPowerMultiplierTier",
	LegacyCheckedAttribute = "DoubleDigPowerChecked",
	Tiers = {
		{
			Kind = "DigPowerMultiplier",
			Tier = 1,
			Multiplier = 2,
			Name = "2x Dig Power",
			ProductId = 3714465146,
			Robux = 3
		},
		{
			Kind = "DigPowerMultiplier",
			Tier = 2,
			Multiplier = 4,
			Name = "4x Dig Power",
			ProductId = 3714465321,
			Robux = 9
		},
		{
			Kind = "DigPowerMultiplier",
			Tier = 3,
			Multiplier = 8,
			Name = "8x Dig Power",
			ProductId = 3714465331,
			Robux = 24
		},
		{
			Kind = "DigPowerMultiplier",
			Tier = 4,
			Multiplier = 16,
			Name = "16x Dig Power",
			ProductId = 3714465381,
			Robux = 39
		},
		{
			Kind = "DigPowerMultiplier",
			Tier = 5,
			Multiplier = 32,
			Name = "32x Dig Power",
			ProductId = 3714465396,
			Robux = 79
		},
		{
			Kind = "DigPowerMultiplier",
			Tier = 6,
			Multiplier = 64,
			Name = "64x Dig Power",
			ProductId = 3714465550,
			Robux = 129
		},
		{
			Kind = "DigPowerMultiplier",
			Tier = 7,
			Multiplier = 128,
			Name = "128x Dig Power",
			ProductId = 3714465577,
			Robux = 199
		},
		{
			Kind = "DigPowerMultiplier",
			Tier = 8,
			Multiplier = 256,
			Name = "256x Dig Power",
			ProductId = 3714466856,
			Robux = 299
		},
		{
			Kind = "DigPowerMultiplier",
			Tier = 9,
			Multiplier = 512,
			Name = "512x Dig Power",
			ProductId = 3714466867,
			Robux = 499
		},
		{
			Kind = "DigPowerMultiplier",
			Tier = 10,
			Multiplier = 1024,
			Name = "1024x Dig Power",
			ProductId = 3714466884,
			Robux = 649
		},
		{
			Kind = "DigPowerMultiplier",
			Tier = 11,
			Multiplier = 2048,
			Name = "2048x Dig Power",
			ProductId = 3714466905,
			Robux = 949
		},
		{
			Kind = "DigPowerMultiplier",
			Tier = 12,
			Multiplier = 4096,
			Name = "4096x Dig Power",
			ProductId = 3714466913,
			Robux = 1375
		}
	}
}

function v.tier(value, p)
	return (math.max(
		(type(value) ~= "number" or value ~= value or math.abs(value) == 1e999) and 0 or math.clamp(math.floor(value), 0, #v.Tiers),
		p == true and 1 or 0
	))
end

function v.multiplier(p, p2)
	return 2 ^ v.tier(p, p2)
end

function v.trainingMultiplier(p, p2, value)
	local v2 = (type(value) ~= "number" or value ~= value or not (value < 1e999)) and 1 or math.max(1, value)
	local tier = v.tier(p, p2)
	return v2 + (not (tier > 0) and 0 or v.multiplier(tier))
end

function v.training(value, p, p2, p3)
	if type(value) ~= "number" or value ~= value or math.abs(value) == 1e999 then
		return 0
	end

	local v2 = math.floor(math.max(0, value) * v.trainingMultiplier(p, p2, p3))

	if v2 < 1e999 then
		return v2
	end

	return 0
end

function v.offer(p, p2)
	return v.Tiers[v.tier(p, p2) + 1]
end

function v.find(value)
	if type(value) ~= "number" or value <= 0 then
		return nil
	end

	for _, tier in v.Tiers do
		if tier.ProductId == value then
			return tier
		end
	end

	return nil
end

for _, list in v.Tiers do
	table.freeze(list)
end

table.freeze(v.Tiers)
return table.freeze(v)