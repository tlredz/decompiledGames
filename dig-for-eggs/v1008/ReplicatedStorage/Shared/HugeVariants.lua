local v = {
	Prefix = "Huge__",
	Chance = 0.0125,
	HealthMultiplier = 10,
	IncomeMultiplier = 5,
	PetScale = 1.5,
	CellSpan = 2
}

function v.id(p)
	return v.Prefix .. p
end

function v.base(value)
	if string.sub(value, 1, #v.Prefix) == v.Prefix then
		return (string.sub(value, #v.Prefix + 1))
	end

	return value
end

function v.pick(p, p2)
	if p2 < v.Chance then
		return (v.id(p))
	end

	return p
end

function v.eggScale(p, p2, p3, p4)
	return p * (p3 * v.CellSpan * 0.86 / p4) / p2
end

function v:addPets()
	for k, v2 in table.clone(self) do
		if v2.Huge or v2.Titanic then
			continue
		end

		local clone = table.clone(v2)
		clone.Huge = true
		clone.BaseSpecies = k
		clone.DisplayName = "Huge " .. v2.DisplayName
		clone.IncomePerSecond = v2.IncomePerSecond * v.IncomeMultiplier
		clone.HatchWeight = v2.HatchWeight or 1 / math.sqrt(v2.IncomePerSecond)
		self[v.id(k)] = clone
	end
end

return table.freeze(v)