local DigMaterialConfig

if script then
	DigMaterialConfig = require(script.Parent.DigMaterialConfig)
else
	DigMaterialConfig = require("./DigMaterialConfig")
end

local TrainingUpgradeConfig

if script then
	TrainingUpgradeConfig = require(script.Parent.TrainingUpgradeConfig)
else
	TrainingUpgradeConfig = require("./TrainingUpgradeConfig")
end

return table.freeze({
	layer = function(p)
		local v = math.floor((TrainingUpgradeConfig.level(p) - 1) * #DigMaterialConfig.Layers / TrainingUpgradeConfig.MaxLevel) + 1
		return DigMaterialConfig.Layers[v]
	end
})