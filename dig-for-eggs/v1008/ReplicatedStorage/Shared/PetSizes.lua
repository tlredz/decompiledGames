local module = require(not script and "./HugeVariants" or script.Parent.HugeVariants)
local module2 = require(not script and "./EndgameConfig" or script.Parent.EndgameConfig)
local v = {
	Regular = {
		Prefix = "",
		CellSpan = 1,
		HealthMultiplier = 1,
		IncomeMultiplier = 1,
		PetScale = 1
	},
	Huge = module,
	Titanic = {
		Prefix = "Titanic__",
		Chance = module.Chance / 20,
		CellSpan = 3,
		HealthMultiplier = 50,
		IncomeMultiplier = module.IncomeMultiplier * 5,
		PetScale = 2.25
	},
	BottomHugeChance = 0.45,
	BottomTitanicChance = 0.2,
	name = function(p)
		if p.Titanic then
			return "Titanic"
		end

		if p.Huge then
			return "Huge"
		end

		return "Regular"
	end,
	selection = function(p)
		if p == "Titanic" then
			return "Titanic"
		end

		if p == true or p == "Huge" then
			return "Huge"
		end

		return "Regular"
	end
}

function v.of(p)
	return v[v.name(p)]
end

function v.id(p, p2)
	return v[v.selection(p2)].Prefix .. p
end

function v.chances(value)
	local v2 = math.clamp(
		((value or 0) - module2.AstronomicalMineDepth) / (module2.MineDepth - module2.LastDirtOffset - module2.AstronomicalMineDepth),
		0,
		1
	)
	return
		module.Chance + (v.BottomHugeChance - module.Chance) * v2,
		v.Titanic.Chance + (v.BottomTitanicChance - v.Titanic.Chance) * v2
end

function v.pick(p, p2, p3)
	local chances, v2 = v.chances(p3)

	if p2 < chances then
		return (v.id(p, "Huge"))
	end

	if p2 < chances + v2 then
		return (v.id(p, "Titanic"))
	end

	return p
end

function v:addTitanicPets()
	for k, v2 in table.clone(self) do
		if v2.Huge or v2.Titanic then
			continue
		end

		local clone = table.clone(v2)
		clone.Titanic = true
		clone.BaseSpecies = k
		clone.DisplayName = "Titanic " .. v2.DisplayName
		clone.IncomePerSecond = v2.IncomePerSecond * v.Titanic.IncomeMultiplier
		clone.HatchWeight = v2.HatchWeight or 1 / math.sqrt(v2.IncomePerSecond)
		self[v.id(k, "Titanic")] = clone
	end
end

table.freeze(v.Regular)
table.freeze(v.Titanic)
return table.freeze(v)