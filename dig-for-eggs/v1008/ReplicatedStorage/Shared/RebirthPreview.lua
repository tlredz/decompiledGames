local module = require(not script and "./PetCollectionRules" or script.Parent.PetCollectionRules)
local module2 = require(not script and "./AnimalCatalog" or script.Parent.AnimalCatalog)
local module3 = require(not script and "./AnimalVariants" or script.Parent.AnimalVariants)
local module4 = require(not script and "./PetIncomeTotal" or script.Parent.PetIncomeTotal)
local module5 = require(not script and "./PassBenefits" or script.Parent.PassBenefits)
local module6 = require(not script and "./RebirthConfig" or script.Parent.RebirthConfig)
return function(p)
	local clone = table.clone(p)
	clone.PlotLevel = 1
	clone.BoothUpgrades = {}
	local best = module.best(clone, module2, module3)
	return module4(
			clone.Pets or {},
			module2,
			module3,
			1e999,
			best,
			0,
			module5.owned(clone.Passes, "MoneyPass"),
			clone.VerificationClaims,
			module6.count(clone.Rebirths) + 1
		)
		or 0
end