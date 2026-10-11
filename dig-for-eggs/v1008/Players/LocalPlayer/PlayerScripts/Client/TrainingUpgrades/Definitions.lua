local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local TrainingUpgradeConfig = require(Shared.TrainingUpgradeConfig)
local PlotUpgradeConfig = require(Shared.PlotUpgradeConfig)
local DigPowerMultiplierConfig = require(Shared.DigPowerMultiplierConfig)
local VerificationRules = require(Shared.VerificationRules)
local RebirthConfig = require(Shared.RebirthConfig)
local ProductCatalog = require(Shared.ProductCatalog)
local PetDefinitions = require(script.Parent.PetDefinitions)
local Theme = require(script.Parent.Parent.UI.Theme)
local PlotConfig = require(Shared.PlotConfig)

local function trainingGain(instance, p)
	local training = DigPowerMultiplierConfig.training(
		p,
		instance:GetAttribute(DigPowerMultiplierConfig.Attribute),
		instance:GetAttribute("DoubleDigPower"),
		instance:GetAttribute("ShovelMultiplier")
	)
	return (math.floor(VerificationRules.trainingGain(training, instance:GetAttribute("VerifiedDigPower")) * RebirthConfig.multiplier(instance:GetAttribute("Rebirths"))))
end

local Definitions = {
	{
		Config = TrainingUpgradeConfig,
		Product = ProductCatalog.Training,
		Title = "Upgrade",
		Icon = Theme.Assets.TowerHeightIcon,
		LevelAttribute = "TrainingLevel",
		gain = function(p, p2)
			return (trainingGain(p, TrainingUpgradeConfig.gain(p2)))
		end,
		offer = function(p, p2)
			local offer = TrainingUpgradeConfig.offer(p2)

			if offer then
				offer.Gain = trainingGain(p, offer.Gain)
			end

			return offer
		end
	},
	{
		Config = PlotUpgradeConfig,
		Product = ProductCatalog.Plot,
		Title = "Upgrade Plot",
		Icon = PlotConfig.HomeIconImage,
		LevelAttribute = "PlotLevel",
		offer = function(_, p)
			return PlotUpgradeConfig.offer(p)
		end
	}
}

for _, petDefinition in PetDefinitions do
	table.insert(Definitions, petDefinition)
end

return Definitions