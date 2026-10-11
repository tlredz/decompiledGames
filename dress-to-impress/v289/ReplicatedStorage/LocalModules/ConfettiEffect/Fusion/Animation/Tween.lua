local parent = script.Parent.Parent
require(parent.PubTypes)
require(parent.Types)
local TweenScheduler = require(parent.Animation.TweenScheduler)
local useDependency = require(parent.Dependencies.useDependency)
local initDependency = require(parent.Dependencies.initDependency)
local logError = require(parent.Logging.logError)
local logErrorNonFatal = require(parent.Logging.logErrorNonFatal)
local xtypeof = require(parent.Utility.xtypeof)
local v = {}
local v2 = { __index = v }
local v3 = { __mode = "k" }

function v:get(flag: boolean?)
	if flag ~= false then
		useDependency(self)
	end

	return self._currentValue
end

function v:update()
	local nextValue = self._goalState:get(false)

	if nextValue == self._nextValue and not self._currentlyAnimating then
		return false
	end

	local tweenInfo = self._tweenInfo

	if self._tweenInfoIsState then
		tweenInfo = tweenInfo:get()
	end

	if typeof(tweenInfo) ~= "TweenInfo" then
		logErrorNonFatal("mistypedTweenInfo", nil, (typeof(tweenInfo)))
		return false
	end

	self._prevValue = self._currentValue
	self._nextValue = nextValue
	self._currentTweenStartTime = os.clock()
	self._currentTweenInfo = tweenInfo
	local v4 = tweenInfo.DelayTime + tweenInfo.Time

	if tweenInfo.Reverses then
		v4 += tweenInfo.Time
	end

	self._currentTweenDuration = v4 * (tweenInfo.RepeatCount + 1)
	TweenScheduler.add(self)
	return false
end

local function Tween(goalState, tweenInfo)
	local v4 = goalState:get(false)

	if tweenInfo == nil then
		tweenInfo = TweenInfo.new()
	end

	local dependencySet = { [goalState] = true }
	local tweenInfoIsState = xtypeof(tweenInfo) == "State"

	if tweenInfoIsState then
		dependencySet[tweenInfo] = true
	end

	local v5

	if tweenInfoIsState then
		v5 = tweenInfo:get()
	else
		v5 = tweenInfo
	end

	if typeof(v5) ~= "TweenInfo" then
		logError("mistypedTweenInfo", nil, (typeof(v5)))
	end

	local object = setmetatable({
		type = "State",
		kind = "Tween",
		dependencySet = dependencySet,
		dependentSet = setmetatable({}, v3),
		_goalState = goalState,
		_tweenInfo = tweenInfo,
		_tweenInfoIsState = tweenInfoIsState,
		_prevValue = v4,
		_nextValue = v4,
		_currentValue = v4,
		_currentTweenInfo = tweenInfo,
		_currentTweenDuration = 0,
		_currentTweenStartTime = 0,
		_currentlyAnimating = false
	}, v2)
	initDependency(object)
	goalState.dependentSet[object] = true
	return object
end

return Tween