local parent = script.Parent.Parent
require(parent.Types)
local External = require(parent.External)
local For = require(parent.State.For)
local Value = require(parent.State.Value)
local Computed = require(parent.State.Computed)
require(parent.State.For.ForTypes)
local parseError = require(parent.Logging.parseError)
local doCleanup = require(parent.Memory.doCleanup)
local v = {
	__index = {
		roamKeys = false,
		roamValues = false,
		invalidateInputKey = function(p)
			p._inputKeyState:set(p.inputKey)
		end,
		invalidateInputValue = function(p)
			p._inputValueState:set(p.inputValue)
		end,
		useOutputPair = function(p, callback)
			local v = callback(p._outputPairState)
			return v.key, v.value
		end
	}
}

local function SubObject(maybeScope, inputKey, inputValue, processor)
	local v2 = {
		maybeScope = maybeScope,
		inputKey = inputKey,
		inputValue = inputValue,
		_inputKeyState = Value(maybeScope, inputKey),
		_inputValueState = Value(maybeScope, inputValue),
		_processor = processor
	}
	v2._outputPairState = Computed(maybeScope, function(callback, list)
		local v3 = callback(v2._inputKeyState)
		local v4 = callback(v2._inputValueState)
		local success, result, v5 = xpcall(v2._processor, parseError, callback, list, v3, v4)

		if success then
			return { key = result, value = v5 }
		end

		result.context = `while processing key {tostring(v4)} and value {tostring(v4)}`
		External.logErrorNonFatal("callbackError", result)
		doCleanup(list)
		table.clear(list)
		return { key = nil, value = nil }
	end)
	return (setmetatable(v2, v))
end

local function ForPairs(p, callback, callback2, p2)
	if typeof(callback) == "function" then
		External.logError(
			"scopeMissing",
			nil,
			"ForPairs",
			"myScope:ForPairs(inputTable, function(scope, use, key, value) ... end)"
		)
	elseif p2 ~= nil then
		External.logWarn("destructorRedundant", "ForPairs")
	end

	return For(p, callback, function(maybeScope, inputKey, inputValue)
		return (SubObject(maybeScope, inputKey, inputValue, callback2))
	end)
end

return ForPairs