local parent = script.Parent.Parent
require(parent.Types)
local External = require(parent.External)
local checkLifetime = require(parent.Memory.checkLifetime)
local depend = require(parent.Graph.depend)
local change = require(parent.Graph.change)
local evaluate = require(parent.Graph.evaluate)
local castToState = require(parent.State.castToState)
local peek = require(parent.State.peek)
local ExternalTime = require(parent.Animation.ExternalTime)
local Stopwatch = require(parent.Animation.Stopwatch)
local packType = require(parent.Animation.packType)
local unpackType = require(parent.Animation.unpackType)
local springCoefficients = require(parent.Animation.springCoefficients)
local nicknames = require(parent.Utility.nicknames)
local v = { type = "State", kind = "Spring", timeliness = "eager" }
local frozen = table.freeze({ __index = v })

local function Spring(scope, goal, value, value2)
	local now = os.clock()

	if typeof(scope) ~= "table" or castToState(scope) ~= nil then
		External.logError("scopeMissing", nil, "Springs", "myScope:Spring(goalState, speed, damping)")
	end

	local v2 = castToState(goal)
	local stopwatch

	if v2 ~= nil then
		stopwatch = Stopwatch(scope, ExternalTime(scope))
		stopwatch:unpause()
	end

	local speed = value or 10
	local damping = value2 or 1
	local object = setmetatable({
		createdAt = now,
		dependencySet = {},
		dependentSet = {},
		lastChange = nil,
		scope = scope,
		validity = "invalid",
		_activeDamping = -1,
		_activeGoal = nil,
		_activeLatestP = {},
		_activeLatestV = {},
		_activeNumSprings = 0,
		_activeSpeed = -1,
		_activeStartP = {},
		_activeStartV = {},
		_activeTargetP = {},
		_activeType = "",
		_damping = damping,
		_EXTREMELY_DANGEROUS_usedAsValue = peek(goal),
		_goal = goal,
		_speed = speed,
		_stopwatch = stopwatch
	}, frozen)

	local function fn()
		object.scope = nil

		for k in pairs(object.dependencySet) do
			k.dependentSet[object] = nil
		end
	end

	object.oldestTask = fn
	nicknames[object.oldestTask] = "Spring"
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

	local v3 = castToState(speed)

	if v3 ~= nil then
		checkLifetime.bOutlivesA(
			scope,
			object.oldestTask,
			v3.scope,
			v3.oldestTask,
			checkLifetime.formatters.parameter,
			"speed"
		)
	end

	local v4 = castToState(damping)

	if v4 ~= nil then
		checkLifetime.bOutlivesA(
			scope,
			object.oldestTask,
			v4.scope,
			v4.oldestTask,
			checkLifetime.formatters.parameter,
			"damping"
		)
	end

	evaluate(object, true)
	return object
end

function v:addVelocity(p)
	evaluate(self, false)
	local typeName = typeof(p)

	if typeName ~= self._activeType then
		External.logError("springTypeMismatch", nil, typeName, self._activeType)
	end

	local activeStartV = unpackType(p, typeName)

	for k, v2 in self._activeLatestV do
		activeStartV[k] += v2
	end

	self._activeStartP = table.clone(self._activeLatestP)
	self._activeStartV = activeStartV
	self._stopwatch:zero()
	self._stopwatch:unpause()
	change(self)
end

function v.get(_)
	return External.logError("stateGetWasRemoved")
end

function v:setPosition(p)
	evaluate(self, false)
	local typeName = typeof(p)

	if typeName ~= self._activeType then
		External.logError("springTypeMismatch", nil, typeName, self._activeType)
	end

	self._activeStartP = unpackType(p, typeName)
	self._activeStartV = table.clone(self._activeLatestV)
	self._stopwatch:zero()
	self._stopwatch:unpause()
	change(self)
end

function v:setVelocity(p)
	evaluate(self, false)
	local typeName = typeof(p)

	if typeName ~= self._activeType then
		External.logError("springTypeMismatch", nil, typeName, self._activeType)
	end

	self._activeStartP = table.clone(self._activeLatestP)
	self._activeStartV = unpackType(p, typeName)
	self._stopwatch:zero()
	self._stopwatch:unpause()
	change(self)
end

function v:_evaluate()
	local v2 = castToState(self._goal)

	if v2 == nil then
		self._EXTREMELY_DANGEROUS_usedAsValue = self._goal
		return false
	end

	local activeGoal = peek(v2)

	if activeGoal ~= activeGoal then
		External.logWarn("springNanGoal")
		return false
	end

	local typeName = typeof(activeGoal)
	local v3 = typeName ~= self._activeType
	local stopwatch = self._stopwatch
	local currentStopwatch = peek(stopwatch)
	depend(self, stopwatch)
	local EXTREMELY_DANGEROUS_usedAsValue = self._EXTREMELY_DANGEROUS_usedAsValue
	local v4

	if v3 then
		v4 = activeGoal
	elseif currentStopwatch <= 0 then
		v4 = EXTREMELY_DANGEROUS_usedAsValue
	else
		local v5, v6, v7, v8 = springCoefficients(currentStopwatch, self._activeDamping, self._activeSpeed)
		local v9 = false

		for i = 1, self._activeNumSprings do
			local v10 = self._activeStartP[i]
			local v11 = self._activeTargetP[i]
			local v12 = self._activeStartV[i]
			local v13 = v10 - v11
			local v14 = v13 * v5 + v12 * v6
			local v15 = v13 * v7 + v12 * v8

			if v14 ~= v14 or v15 ~= v15 then
				External.logWarn("springNanMotion")
				v14 = 0
				v15 = 0
			end

			v9 = math.abs(v14) > 0.00001 or math.abs(v15) > 0.00001 or v9
			local v16 = v14 + v11
			self._activeLatestP[i] = v16
			self._activeLatestV[i] = v15
		end

		if not v9 then
			for i = 1, self._activeNumSprings do
				self._activeLatestP[i] = self._activeTargetP[i]
			end
		end

		v4 = packType(self._activeLatestP, self._activeType)
	end

	local speed = peek(self._speed)
	local damping = peek(self._damping)

	if v3 or activeGoal ~= self._activeGoal or speed ~= self._activeSpeed or damping ~= self._activeDamping then
		self._activeTargetP = unpackType(activeGoal, typeName)
		self._activeNumSprings = #self._activeTargetP

		if v3 then
			self._activeStartP = table.clone(self._activeTargetP)
			self._activeLatestP = table.clone(self._activeTargetP)
			self._activeStartV = table.create(self._activeNumSprings, 0)
			self._activeLatestV = table.create(self._activeNumSprings, 0)
		else
			self._activeStartP = table.clone(self._activeLatestP)
			self._activeStartV = table.clone(self._activeLatestV)
		end

		self._activeType = typeName
		self._activeGoal = activeGoal
		self._activeDamping = damping
		self._activeSpeed = speed
		stopwatch:zero()
		stopwatch:unpause()
	end

	self._EXTREMELY_DANGEROUS_usedAsValue = v4
	return EXTREMELY_DANGEROUS_usedAsValue ~= v4
end

table.freeze(v)
return Spring