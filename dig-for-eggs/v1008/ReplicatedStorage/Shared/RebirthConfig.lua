local v = {
	RemoteName = "Rebirth",
	RevealPower = 1000000000000,
	FirstPower = 50000000000000,
	SecondPower = 1000000000000000,
	PowerSteps = { 50000000000000, 1000000000000000, 2.5e16, 7.5e17, 2e19 },
	RequirementGrowth = 8,
	BonusPerRebirth = 0.5,
	count = function(value)
		if type(value) == "number" and value == value and math.abs(value) ~= 1e999 then
			return (math.max(0, (math.floor(value))))
		end

		return 0
	end
}

function v.multiplier(p)
	return 1 + v.count(p) * v.BonusPerRebirth
end

function v.powerRequirement(p)
	local count = v.count(p)

	if count == 0 then
		return v.FirstPower
	end

	if count < #v.PowerSteps then
		return v.PowerSteps[count + 1]
	end

	return (math.ceil(v.PowerSteps[#v.PowerSteps] * v.RequirementGrowth ^ math.min(count - 4, 312)))
end

function v.canReveal(p)
	local digPower = p.Currencies and p.Currencies.DigPower
	return type(digPower) == "number" and digPower < 1e999 and v.RevealPower <= digPower
end

function v.eligible(p)
	local digPower = p.Currencies and p.Currencies.DigPower
	return type(digPower) == "number" and digPower < 1e999 and v.powerRequirement(p.Rebirths) <= digPower
end

table.freeze(v.PowerSteps)
return table.freeze(v)