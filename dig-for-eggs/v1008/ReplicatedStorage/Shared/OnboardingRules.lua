local OnboardingConfig = require(script.Parent.OnboardingConfig)
local OnboardingRules = {}

local function hasItems(options)
	for _, v in options or {} do
		if type(v) == "table" or type(v) == "number" and v > 0 then
			return true
		end
	end

	return false
end

function OnboardingRules.new(data)
	local v = data.MiningStats and (data.MiningStats.Blocks or 0) > 0 and true
		or hasItems(data.Pets)
		or hasItems(data.Eggs)
		or hasItems(data.IncubatingEggs)
		or hasItems(data.Artifacts)
		or (data.Currencies.DigPower or 1) > 1
		or (data.Currencies.Cash or 0) > 0
		or (data.Dirt or 0) > 0
		or hasItems(data.Materials)
		or (data.PlotLevel or 1) > 1
		or (data.TrainingLevel or 1) > 1
		or (data.ShovelLevel or 1) > 1
		or data.FirstEggCollected == true

	for k, v2 in data.Shovels and data.Shovels.Owned or {} do
		if k ~= "Basic" and v2 then
			v = true
		end
	end

	return {
		Version = OnboardingConfig.Version,
		Stage = v and "Done" or "Egg",
		Legacy = v == true,
		Facts = v and {} or { Ready = true },
		TrainingTicks = 0,
		FunnelFacts = v and {} or { Ready = os.time() },
		GuideViews = {}
	}
end

function OnboardingRules:reconcile(data)
	if self.Legacy or self.Stage == "Done" then
		return
	end

	local facts = self.Facts

	if hasItems(data.Eggs) then
		facts.Egg = true
	end

	if hasItems(data.IncubatingEggs) then
		facts.Egg = true
		facts.Planted = true
	end

	if hasItems(data.Pets) then
		facts.Egg = true
		facts.Planted = true
		facts.Hatched = true
	end

	if hasItems(data.Artifacts) then
		facts.Treasure = true
	end

	for k, v in data.Shovels and data.Shovels.Owned or {} do
		if k ~= "Basic" and v then
			facts.Upgraded = true
		end
	end

	if not facts.Egg then
		self.Stage = "Egg"
		return
	end

	if not facts.Planted then
		self.Stage = "Plant"
		return
	end

	if not facts.Hatched then
		self.Stage = "Hatch"
		return
	end

	if not facts.Trained then
		self.Stage = "Train"
		return
	end

	if not facts.Treasure then
		self.Stage = "Treasure"
		return
	end

	if not facts.Sold then
		self.Stage = "Sell"
		return
	end

	if not facts.Upgraded then
		self.Stage = "Upgrade"
		return
	end

	self.Stage = "Done"
	facts.Complete = true
end

function OnboardingRules:event(p, data)
	if self.Legacy then
		return
	end

	local facts = self.Facts

	if p == "Mined" and data.Dirt then
		facts.Dirt = true
	end

	if p == "LootCollected" then
		if data.Kind == "Egg" then
			facts.Egg = true
		elseif data.Kind == "Artifact" then
			facts.Treasure = true
		end
	elseif p == "EggPlanted" then
		facts.Planted = true
	elseif p == "PetHatched" then
		facts.Hatched = true
	elseif p == "Trained" and self.Stage == "Train" and data.Gain > 0 then
		self.TrainingTicks = math.min(OnboardingConfig.TrainingTicks, self.TrainingTicks + 1)
		facts.Trained = self.TrainingTicks >= OnboardingConfig.TrainingTicks
	elseif p == "TreasureSold" and data.Cash > 0 then
		facts.Sold = true
	elseif p == "ShopOpened" and data.Shop == "SellLoot" then
		facts.SellApproached = true
	elseif p == "ShovelBought" then
		facts.Upgraded = true
	end
end

function OnboardingRules.destinationReached(data)
	local v = ({
		Egg = "Mine",
		Plant = "Plot",
		Hatch = "Planted",
		Train = "Hatched",
		Treasure = "MineAgain",
		Sell = "SellApproached",
		Upgrade = "Sold"
	})[data.Stage]
	return v ~= nil and (data.Facts[v] == true or (data.FunnelFacts or {})[v] ~= nil)
end

function OnboardingRules.steps(p)
	if p.Version == 1 then
		return OnboardingConfig.LegacySteps
	end

	if p.Version == 2 then
		return OnboardingConfig.V2Steps
	end

	return OnboardingConfig.Steps
end

function OnboardingRules.completedSteps(data)
	if data.Version ~= 1 and data.FunnelEnabled == false then
		return 0
	end

	local v = 0
	local facts

	if data.Version == 1 then
		facts = data.Facts
	else
		facts = data.FunnelFacts or {}
	end

	for k, v2 in OnboardingRules.steps(data) do
		if not facts[v2.Key] then
			break
		end

		v = k
	end

	return v
end

return OnboardingRules