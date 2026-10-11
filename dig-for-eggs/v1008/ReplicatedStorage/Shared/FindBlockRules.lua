local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
end

local EggCatalog

if script then
	EggCatalog = require(script.Parent.EggCatalog)
else
	EggCatalog = require("./EggCatalog")
end

local ArtifactCatalog

if script then
	ArtifactCatalog = require(script.Parent.ArtifactCatalog)
else
	ArtifactCatalog = require("./ArtifactCatalog")
end

local module = require(not script and "./PetSizes" or script.Parent.PetSizes)
local EndgameConfig

if script then
	EndgameConfig = require(script.Parent.EndgameConfig)
else
	EndgameConfig = require("./EndgameConfig")
end

local module2 = require(not script and "./PotionConfig" or script.Parent.PotionConfig)
local v = { Tag = "MineFind", HealthGrowth = 30 }

function v.definition(p, p2)
	if p == "Potion" then
		return module2.Types[p2], 1
	elseif p == "Egg" then
		local kind = EggCatalog.Types[p2]
		return kind, kind and kind.Tier
	end

	if p ~= "Artifact" then
		return nil
	end

	local kind = ArtifactCatalog.Types[p2]
	return kind, kind and kind.Tier
end

function v.health(_, p)
	local v2 = math.clamp(math.floor(p), 1, #EconomyConfig.Stages)

	if v2 == 12 then
		return (math.ceil(EndgameConfig.health(EndgameConfig.TranscendentDepth) * 1.5))
	elseif v2 == 13 then
		return EndgameConfig.ZeroFinalHealth
	elseif v2 == 14 then
		return EndgameConfig.FinalHealth
	end

	local v3 = math.min(v2, 3)
	return (math.max(1, math.ceil(EconomyConfig.Stages[v3].Health * ((v3 - 1) * 0.3 + 2)) * v.HealthGrowth ^ (v2 - v3)))
end

function v.make(kind, id, p)
	local definition, v2 = v.definition(kind, id)

	if not definition then
		return nil
	end

	if kind == "Potion" then
		return { Kind = "Potion", Id = id, Health = EconomyConfig.health(p) }
	end

	return {
		Kind = kind,
		Id = id,
		Health = v.health(p, v2) * module.of(definition).HealthMultiplier
	}
end

return table.freeze(v)