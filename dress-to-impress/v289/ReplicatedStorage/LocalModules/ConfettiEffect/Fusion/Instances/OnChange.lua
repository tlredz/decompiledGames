local parent = script.Parent.Parent
require(parent.PubTypes)
local logError = require(parent.Logging.logError)

local function OnChange(p: string)
	return {
		type = "SpecialKey",
		kind = "OnChange",
		stage = "observer",
		apply = function(_, callback, instance, connections)
			local success, propertyChangedSignal = pcall(instance.GetPropertyChangedSignal, instance, p)

			if not success then
				logError("cannotConnectChange", nil, instance.ClassName, p)
			elseif typeof(callback) == "function" then
				table.insert(connections, propertyChangedSignal:Connect(function()
					callback(instance[p])
				end))
			else
				logError("invalidChangeHandler", nil, p)
			end
		end
	}
end

return OnChange