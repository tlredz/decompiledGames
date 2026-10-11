local ProgressionMath

if script then
	ProgressionMath = require(script.Parent.ProgressionMath)
else
	ProgressionMath = require("./ProgressionMath")
end

local EconomyConfig

if script then
	EconomyConfig = require(script.Parent.EconomyConfig)
else
	EconomyConfig = require("./EconomyConfig")
end

local MaterialSaveData

if script then
	MaterialSaveData = require(script.Parent.MaterialSaveData)
else
	MaterialSaveData = require("./MaterialSaveData")
end

return {
	normalize = function(state)
		local dirt = math.min(1000000000, ProgressionMath.balance(state.Dirt))
		local v = state.DirtUnitVersion == 1
		local v2

		if state.DirtValue == nil then
			v2 = dirt * (not v and 1 or EconomyConfig.DirtSellPrice)
		else
			v2 = ProgressionMath.balance(state.DirtValue)
		end

		if not v then
			dirt = math.ceil(dirt / 27)
		end

		state.Dirt = dirt
		state.DirtValue = not (dirt > 0) and 0 or v2
		state.DirtUnitVersion = 1
		MaterialSaveData.normalize(state)
	end
}