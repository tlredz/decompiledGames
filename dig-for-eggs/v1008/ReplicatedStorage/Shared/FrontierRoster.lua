local FrontierLegacyCatalog

if script then
	FrontierLegacyCatalog = require(script.Parent.FrontierLegacyCatalog)
else
	FrontierLegacyCatalog = require("./FrontierLegacyCatalog")
end

local AnimalVariants

if script then
	AnimalVariants = require(script.Parent.AnimalVariants)
else
	AnimalVariants = require("./AnimalVariants")
end

local PetIndexRules

if script then
	PetIndexRules = require(script.Parent.PetIndexRules)
else
	PetIndexRules = require("./PetIndexRules")
end

local PetSavedIncome

if script then
	PetSavedIncome = require(script.Parent.PetSavedIncome)
else
	PetSavedIncome = require("./PetSavedIncome")
end

local v = { Version = 1 }

function v.closest(p, items, value)
	local v2 = FrontierLegacyCatalog[p]

	if not v2 then
		return p
	end

	local item = items[p]

	if item and item.Rarity == v2.Rarity then
		return p
	end

	local income = AnimalVariants.income(v2.IncomePerSecond, value or "Default")
	local v3 = 1e999
	local v4 = nil

	for k, item2 in items do
		if item2.Titanic or item2.Rarity ~= v2.Rarity or (item2.Huge == true) ~= v2.Huge then
			continue
		end

		local v5 = math.abs(AnimalVariants.income(item2.IncomePerSecond, value or "Default") - income)

		if not (v5 < v3 or v5 == v3 and k < (v4 or k)) then
			continue
		end

		v4 = k
		v3 = v5
	end

	return assert(v4, "Missing same-rarity migration replacement")
end

function v:migrate(p)
	if type(self.FrontierRosterVersion) == "number" and self.FrontierRosterVersion >= v.Version then
		return 0
	end

	local normalized = PetIndexRules.normalize(self.PetIndex, self.Pets, FrontierLegacyCatalog)
	local petIndex = { Unlocked = {}, Claimed = {}, RewardOverrides = {} }

	for k in normalized.Unlocked do
		local v2 = FrontierLegacyCatalog[k]
		local v3

		if v2 then
			v3 = v.closest(k, p, "Default")
		else
			v3 = k
		end

		petIndex.Unlocked[v3] = true

		if normalized.Claimed[k] then
			petIndex.Claimed[v3] = true
		elseif v2 then
			local v4 = normalized.RewardOverrides[k] or {
				Cash = v2.IndexCash,
				DigPower = v2.IndexPower
			}
			local v5 = petIndex.RewardOverrides[v3] or { Cash = 0, DigPower = 0 }
			v5.Cash += v4.Cash
			v5.DigPower += v4.DigPower
			petIndex.RewardOverrides[v3] = v5
		elseif normalized.RewardOverrides[k] then
			petIndex.RewardOverrides[k] = table.clone(normalized.RewardOverrides[k])
		end
	end

	for k in petIndex.RewardOverrides do
		petIndex.Claimed[k] = nil
	end

	local count = 0

	for _, v2 in { "Pets", "IncubatingEggs" } do
		for _, v3 in type(self[v2]) ~= "table" and {} or self[v2] do
			local v4

			if type(v3) == "table" then
				v4 = FrontierLegacyCatalog[v3.Species]
			else
				v4 = false
			end

			local v5 = v4 and AnimalVariants.read(v3.Variant)

			if not v5 then
				continue
			end

			local closest = v.closest(v3.Species, p, v5)
			local legacyBaseIncome = PetSavedIncome.legacy(v3) or AnimalVariants.income(v4.IncomePerSecond, v5)

			if closest ~= v3.Species then
				count += 1
			end

			v3.Species = closest

			if legacyBaseIncome ~= AnimalVariants.income(p[closest].IncomePerSecond, v5) then
				v3.LegacyBaseIncome = legacyBaseIncome
			end
		end
	end

	self.PetIndex = petIndex
	self.FrontierRosterVersion = v.Version
	return count
end

return table.freeze(v)