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

local v = {
	Version = 1,
	Moved = {
		Snail = { Rarity = "Common", Income = 6 },
		Bunny = { Rarity = "Common", Income = 10 },
		Giraffee = { Rarity = "Rare", Income = 200 },
		ARCHAEOPTERYX = { Rarity = "Rare", Income = 214 },
		MICRORAPTOR = { Rarity = "Rare", Income = 226 },
		Gallimimus = { Rarity = "Rare", Income = 240 },
		["Polar Bear"] = { Rarity = "Epic", Income = 866 },
		STEGOSAURUS = { Rarity = "Epic", Income = 934 },
		DIMETRODON = { Rarity = "Epic", Income = 1000 },
		YI_QI = { Rarity = "Epic", Income = 1066 },
		PREHISTORIC_DRAGONFLY = { Rarity = "Epic", Income = 1134 },
		PREHISTORIC_MOTH = { Rarity = "Epic", Income = 1200 },
		Tiger = { Rarity = "Legendary", Income = 3600 },
		Mamoth = { Rarity = "Legendary", Income = 4800 },
		SABER_TOOTHED_TIGER = { Rarity = "Legendary", Income = 5500 },
		PTERANODON = { Rarity = "Legendary", Income = 7000 },
		PTERODACTYL = { Rarity = "Legendary", Income = 22000 },
		Velicoraptor = { Rarity = "Legendary", Income = 30000 },
		Brachiosaurus = { Rarity = "Mythic", Income = 18500 },
		Spinosaurus = { Rarity = "Mythic", Income = 22000 },
		ARGENTAVIS = { Rarity = "Mythic", Income = 28000 },
		AZHDARCHID = { Rarity = "Mythic", Income = 42000 },
		QUETZALCOATLUS = { Rarity = "Mythic", Income = 80000 },
		MINOTAUR = { Rarity = "Mythic", Income = 180000 },
		HARPY = { Rarity = "Cosmic", Income = 400000 },
		MANTICORE = { Rarity = "Cosmic", Income = 850000 },
		GARGOYLE_BAT = { Rarity = "Cosmic", Income = 1500000 },
		WINGED_IMP = { Rarity = "Cosmic", Income = 2200000 },
		STYMPHALIANBIRD = { Rarity = "Cosmic", Income = 7500000 },
		MOTHMAN = { Rarity = "Cosmic", Income = 12000000 },
		CERBERUS = { Rarity = "Secret", Income = 8000000 },
		CHIREMA = { Rarity = "Secret", Income = 15000000 },
		GRIFFIN = { Rarity = "Secret", Income = 30000000 },
		SPHINX = { Rarity = "Secret", Income = 45000000 },
		ROC = { Rarity = "Secret", Income = 60000000 },
		WYVERN = { Rarity = "Secret", Income = 145000000 },
		THUNDERBIRD = { Rarity = "Eternal", Income = 130000000 },
		GARUDA = { Rarity = "Eternal", Income = 180000000 },
		SIMURGH = { Rarity = "Eternal", Income = 250000000 },
		PEGASUS = { Rarity = "Eternal", Income = 600000000 },
		FIREPHOENIX = { Rarity = "Eternal", Income = 85000000 },
		CLASSICDRAGON = { Rarity = "Eternal", Income = 100000000 },
		Unicorn = { Rarity = "Divine", Income = 1000000000 },
		Kitsune = { Rarity = "Divine", Income = 1800000000 },
		QILIN = { Rarity = "Divine", Income = 2000000000 },
		CALADRIUS = { Rarity = "Divine", Income = 3000000000 }
	}
}

function v.closest(p, items, p2)
	local v2 = assert(v.Moved[p])
	local v3 = AnimalVariants.read(p2) or "Default"
	local income = AnimalVariants.income(v2.Income, v3)
	local v4 = 1e999
	local v5 = 1e999
	local v6 = nil

	for k, item in items do
		if item.Huge or item.Titanic then
			continue
		end

		local income2 = AnimalVariants.income(item.IncomePerSecond, v3)
		local v7 = math.abs(income2 - income)
		local v8 = (item.Rarity == v2.Rarity and 0 or 2) + (income <= income2 and 0 or 1)

		if not (v7 < v4 or v7 == v4 and (v8 < v5 or v8 == v5 and k < (v6 or k))) then
			continue
		end

		v6 = k
		v5 = v8
		v4 = v7
	end

	return assert(v6, "No replacement species available")
