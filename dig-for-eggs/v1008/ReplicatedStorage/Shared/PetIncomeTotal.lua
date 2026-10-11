local PetSavedIncome

if script then
	PetSavedIncome = require(script.Parent.PetSavedIncome)
else
	PetSavedIncome = require("./PetSavedIncome")
end

local BoothUpgradeConfig

if script then
	BoothUpgradeConfig = require(script.Parent.BoothUpgradeConfig)
else
	BoothUpgradeConfig = require("./BoothUpgradeConfig")
end

local PassBenefits

if script then
	PassBenefits = require(script.Parent.PassBenefits)
else
	PassBenefits = require("./PassBenefits")
end

local module = require(not script and "./RebirthConfig" or script.Parent.RebirthConfig)
return function(items, p, p2, p3, p4, p5, p6, p7, p8)
	if type(items) ~= "table" then
		return nil
	end

	local v = 0

	for k, item in items do
		if not (not p4 or p4[k] == true) then
			continue
		end

		if type(item) ~= "table" or type(item.Species) ~= "string" then
			return nil
		end

		local v2 = p[item.Species]
		local v3 = p2.read(item.Variant)

		if not (v2 and v3) then
			return nil
		end

		local cash = PassBenefits.cash
		local income = BoothUpgradeConfig.income(PetSavedIncome.base(item, p, p2), p5)
		local v4

		if type(p7) == "table" then
			v4 = p7.community
		else
			v4 = false
		end

		v = math.min(p3, v + math.floor(cash(income, p6, v4) * module.multiplier(p8)))
	end

	return v
end