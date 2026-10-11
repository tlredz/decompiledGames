local EggCatalog

if script then
	EggCatalog = require(script.Parent.EggCatalog)
else
	EggCatalog = require("./EggCatalog")
end

local AnimalCatalog

if script then
	AnimalCatalog = require(script.Parent.AnimalCatalog)
else
	AnimalCatalog = require("./AnimalCatalog")
end

local AnimalSaveData

if script then
	AnimalSaveData = require(script.Parent.AnimalSaveData)
else
	AnimalSaveData = require("./AnimalSaveData")
end

local v

if script then
	v = require(script.Parent.AbuseEventConfig)
else
	v = require("./AbuseEventConfig")
end

local meteorCount = v.Events.EggRain.MeteorCount
local v2 = {
	Count = meteorCount,
	BaselineCount = math.floor(meteorCount * 0.2),
	OneBelowCount = math.floor(meteorCount * 0.3),
	TwoBelowCount = math.floor(meteorCount * 0.4),
	UpgradeSlots = 6,
	UpgradeChance = 0.25
}
local tiersByRarity = {}

for _, kind in EggCatalog.Types do
	tiersByRarity[kind.Rarity] = kind.Tier
end

local function positive(value) -- 2 equivalent calls inferred from this helper
	if type(value) == "number" and value == value and value < 1e999 then
		return (math.max(0, value))
	end

	return 0
end

function v2.frontier(p)
	local v3 = type(p) ~= "table" and {} or p
	local v4 = 1

	for k, v5 in type(v3.Pets) ~= "table" and {} or v3.Pets do
		local v6

		if type(k) == "string" then
			v6 = AnimalSaveData.read(v5, AnimalCatalog)
		else
			v6 = false
		end

		if v6 then
			v4 = math.max(v4, tiersByRarity[AnimalCatalog[v6.Species].Rarity] or 1)
		end
	end

	return v4
end

function v2.random(value, value2)
	local v3 = 1

	for i = 1, #value do
		v3 = (v3 * 33 + string.byte(value, i)) % 2147483647
	end

	local v4 = (v3 + positive(value2) % 2147483646) % 2147483647 -- inferred equivalent call
	local v5 = v4 == 0 and 1 or v4
	return function()
		v5 = v5 * 48271 % 2147483647
		return (v5 - 1) / 2147483646
	end
end

function v2.eggs(value, callback)
	local v3 = math.clamp(math.floor(positive(value)), 1, #EggCatalog.Tiers) -- inferred equivalent call
	local result = {}

	for i = 1, v2.BaselineCount do
		local v4

		if v3 < 10 and i <= v2.UpgradeSlots and callback() < v2.UpgradeChance then
			v4 = v3 + 1
		else
			v4 = v3
		end

		table.insert(result, v4)
	end

	for _, v4 in {
		{ 1, v2.OneBelowCount },
		{ 2, v2.TwoBelowCount },
		{ 3, v2.Count - v2.BaselineCount - v2.OneBelowCount - v2.TwoBelowCount }
	} do
		for _ = 1, v4[2] do
			table.insert(result, (math.max(1, v3 - v4[1])))
		end
	end

	for i = #result, 2, -1 do
		local v4 = math.floor(math.clamp(callback(), 0, 0.999999999) * i) + 1
		local v5 = result[v4]
		local v6 = result[i]
		result[i] = v5
		result[v4] = v6
	end

	for k, v4 in result do
		result[k] = EggCatalog.atTier(v4, callback())
	end

	return result
end

return table.freeze(v2)