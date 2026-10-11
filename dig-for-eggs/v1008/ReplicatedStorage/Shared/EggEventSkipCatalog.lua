local EggCatalog

if script then
	EggCatalog = require(script.Parent.EggCatalog)
else
	EggCatalog = require("./EggCatalog")
end

local v = { RemoteName = "SkipEggEvent", MaxDistance = 250, Products = {} }
local v2 = { 3712408846, 3712409120, 3712409141, 3712409162, 3712409540, 3712409566, 3712409696 }

for k, robux in { 19, 29, 49, 79, 129, 199, 299 } do
	local tier = k + 3
	local eggId = EggCatalog.Tiers[tier][1]
	v.Products[eggId] = table.freeze({
		Kind = "EggEventSkip",
		EggId = eggId,
		Tier = tier,
		Name = "Skip Event Egg - " .. EggCatalog.Types[eggId].Rarity,
		ProductId = v2[k],
		Robux = robux
	})
end

function v.find(value)
	if type(value) ~= "number" or value <= 0 then
		return nil
	end

	for _, product in v.Products do
		if product.ProductId == value then
			return product
		end
	end

	return nil
end

function v.matches(instance, p, value)
	return instance ~= nil
		and v.Products[p] ~= nil
		and type(value) == "number"
		and instance:GetAttribute("EggId") == p
		and instance:GetAttribute("Generation") == value
end

table.freeze(v.Products)
return table.freeze(v)