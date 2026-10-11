local module = require(not script and "./PotionRules" or script.Parent.PotionRules)
local module2 = require(not script and "./PotionConfig" or script.Parent.PotionConfig)
local module3 = require(not script and "./MoonTotemConfig" or script.Parent.MoonTotemConfig)
local v = {
	CycleSeconds = 300,
	NightSeconds = 10,
	GrowthMultiplier = 30,
	OffsetAttribute = "EggNightCycleOffset"
}

function v.isNight(p, value)
	return (p + (value or 0)) % v.CycleSeconds >= v.CycleSeconds - v.NightSeconds
end

function v.skipOffset(p)
	return (v.CycleSeconds - v.NightSeconds - p % v.CycleSeconds) % v.CycleSeconds
end

local function elapsedNights(p) -- 2 equivalent calls inferred from this helper
	return math.floor(p / v.CycleSeconds) * v.NightSeconds + math.max(
		0,
		p % v.CycleSeconds - (v.CycleSeconds - v.NightSeconds)
	)
end

function v.nightSecondsBetween(p, p2, value)
	local v2 = value or 0

	if not (p < p2) then
		return 0
	end

	return elapsedNights(p2 + v2) - elapsedNights(p + v2) -- inferred equivalent call
end

function v:advance(p, p2, p3, p4, p5, p6)
	if
		type(self.ReadyAt) ~= "number"
		or self.ReadyAt ~= self.ReadyAt
		or math.abs(self.ReadyAt) == 1e999
		or self.ReadyAt <= p2
	then
		return false
	end

	if type(self.PlantedAt) == "number" then
		p = math.max(p, self.PlantedAt)
	end

	local nightSecondsBetween = v.nightSecondsBetween(p, p2, p4)
	local potionGrowthUntil = self.PotionGrowthUntil
	local v2 = math.max(p, p3 or p)
	local v3

	if type(potionGrowthUntil) == "number" then
		v3 = math.min(p2, potionGrowthUntil)
	else
		v3 = v2
	end

	local nightSecondsBetween2 = v.nightSecondsBetween(v2, v3, p4)
	local v4 = math.max(p, p5 or p2)
	local v5 = math.min(p2, p6 or p)
	local v6 = math.max(0, v5 - v4)

	if nightSecondsBetween <= 0 and v6 <= 0 then
		return false
	end

	local v7 = math.max(v4, v2)
	local v8 = math.min(v5, v3)
	local v9 = module2.Types.Growth.Multiplier - 1
	local v10 = (v.GrowthMultiplier - 1) * (nightSecondsBetween + nightSecondsBetween2 * v9) + (module3.Multiplier - 1) * (v6 + math.max(0, v8 - v7) * v9 + (v.GrowthMultiplier - 1) * (v.nightSecondsBetween(v4, v5, p4) + v.nightSecondsBetween(v7, v8, p4) * v9))
	local growthDeadline = module.growthDeadline(self.ReadyAt, p2, p2, potionGrowthUntil)
	local growthDeadline2 = module.growthDeadline
	local v11 = math.max(p2, growthDeadline - v10)
	local v12

	if type(potionGrowthUntil) == "number" then
		v12 = math.max(p2, potionGrowthUntil)
	else
		v12 = p2
	end

	self.ReadyAt = growthDeadline2(v11, p2, v12)
	return true
end

return table.freeze(v)