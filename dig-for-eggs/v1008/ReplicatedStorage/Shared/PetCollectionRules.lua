local PetSavedIncome

if script then
	PetSavedIncome = require(script.Parent.PetSavedIncome)
else
	PetSavedIncome = require("./PetSavedIncome")
end

local PlotUpgradeConfig

if script then
	PlotUpgradeConfig = require(script.Parent.PlotUpgradeConfig)
else
	PlotUpgradeConfig = require("./PlotUpgradeConfig")
end

local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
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
local PetCollectionRules = {
	list = function(data, p, p2)
		local result = {}

		for k, v in type(data.Pets) ~= "table" and {} or data.Pets do
			local v2

			if type(v) == "table" then
				v2 = p[v.Species]
			else
				v2 = false
			end

			local variant = v2 and p2.read(v.Variant)

			if not (type(k) == "string" and v2 and variant) then
				continue
			end

			local base = PetSavedIncome.base(v, p, p2)
			local v3 = {
				Id = k,
				Species = v.Species,
				Variant = variant,
				BaseIncome = base,
				Income = 0
			}
			local cash = PassBenefits.cash
			local income = BoothUpgradeConfig.income(base, data.BoothUpgrades and data.BoothUpgrades.AnimalIncome)
			local owned = PassBenefits.owned(data.Passes, "MoneyPass")
			local v4

			if type(data.VerificationClaims) == "table" then
				v4 = data.VerificationClaims.community
			else
				v4 = false
			end

			v3.Income = math.floor(cash(income, owned, v4) * module.multiplier(data.Rebirths))
			table.insert(result, v3)
		end

		table.sort(result, function(a, b)
			if a.Income > b.Income then
				return true
			elseif a.Income == b.Income then
				return a.Id < b.Id
			else
				return false
			end
		end)
		return result
	end,
	incubating = function(p)
		local count = 0

		for _ in type(p.IncubatingEggs) ~= "table" and {} or p.IncubatingEggs do
			count += 1
		end

		return count
	end,
	equipCapacity = function(p)
		return PlotUpgradeConfig.capacity(p.PlotLevel)
	end
}

function PetCollectionRules.best(p, p2, p3, p4)
	local v = p4 or PetCollectionRules.equipCapacity(p)
	local result = {}

	for k, v2 in PetCollectionRules.list(p, p2, p3) do
		if v < k then
			break
		else
			result[v2.Id] = true
		end
	end

	return result
end

function PetCollectionRules.needsEquipBest(p, p2, p3)
	local list = PetCollectionRules.list(p, p2, p3)
	local v = math.min(PetCollectionRules.equipCapacity(p), #list)
	local v2 = {}

	for _, v3 in list do
		if p.EquippedPets and p.EquippedPets[v3.Id] == true then
			table.insert(v2, v3)
		end
	end

	if #v2 ~= v then
		return true
	end

	for i = 1, v do
		if v2[i].Income < list[i].Income then
			return true
		end
	end

	return false
end

function PetCollectionRules.normalize(data, p, p2)
	if data.PetLoadoutVersion ~= 1 then
		return PetCollectionRules.best(data, p, p2, PlotUpgradeConfig.capacity(data.PlotLevel))
	end

	local count = 0
	local result = {}

	for _, v in PetCollectionRules.list(data, p, p2) do
		if not (type(data.EquippedPets) == "table" and data.EquippedPets[v.Id] == true and count < PlotUpgradeConfig.capacity(data.PlotLevel)) then
			continue
		end

		result[v.Id] = true
		count += 1
	end

	return result
end

function PetCollectionRules.count(options)
	local count = 0

	for _, v in options or {} do
		if v == true then
			count += 1
		end
	end

	return count
end

function PetCollectionRules.afterPlotUpgrade(p, p2, p3, p4)
	local normalized = PetCollectionRules.normalize(p, p2, p3)
	local v = PetCollectionRules.equipCapacity(p)
	local v2 = math.min(v - p4, v - PetCollectionRules.count(normalized))

	for _, v3 in PetCollectionRules.list(p, p2, p3) do
		if v2 <= 0 then
			break
		end

		if normalized[v3.Id] then
			continue
		end

		normalized[v3.Id] = true
		v2 -= 1
	end

	return normalized
end

function PetCollectionRules.spares(p, p2, p3)
	local capacity = PlotUpgradeConfig.capacity(p.PlotLevel)
	local ids = {}
	local total = 0

	for k, v in PetCollectionRules.list(p, p2, p3) do
		if k <= capacity or not (not p.EquippedPets or p.EquippedPets[v.Id] ~= true) then
			continue
		end

		table.insert(ids, v.Id)
		total += PetCollectionRules.sellValue(v.BaseIncome)
	end

	return ids, total
end

function PetCollectionRules.afterHatch(p, p2, p3, p4)
	local normalized = PetCollectionRules.normalize(p, p3, p4)

	if normalized[p2] then
		return normalized
	end

	local v = nil
	local v2 = nil

	for _, v3 in PetCollectionRules.list(p, p3, p4) do
		if v3.Id == p2 then
			v = v3
		end

		if normalized[v3.Id] then
			v2 = v3
		end
	end

	if not v then
		return normalized
	end

	if PetCollectionRules.count(normalized) < PetCollectionRules.equipCapacity(p) then
		normalized[p2] = true
		return normalized
	end

	if v2 and v.Income > v2.Income then
		normalized[v2.Id] = nil
		normalized[p2] = true
	end

	return normalized
end

function PetCollectionRules.stored(p, p2, p3)
	local result = {}
	local total = 0

	for _, v in PetCollectionRules.list(p, p2, p3) do
		if not (not p.EquippedPets or p.EquippedPets[v.Id] ~= true) then
			continue
		end

		table.insert(result, v)
		total += PetCollectionRules.sellValue(v.BaseIncome)
	end

	return result, total
end

function PetCollectionRules.sellValue(p)
	return p * EconomyConfig.PetSellSeconds
end

return PetCollectionRules