local v = {
	legacy = function(p)
		local legacyBaseIncome

		if type(p) == "table" then
			legacyBaseIncome = p.LegacyBaseIncome
		else
			legacyBaseIncome = false
		end

		if
			type(legacyBaseIncome) == "number"
			and legacyBaseIncome == legacyBaseIncome
			and legacyBaseIncome > 0
			and legacyBaseIncome < 1e999
		then
			return legacyBaseIncome
		end

		return nil
	end
}

function v.base(p, p2, p3)
	local v2 = p2[p.Species]
	local v3

	if not (v2.Huge or v2.Titanic) then
		v3 = v.legacy(p)
	end

	return v3 or p3.income(v2.IncomePerSecond, p3.read(p.Variant))
end

return table.freeze(v)