end

function v.preserveHatchValue(items)
	for _, v2 in {
		{ Rarity = "Common", Income = 6 },
		{ Rarity = "Common", Income = 10 },
		{ Rarity = "Rare", Income = 214 },
		{ Rarity = "Rare", Income = 226 },
		{ Rarity = "Epic", Income = 1000 },
		{ Rarity = "Epic", Income = 1134 }
	} do
		local v3 = nil
		local v4 = nil

		for k, item in items do
			if item.Rarity ~= v2.Rarity then
				continue
			end

			local incomePerSecond = item.IncomePerSecond

			if
				incomePerSecond <= v2.Income
				and (not v3 or items[v3].IncomePerSecond < incomePerSecond or incomePerSecond == items[v3].IncomePerSecond and k < v3)
			then
				v3 = k
			end

			if not (v2.Income <= incomePerSecond and (not v4 or incomePerSecond < items[v4].IncomePerSecond or incomePerSecond == items[v4].IncomePerSecond and k < v4)) then
				continue
			end

			v4 = k
		end

		assert(v3 and v4, "Moved species must have remaining income neighbours")
		local incomePerSecond = items[v3].IncomePerSecond
		local incomePerSecond2 = items[v4].IncomePerSecond
		local v5 = incomePerSecond2 == incomePerSecond and 0
			or (v2.Income - incomePerSecond) / (incomePerSecond2 - incomePerSecond)

		for _, v6 in {
			{ v3, 1 - v5 },
			{ v4, v5 }
		} do
			local item = items[v6[1]]
			item.HatchWeight = (item.HatchWeight or 1 / math.sqrt(item.IncomePerSecond)) + v6[2] / math.sqrt(v2.Income)
		end
	end
end

function v:migrate(p)
	if type(self.GodlyRosterVersion) == "number" and self.GodlyRosterVersion >= v.Version then
		return 0
	end

	local normalized = PetIndexRules.normalize(self.PetIndex, self.Pets, p)
	local petIndex = { Unlocked = {}, Claimed = {}, RewardOverrides = {} }

	for k in normalized.Unlocked do
		local v2 = v.Moved[k]
		local v3

		if v2 then
			v3 = v.closest(k, p, "Default")
		else
			v3 = k
		end

		petIndex.Unlocked[v3] = true

		if normalized.Claimed[k] then
			petIndex.Claimed[v3] = true
		elseif p[k] then
			local rewardOverride = normalized.RewardOverrides[k]

			if not rewardOverride then
				local reward = PetIndexRules.reward
				local v4

				if v2 then
					v4 = { Rarity = v2.Rarity, IncomePerSecond = v2.Income }
				else
					v4 = p[k]
				end

				rewardOverride = reward(v4)
			end

			local v4 = petIndex.RewardOverrides[v3] or { Cash = 0, DigPower = 0 }
			v4.Cash += rewardOverride.Cash
			v4.DigPower += rewardOverride.DigPower
			petIndex.RewardOverrides[v3] = v4
		end
	end

	for k in petIndex.RewardOverrides do
		petIndex.Claimed[k] = nil
	end

	self.PetIndex = petIndex
	local count = 0

	for _, v2 in { "Pets", "IncubatingEggs" } do
		if type(self[v2]) ~= "table" then
			continue
		end

		for _, v3 in self[v2] do
			if not (type(v3) == "table" and v.Moved[v3.Species]) then
				continue
			end

			v3.Species = v.closest(v3.Species, p, v3.Variant)
			count += 1
		end
	end

	self.GodlyRosterVersion = v.Version
	return count
end

for _, list in v.Moved do
	table.freeze(list)
end

table.freeze(v.Moved)
return table.freeze(v)