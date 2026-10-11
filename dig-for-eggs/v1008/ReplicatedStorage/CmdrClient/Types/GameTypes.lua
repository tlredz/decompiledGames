local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local EggCatalog = require(Shared.EggCatalog)
local AnimalCatalog = require(Shared.AnimalCatalog)
local AnimalVariants = require(Shared.AnimalVariants)
local PlotUpgradeConfig = require(Shared.PlotUpgradeConfig)
local AdminCommandRules = require(Shared.AdminCommandRules)
return function(registry)
	local v = {}
	local v2 = {}

	for _, v3 in EggCatalog.Order do
		local v4 = EggCatalog.Types[v3].Name:gsub(" Egg$", ""):gsub("^Huge ", "Huge__"):gsub("^Titanic ", "Titanic__")
		table.insert(v, v4)
		v2[v4] = v3

		if v4 == v3 then
			continue
		end

		table.insert(v, v3)
		v2[v3] = v3
	end

	local enumType = registry.Cmdr.Util.MakeEnumType("egg type", v)
	local parse = enumType.Parse

	function enumType.Parse(p)
		return v2[parse(p)]
	end

	registry:RegisterType("eggType", enumType)
	local v3 = {}

	for k in AnimalCatalog do
		table.insert(v3, k)
	end

	table.sort(v3)
	registry:RegisterType("animalType", registry.Cmdr.Util.MakeEnumType("animal", v3))
	registry:RegisterType("animalVariant", registry.Cmdr.Util.MakeEnumType("animal variant", AnimalVariants.Order))

	local function integerType(p)
		return {
			Transform = function(p2)
				return (tonumber(p2))
			end,
			Validate = function(p2)
				return AdminCommandRules.integer(p2, 1, p), `Enter a whole number from 1 to {p}.`
			end,
			Parse = function(p2)
				return p2
			end
		}
	end

	registry:RegisterType("grantAmount", (integerType(AdminCommandRules.MaxAmount)))
	registry:RegisterType("cashAmount", {
		Transform = function(p)
			return (tonumber(p))
		end,
		Validate = function(p)
			return AdminCommandRules.cashAmount(p), AdminCommandRules.CashAmountError
		end,
		Parse = function(p)
			return p
		end
	})
	registry:RegisterType("plotLevel", (integerType(PlotUpgradeConfig.MaxLevel)))
	registry:RegisterType("powerAmount", {
		Transform = function(p)
			return (tonumber(p))
		end,
		Validate = function(p)
			return AdminCommandRules.powerAmount(p), AdminCommandRules.PowerAmountError
		end,
		Parse = function(p)
			return p
		end
	})
end