local MemoryStoreService = game:GetService("MemoryStoreService")
local retryAsync = require(script.Parent.retryAsync)
local setSequentialInterval = require(script.Parent.setSequentialInterval)
local _ = { Idle = "Idle", Update = "Update", Takeover = "Takeover" }
local Loop = {}
Loop.__index = Loop

function Loop.new(id: string, updateInterval: number, updateFunction)
	local v = {
		id = id,
		_started = false,
		_mode = "Idle",
		_memoryStore = MemoryStoreService:GetSortedMap(string.format("Loop_%s", id)),
		_updateInterval = updateInterval,
		_takeoverInterval = updateInterval * 2,
		_leaderExpiration = updateInterval * 2,
		_keyExpiration = updateInterval * 3,
		_updateFunction = updateFunction,
		_clearIntervalFunction = nil
	}
	setmetatable(v, Loop)
	return v
end

function Loop:_setIntervalFunction(callback, p: number)
	if self._clearIntervalFunction then
		self._clearIntervalFunction()
	end

	self._clearIntervalFunction = setSequentialInterval(callback, p)
end

function Loop:_attemptTakeoverAsync()
	local flag = false
	return pcall(function()
		self._memoryStore:UpdateAsync("Info", function(state)
			flag = false
			local unixTimestamp = DateTime.now().UnixTimestamp

			if state then
				local v = state.Leader == game.JobId
				local v2 = state.LeaderExpiration < unixTimestamp

				if v or v2 then
					state.Leader = game.JobId
					state.LeaderExpiration = unixTimestamp + self._leaderExpiration
					flag = true
				end
			else
				state = {
					Leader = game.JobId,
					LastUpdate = unixTimestamp,
					LeaderExpiration = unixTimestamp + self._leaderExpiration
				}
				flag = true
			end

			if flag then
				return state
			end

			return nil
		end, self._keyExpiration)
	end) and flag
end

function Loop:_attemptUpdateAsync()
	local v, v2 = retryAsync(function()
		local lastUpdate = nil
		self._memoryStore:UpdateAsync("Info", function(state)
			lastUpdate = nil
			local unixTimestamp = DateTime.now().UnixTimestamp

			if not state or state.Leader ~= game.JobId then
				return nil
			end

			lastUpdate = state.LastUpdate
			state.LastUpdate = unixTimestamp
			state.LeaderExpiration = unixTimestamp + self._leaderExpiration
			return state
		end, self._keyExpiration)
		return lastUpdate
	end, 3, 2, 2)

	if v and v2 then
		return (retryAsync(function()
			local unixTimestamp = DateTime.now().UnixTimestamp
			self._updateFunction(unixTimestamp - v2)
		end, 3, 2, 2))
	end

	return false
end

function Loop:_releaseLeadershipAsync()
	retryAsync(function()
		self._memoryStore:UpdateAsync("Info", function(p)
			if not p or p.Leader ~= game.JobId then
				return nil
			end

			p.LeaderExpiration = 0
			return p
		end, self._keyExpiration)
	end, 3, 2, 2)
end

function Loop:_startTakeoverLoop()
	assert(self._mode ~= "Takeover", string.format("Loop '%s' is already in takeover mode!", self.id))
	self._mode = "Takeover"
	self:_setIntervalFunction(function()
		if self:_attemptTakeoverAsync() then
			self:_startUpdateLoop()
		end
	end, self._takeoverInterval)
end

function Loop:_startUpdateLoop()
	assert(self._mode ~= "Update", string.format("Loop '%s' is already in update mode!", self.id))
	self._mode = "Update"
	self:_setIntervalFunction(function()
		if not self:_attemptUpdateAsync() then
			self:_startTakeoverLoop()
		end
	end, self._updateInterval)
end

function Loop:start()
	assert(not self._started, "Loop is already started!")
	self._started = true
	game:BindToClose(function()
		if self._clearIntervalFunction then
			self._clearIntervalFunction()
		end

		if self._mode == "Update" then
			self:_releaseLeadershipAsync()
		end
	end)
	self:_startTakeoverLoop()
end

return Loop