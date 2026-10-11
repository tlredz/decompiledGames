local v = {
	LegacyTiers = 10,
	LegacyMineDepth = 12540,
	GodlyDepth = 14040,
	PreviousMineDepth = 15540,
	TranscendentStart = 16440,
	TranscendentDepth = 19680,
	PrimordialStart = 22680,
	PrimordialDepth = 25740,
	ZeroMineDepth = 27540,
	AstronomicalStart = 27540,
	MeteorDepth = 30540,
	AstronomicalDepth = 33540,
	AstronomicalMineDepth = 36540,
	MineDepth = 45540,
	LastDirtOffset = 30,
	HealthScale = 3.207135472602955,
	RebirthHealthMultiplier = 3,
	ZeroFinalHealth = 1.65e19,
	FinalHealth = 7.5e19,
	legacyHealth = function(p)
		return (math.min(9000000000000000, (math.ceil(3000000000000000 * 1.25 ^ ((p - 11040) / 600)))))
	end
}

function v.previousHealth(p)
	local legacyHealth = v.legacyHealth(v.LegacyMineDepth)
	local v2 = v.legacyHealth(12510) * v.HealthScale
	local v3 = math.clamp((p - 12540) / 2970, 0, 1)
	return (math.ceil(legacyHealth * (v2 / legacyHealth) ^ v3))
end

local function health(p, p2, p3)
	local v2 = v.PreviousMineDepth - v.LastDirtOffset
	local v3 = v.ZeroMineDepth - v.LastDirtOffset
	local v4 = v.AstronomicalMineDepth - v.LastDirtOffset

	if p <= v2 then
		return v.previousHealth(p)
	end

	if v4 <= p then
		return p3
	end

	if v3 < p then
		return (math.ceil(p2 * (p3 / p2) ^ ((p - v3) / (v4 - v3))))
	end

	local previousHealth = v.previousHealth(v2)
	local v5 = (p - v2) / (v3 - v2)
	return (math.min(p2, (math.ceil(previousHealth * (p2 / previousHealth) ^ v5))))
end

function v.health(p)
	local v2 = math.clamp(
		(p - v.AstronomicalMineDepth) / (v.MineDepth - v.LastDirtOffset - v.AstronomicalMineDepth),
		0,
		1
	)
	return (math.ceil(health(p, v.ZeroFinalHealth, v.FinalHealth) * 5 ^ v2))
end

function v.preRebalanceHealth(p)
	return health(p, v.ZeroFinalHealth / v.RebirthHealthMultiplier, v.FinalHealth / v.RebirthHealthMultiplier)
end

return table.freeze(v)