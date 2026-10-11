local parent = script.Parent.Parent
require(parent.Types)
local External = require(parent.External)
local checkLifetime = require(parent.Memory.checkLifetime)
local depend = require(parent.Graph.depend)
local evaluate = require(parent.Graph.evaluate)
local castToState = require(parent.State.castToState)
local peek = require(parent.State.peek)
local ExternalTime = require(parent.Animation.ExternalTime)
local Stopwatch = require(parent.Animation.Stopwatch)
local lerpType = require(parent.Animation.lerpType)
local getTweenRatio = require(parent.Animation.getTweenRatio)
local getTweenDuration = require(parent.Animation.getTweenDuration)
local nicknames = require(parent.Utility.nicknames)
local v = { type = "State", kind = "Tween", timeliness = "eager" }
local frozen = table.freeze({ __index = v })

local function Tween(scope, goal, p)
	local now = os.clock()

	if castToState(scope) then
		External.logError("scopeMissing", nil, "Tweens", "myScope:Tween(goalState, tweenInfo)")
	end

	local v2 = castToState(goal)
	local stopwatch

	if v2 ~= nil then
		stopwatch = Stopwatch(scope, ExternalTime(scope))
	end

	local object = setmetatable({
		createdAt = now,
		dependencySet = {},
		dependentSet = {},
		lastChange = nil,
		scope = scope,
		validity = "invalid",
		_activeDuration = nil,
		_activeElapsed = nil,
		_activeFrom = nil,
		_activeTo = nil,
		_activeTweenInfo = nil,
		_EXTREMELY_DANGEROUS_usedAsValue = peek(goal),
		_goal = goal,
		_stopwatch = stopwatch,
		_tweenInfo = p or TweenInfo.new()
	}, frozen)

	local function fn()
		object.scope = nil

		for k in pairs(object.dependencySet) do
			k.dependentSet[object] = nil
		end
	end

	object.oldestTask = fn
	nicknames[object.oldestTask] = "Tween"
	table.insert(scope, fn)

	if v2 ~= nil then
		checkLifetime.bOutlivesA(
			scope,
			object.oldestTask,
			v2.scope,
			v2.oldestTask,
			checkLifetime.formatters.animationGoal
		)
	end

	local v3 = castToState(p)

	if v3 ~= nil then
		checkLifetime.bOutlivesA(
			scope,
			object.oldestTask,
			v3.scope,
			v3.oldestTask,
			checkLifetime.formatters.parameter,
			"tween info"
		)
	end

	evaluate(object, true)
	return object
end

function v.get(_)
	return External.logError("stateGetWasRemoved")
end

function v:_evaluate()
	local v2 = castToState(self._goal)

	if v2 == nil then
		self._EXTREMELY_DANGEROUS_usedAsValue = self._goal
		return false
	end

	depend(self, v2)
	local activeTo2 = peek(v2)

	if activeTo2 ~= activeTo2 then
		External.logWarn("tweenNanGoal")
		return false
	end

	local stopwatch = self._stopwatch
	local tweenInfo = peek(self._tweenInfo)

	if
		self._activeTo ~= activeTo2
		or self._activeElapsed < self._activeDuration and self._activeTweenInfo ~= tweenInfo
	then
		self._activeDuration = getTweenDuration(tweenInfo)
		self._activeFrom = self._EXTREMELY_DANGEROUS_usedAsValue
		self._activeTo = activeTo2
		self._activeTweenInfo = tweenInfo
		stopwatch:zero()
		stopwatch:unpause()
	end

	depend(self, stopwatch)
	self._activeElapsed = peek(stopwatch)

	if
		self._activeFrom == self._activeTo
		or self._activeElapsed >= self._activeDuration
		or typeof(self._activeTo) ~= typeof(self._activeFrom)
	then
		self._activeFrom = self._activeTo
		self._activeElapsed = self._activeDuration
		stopwatch:pause()
	end

	local tweenRatio = getTweenRatio(tweenInfo, self._activeElapsed)
	local EXTREMELY_DANGEROUS_usedAsValue = self._EXTREMELY_DANGEROUS_usedAsValue
	local activeTo = lerpType(self._activeFrom, self._activeTo, tweenRatio)

	if activeTo ~= activeTo then
		External.logWarn("tweenNanMotion")
		activeTo = self._activeTo
	end

	self._EXTREMELY_DANGEROUS_usedAsValue = activeTo
	return EXTREMELY_DANGEROUS_usedAsValue ~= activeTo
end

table.freeze(v)
return Tween