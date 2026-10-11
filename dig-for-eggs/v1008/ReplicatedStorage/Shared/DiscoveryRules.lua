local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
end

local DiscoveryRules = {}

function DiscoveryRules.new()
	return { Blocks = 0, SinceEgg = 0, SinceArtifact = 0 }
end

function DiscoveryRules.revealCell(state, p)
	state.Blocks += 1
	state.SinceEgg += 1
	state.SinceArtifact += 1
	local eggChance = EconomyConfig.EggChance
	local artifactChance = EconomyConfig.ArtifactChance
	local v = state.Blocks == 5 or state.SinceEgg >= EconomyConfig.EggPity
	local v2 = state.Blocks == 2 or state.SinceArtifact >= EconomyConfig.ArtifactPity

	if v or not v2 and p < eggChance then
		state.SinceEgg = 0
		return "Egg"
	end

	if v2 or p < eggChance + artifactChance then
		state.SinceArtifact = 0
		return "Artifact"
	else
		return nil
	end
end

return DiscoveryRules