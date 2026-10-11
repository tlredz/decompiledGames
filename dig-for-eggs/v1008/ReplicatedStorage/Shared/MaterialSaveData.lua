local MaterialCatalog

if script then
	MaterialCatalog = require(script.Parent.MaterialCatalog)
else
	MaterialCatalog = require("./MaterialCatalog")
end

local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
end

local ProgressionMath

if script then
	ProgressionMath = require(script.Parent.ProgressionMath)
else
	ProgressionMath = require("./ProgressionMath")
end

return {
	normalize = function(state)
		local v = type(state.Materials) ~= "table" and {} or state.Materials
		local dirt = state.Dirt or 0
		local materials = {}

		for _, v2 in MaterialCatalog.Order do
			local v3 = v[v2]

			if type(v3) ~= "table" then
				continue
			end

			local count = math.min(1000000000 - dirt, ProgressionMath.balance(v3.Count))

			if count <= 0 then
				continue
			end

			local v4

			if v3.Value == nil then
				v4 = count * EconomyConfig.dirtPrice(MaterialCatalog.Types[v2].MinDepth)
			else
				v4 = ProgressionMath.balance(v3.Value)
			end

			materials[v2] = { Count = count, Value = v4 }
			dirt += count
		end

		state.Materials = materials
	end
}