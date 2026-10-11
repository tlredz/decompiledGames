local v = {
	RemoteName = "BoothUpgrades",
	Order = { "HoleLuck", "AnimalIncome" },
	Types = {
		HoleLuck = {
			Name = "Hatch Luck",
			SignTag = "HatchLuckUpgradeSign",
			Description = "Better hatch and variant odds.",
			Tone = "Purple",
			MaxLevel = 93,
			StepPercent = 5,
			FirstCost = 500,
			CostGrowth = 1.95,
			Attribute = "HatchLuckLevel"
		},
		AnimalIncome = {
			Name = "Animal Income",
			SignTag = "AnimalIncomeUpgradeSign",
			Description = "Boost your pets' Cash/s.",
			Tone = "Gold",
			MaxLevel = 97,
			StepPercent = 5,
			FirstCost = 1200,
			CostGrowth = 1.85,
			Attribute = "AnimalIncomeLevel"
		}
	}
}

function v.level(p, value)
	local kind = v.Types[p]

	if kind and type(value) == "number" and value == value and math.abs(value) ~= 1e999 then
		return (math.clamp(math.floor(value), 0, kind.MaxLevel))
	end

	return 0
end

function v.normalize(p)
	local result = {}

	for _, v2 in v.Order do
		local level = v.level
		local v3

		if type(p) == "table" then
			v3 = p[v2]
		end

		result[v2] = level(v2, v3)
	end

	return result
end

function v.multiplier(p, p2)
	return 1 + v.level(p, p2) * v.Types[p].StepPercent / 100
end

function v.hatchLuck(p, p2, value)
	return (v.multiplier("HoleLuck", p) + (p2 == true and 0.1 or 0)) * (value or 1)
end

function v.cost(p, p2)
	local kind = v.Types[p]
	local level = v.level(p, p2)

	if kind.MaxLevel <= level then
		return nil
	end

	return (math.floor(kind.FirstCost * kind.CostGrowth ^ math.min(level, 35) * 1.16 ^ math.max(0, math.min(level, 60) - 35) * 1.2 ^ math.max(0, level - 60) + 0.5))
end

function v.income(p, p2)
	return (math.ceil(p * (100 + v.Types.AnimalIncome.StepPercent * v.level("AnimalIncome", p2)) / 100))
end

function v.purchase(p, id, p2)
	if type(id) ~= "string" or not v.Types[id] then
		return { Code = "Invalid" }
	end

	local normalized = v.normalize(p.BoothUpgrades)
	local v2 = normalized[id]

	if p2 ~= v2 then
		return { Code = "Changed" }
	end

	local cost = v.cost(id, v2)

	if not cost then
		return { Code = "MaxLevel" }
	end

	if p.Currencies.Cash < cost then
		return { Code = "NotEnoughCash" }
	end

	normalized[id] = v2 + 1
	return {
		Code = "Upgraded",
		Cash = p.Currencies.Cash - cost,
		Levels = normalized,
		Id = id,
		Level = v2 + 1
	}
end

for _, list in v.Types do
	table.freeze(list)
end

table.freeze(v.Types)
table.freeze(v.Order)
return table.freeze(v)