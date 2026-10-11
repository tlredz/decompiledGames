local parent = script.Parent.Parent
require(parent.Types)
local External = require(parent.External)
local doCleanup = require(parent.Memory.doCleanup)
local For = require(parent.State.For)
local Value = require(parent.State.Value)
local Computed = require(parent.State.Computed)
require(parent.State.For.ForTypes)
local parseError = require(parent.Logging.parseError)
local v = {
	__index = {
		roamKeys = false,
		roamValues = true,
		invalidateInputKey = function(p)
			p._inputKeyState:set(p.inputKey)
		end,
		invalidateInputValue = function(_) end,
		useOutputPair = function(p, callback)
			return callback(p._outputKeyState), p.inputValue
		end
	}
}

local function SubObject(maybeScope, inputKey, inputValue, processor)
	local v2 = {
		maybeScope = maybeScope,
		inputKey = inputKey,
		inputValue = inputValue,
		_inputKeyState = Value(maybeScope, inputKey),
		_processor = processor
	}
	v2._outputKeyState = Computed(maybeScope, function(callback, list)
		local v3 = callback(v2._inputKeyState)
		local success, result = xpcall(v2._processor, parseError, callback, list, v3)

		if success then
			return result
		end

		result.context = `while processing key {tostring(v3)}`
		External.logErrorNonFatal("callbackError", result)
		doCleanup(list)
		table.clear(list)
		return nil
	end)
	return (setmetatable(v2, v))
end

local function ForKeys(p, callback, callback2, p2)
	if typeof(callback) == "function" then
		External.logError(
			"scopeMissing",
			nil,
			"ForKeys",
			"myScope:ForKeys(inputTable, function(scope, use, key) ... end)"
		)
	elseif p2 ~= nil then
		External.logWarn("destructorRedundant", "ForKeys")
	end

	return For(p, callback, function(maybeScope, inputKey, inputValue)
		return (SubObject(maybeScope, inputKey, inputValue, callback2))
	end)
end

return ForKeys