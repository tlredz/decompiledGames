local OnboardingConfig = require(script.Parent.OnboardingConfig)
local OnboardingTelemetry = {
	enabled = function(data)
		if data then
			if data.Version >= 2 and data.Version <= OnboardingConfig.Version then
				data = not data.Legacy and data.FunnelEnabled ~= false
			else
				data = false
			end
		end

		return data
	end
}

function OnboardingTelemetry:mark(p, p2)
	if not OnboardingTelemetry.enabled(self) then
		return
	end

	self.FunnelFacts = self.FunnelFacts or {}

	if self.FunnelFacts[p] == nil then
		self.FunnelFacts[p] = p2
	end
end

function OnboardingTelemetry:guide(value, p)
	if not OnboardingTelemetry.enabled(self) or type(value) ~= "string" then
		return false
	end

	local guideStage = OnboardingConfig.GuideStages[value]

	if not (guideStage and guideStage[self.Stage]) then
		return false
	end

	self.GuideViews = self.GuideViews or {}
	local formatted = `{self.Stage}/{value}`

	if self.GuideViews[formatted] ~= nil then
		return false
	end

	self.GuideViews[formatted] = p
	return true
end

function OnboardingTelemetry.event(data, p, data2, p2)
	if not OnboardingTelemetry.enabled(data) then
		return
	end

	local function mark(p3) -- 25 equivalent calls inferred from this helper
		OnboardingTelemetry.mark(data, p3, p2)
	end

	if p == "DigHit" then
		local v = ({ Dirt = "DirtHit", Egg = "EggHit", Artifact = "TreasureHit" })[data2.Kind]

		if v then
			mark(v) -- inferred equivalent call
		end
	elseif p == "Mined" then
		mark("Mine") -- inferred equivalent call

		if data2.Dirt then
			mark("Dirt") -- inferred equivalent call
		end

		if data.Facts.Trained then
			mark("MineAgain") -- inferred equivalent call
		end
	elseif p == "LootCollected" then
		if data2.Kind == "Egg" then
			mark("Egg") -- inferred equivalent call
		elseif data2.Kind == "Artifact" then
			mark("Treasure") -- inferred equivalent call
		end
	elseif p == "EggPlantRequested" then
		mark("EggEquipped") -- inferred equivalent call
		mark("PlantRequested") -- inferred equivalent call
	elseif p == "EggPlanted" then
		mark("Planted") -- inferred equivalent call
	elseif p == "EggReady" then
		mark("EggReady") -- inferred equivalent call
	elseif p == "HatchStarted" then
		mark("HatchStarted") -- inferred equivalent call
	elseif p == "PetHatched" then
		mark("Hatched") -- inferred equivalent call
	elseif p == "TrainingEntered" and data.Stage == "Train" then
		mark("TrainingEntered") -- inferred equivalent call
	elseif p == "Trained" and data.Stage == "Train" and data2.Gain > 0 then
		mark("TrainingEntered") -- inferred equivalent call
		mark(`Training{math.min(OnboardingConfig.TrainingTicks, data.TrainingTicks + 1)}`) -- inferred equivalent call
	elseif p == "ShopOpened" then
		if data2.Shop == "SellLoot" then
			mark("SellApproached") -- inferred equivalent call
			mark("SellOpened") -- inferred equivalent call
		elseif data2.Shop == "Shovels" then
			mark("ShovelApproached") -- inferred equivalent call
			mark("ShovelOpened") -- inferred equivalent call
		end
	elseif p == "SellRequested" then
		mark("SellApproached") -- inferred equivalent call
		mark("SellRequested") -- inferred equivalent call
	elseif p == "TreasureSold" and data2.Cash > 0 then
		mark("Sold") -- inferred equivalent call
	elseif p == "ShovelRequested" then
		mark("ShovelApproached") -- inferred equivalent call
		mark("ShovelRequested") -- inferred equivalent call
	elseif p == "ShovelBought" then
		mark("Upgraded") -- inferred equivalent call
	end
end

return OnboardingTelemetry