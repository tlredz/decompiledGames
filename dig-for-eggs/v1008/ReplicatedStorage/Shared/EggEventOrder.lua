local EggCatalog

if script then
	EggCatalog = require(script.Parent.EggCatalog)
else
	EggCatalog = require("./EggCatalog")
end

return table.freeze({
	read = function(instance)
		if not instance then
			return {}
		end

		local result = {}

		for i = 1, 3 do
			local child = instance:FindFirstChild("Slot" .. i)

			if not child then
				return {}
			end

			local eggId = child:GetAttribute("EggId")
			local spawnAt = child:GetAttribute("SpawnAt")
			local kind = EggCatalog.Types[eggId]
			local tier = kind and kind.Tier

			if not tier or type(spawnAt) ~= "number" then
				return {}
			end

			table.insert(result, {
				Slot = child,
				EggId = eggId,
				SpawnAt = spawnAt,
				Tier = tier,
				Index = i
			})
		end

		table.sort(result, function(a, b)
			if a.Tier == b.Tier then
				return a.Index < b.Index
			end

			return a.Tier < b.Tier
		end)
		return result
	end
})