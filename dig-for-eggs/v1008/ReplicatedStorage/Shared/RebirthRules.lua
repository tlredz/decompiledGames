local module = require(not script and "./RebirthConfig" or script.Parent.RebirthConfig)
local module2 = require(not script and "./ShovelCatalog" or script.Parent.ShovelCatalog)
local module3 = require(not script and "./TrainingUpgradeConfig" or script.Parent.TrainingUpgradeConfig)
local module4 = require(not script and "./PetCollectionRules" or script.Parent.PetCollectionRules)
local module5 = require(not script and "./AnimalCatalog" or script.Parent.AnimalCatalog)
local module6 = require(not script and "./AnimalVariants" or script.Parent.AnimalVariants)
local module7 = require(not script and "./UnfathomableEggConfig" or script.Parent.UnfathomableEggConfig)
return {
	plan = function(data, value, lastSeen)
		local count = module.count(data.Rebirths)

		if type(value) ~= "number" or value ~= count then
			return nil, "Changed"
		end

		if not module.eligible(data) then
			return nil, "NotReady"
		end

		local inventory = module2.inventory(data)
		local owned = { Basic = true }
		local v = 1

		for k, tier in module2.Tiers do
			if not (tier.Kind ~= "Drill" and tier.RobuxOnly and inventory.Owned[tier.Id]) then
				continue
			end

			owned[tier.Id] = true
			v = module2.stronger(v, k)
		end

		local eggs = {}
		local clones = {}

		if data.Eggs and data.Eggs[module7.EggType] then
			eggs[module7.EggType] = data.Eggs[module7.EggType]
		end

		for k, v2 in data.IncubatingEggs or {} do
			clones[k] = table.clone(v2)
		end

		local clone = table.clone(data.Offline or {})
		clone.Pending = nil
		clone.LastSeen = lastSeen
		clone.Rate = 0
		local clone2 = table.clone(data.MiningStats or {})
		clone2.BestDepth = 0
		local v2 = {
			Rebirths = count + 1,
			RebirthUnlocked = true,
			Currencies = {
				Cash = 0,
				DigPower = data.Currencies.DigPower - module.powerRequirement(count)
			},
			TrainingLevel = 1,
			TrainingGain = module3.gain(1),
			PlotLevel = 1,
			BoothUpgrades = {},
			ShovelLevel = v,
			Shovels = { Version = 2, Owned = owned, Equipped = v },
			Artifacts = {},
			Materials = {},
			Dirt = 0,
			DirtValue = 0,
			Eggs = eggs,
			IncubatingEggs = clones,
			Gear = {},
			MoonTotem = {},
			Potions = { Counts = {}, Active = {} },
			Offline = clone,
			ResumeAutoDig = {},
			MiningStats = clone2
		}
		local clone3 = table.clone(data)

		for k, v3 in v2 do
			clone3[k] = v3
		end

		v2.EquippedPets = module4.best(clone3, module5, module6)
		return v2, "Rebirthed"
	end
}