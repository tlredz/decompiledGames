local parent = script.Parent.Parent
require(parent.PubTypes)
local logError = require(parent.Logging.logError)
local xtypeof = require(parent.Utility.xtypeof)

local function Out(p: string)
	return {
		type = "SpecialKey",
		kind = "Out",
		stage = "observer",
		apply = function(_, object, instance, list)
			local success, propertyChangedSignal = pcall(instance.GetPropertyChangedSignal, instance, p)

			if not success then
				logError("invalidOutProperty", nil, instance.ClassName, p)
				return
			end

			if xtypeof(object) ~= "State" or object.kind ~= "Value" then
				logError("invalidOutType")
				return
			end

			object:set(instance[p])
			table.insert(list, propertyChangedSignal:Connect(function()
				object:set(instance[p])
			end))
			table.insert(list, function()
				object:set(nil)
			end)
		end
	}
end

return Out