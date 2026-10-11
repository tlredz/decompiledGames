local parent = script.Parent.Parent
require(parent.Types)
local useDependency = require(parent.Dependencies.useDependency)
local initDependency = require(parent.Dependencies.initDependency)
local updateAll = require(parent.Dependencies.updateAll)
local isSimilar = require(parent.Utility.isSimilar)
local v = {}
local v2 = { __index = v }
local v3 = { __mode = "k" }

function v:get(flag: boolean?)
	if flag ~= false then
		useDependency(self)
	end

	return self._value
end

function v:set(p, flag: boolean?)
	local value = self._value

	if flag or not isSimilar(value, p) then
		self._value = p
		updateAll(self)
	end
end

local function Value(p)
	local self = setmetatable({
		type = "State",
		kind = "Value",
		dependentSet = setmetatable({}, v3),
		_value = p
	}, v2)
	initDependency(self)
	return self
end

return Value