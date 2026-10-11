local AnimalCatalog

if script then
	AnimalCatalog = require(script.Parent.AnimalCatalog)
else
	AnimalCatalog = require("./AnimalCatalog")
end

local PetIndexRules

if script then
	PetIndexRules = require(script.Parent.PetIndexRules)
else
	PetIndexRules = require("./PetIndexRules")
end

local v = { Depth = 100, Species = 10 }

function v.eligible(data)
	local unlocked = (data.PetIndex or {}).Unlocked or {}
	local index = table.find(PetIndexRules.Order, "Legendary")
	local count = 0
	local legendaryDiscovery = false

	for k, v2 in unlocked do
		local v3 = AnimalCatalog[k]

		if not (v2 == true and v3) then
			continue
		end

		count += 1
		local index2 = table.find(PetIndexRules.Order, v3.Rarity)

		if index2 and index <= index2 then
			legendaryDiscovery = true
		end
	end

	local facts = (data.Onboarding or {}).Facts or {}
	return {
		FirstHatch = count > 0 or (((data.Analytics or {}).Hatches or 0) > 0 or facts.Hatched == true),
		DeepDigger = ((data.MiningStats or {}).BestDepth or 0) >= v.Depth,
		AnimalCollector = v.Species <= count,
		LegendaryDiscovery = legendaryDiscovery
	}
end

return table.freeze(v)