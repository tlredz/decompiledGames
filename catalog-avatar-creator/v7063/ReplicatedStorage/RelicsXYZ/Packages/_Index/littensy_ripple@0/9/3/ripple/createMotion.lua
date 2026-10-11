local RunService = game:GetService("RunService")
require(script.Parent.types)
local immediate = require(script.Parent.solvers.immediate)
local linear = require(script.Parent.solvers.linear)
local spring = require(script.Parent.solvers.spring)
local tween = require(script.Parent.solvers.tween)
local intermediate = require(script.Parent.utils.intermediate)
local assign = require(script.Parent.utils.assign)
local merge = require(script.Parent.utils.merge)
local defaults = { heartbeat = RunService.Heartbeat, start = false }

local function createMotion(p, options)
	local v = merge(defaults, options or {})
	local typeName = typeof(p)
	local state = {}
	local heartbeatConnection = nil
	local v2 = {}
	local v3 = false
	local v4 = nil
	local v5 = {}
	local v6 = {}
	local v7 = 1

	for k, v8 in intermediate.to(p) do
		state[k] = { value = v8, complete = true }
	end

	local function stop() -- 1 equivalent call inferred from this helper
		if heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end
	end

	local v8 = {
		state = state,
		start = function(object)
			if heartbeatConnection then
				return stop
			end

			heartbeatConnection = v.heartbeat:Connect(function(p2)
				object:step(p2)
			end)
			return stop
		end,
		stop = stop,
		get = function()
			local v8 = {}

			for k, v9 in state do
				v8[k] = v9.value
			end

			return intermediate.from(v8, typeName)
		end,
		set = function(_, p2)
			local v8 = intermediate.to(p2)

			for k, v9 in state do
				local v10 = v8[k]

				if not v10 then
					continue
				end

				v9.value = v10
				v9.complete = false
			end
		end,
		getVelocity = function()
			local velocities = {}

			for k, v8 in state do
				velocities[k] = v8.velocity or 0
			end

			return intermediate.from(velocities, typeName)
		end,
		setVelocity = function(_, p2)
			local v8 = intermediate.to(p2)

			for k, velocity in v8 do
				local v9 = state[k]

				if not (v9 and v9.velocity) then
					continue
				end

				v9.complete = false
				v9.velocity = velocity
			end
		end,
		impulse = function(_, value)
			if type(value) == "number" then
				for _, v8 in state do
					if not v8.velocity then
						continue
					end

					v8.complete = false
					v8.velocity += value
				end
			else
				local v8 = intermediate.to(value)

				for k, v9 in v8 do
					local v10 = state[k]

					if not (v10 and v10.velocity) then
						continue
					end

					v10.complete = false
					v10.velocity += v9
				end
			end
		end,
		patch = function(_, p2)
			for k, v8 in state do
				local v9 = p2[k]

				if not v9 then
					continue
				end

				v8.complete = false
				assign(v8, v9)
			end
		end,
		to = function(_, callback)
			if type(callback) == "function" then
				for k, v8 in state do
					if v8.destructor then
						v8.destructor()
						v8.destructor = nil
					end

					v8.complete = false

					if callback(k, v8, 0) ~= false then
						v2[k] = callback
					end
				end
			else
				for k, v8 in callback do
					local v9 = state[k]

					if not v9 then
						continue
					end

					if v9.destructor then
						v9.destructor()
						v9.destructor = nil
					end

					v9.complete = false

					if v8(k, v9, 0) ~= false then
						v2[k] = v8
					end
				end
			end
		end,
		immediate = function(object, p2)
			object:to(immediate(p2))
		end,
		linear = function(object, p2, p3)
			object:to(linear(p2, p3))
		end,
		spring = function(object, p2, p3)
			object:to(spring(p2, p3))
		end,
		tween = function(object, p2, p3)
			object:to(tween(p2, p3))
		end,
		step = function(object, p2)
			for k, v8 in v2 do
				local v9 = state[k]

				if not v9 or v9.complete then
					continue
				end

				v8(k, v9, p2)
			end

			local v8 = object:get()
			local complete = object:isComplete()

			if not complete or not v3 or v4 ~= v8 then
				for _, callback in v5 do
					task.spawn(callback, v8, p2)
				end
			end

			if complete and (not v3 or v4 ~= v8) then
				for _, callback in v6 do
					task.spawn(callback, v8)
				end
			end

			v3 = complete
			v4 = v8
			return v8
		end,
		isComplete = function()
			for _, v8 in state do
				if not v8.complete then
					return false
				end
			end

			return true
		end,
		onComplete = function(_, p2)
			local v8 = v7
			v7 += 1
			v6[v8] = p2
			return function()
				v6[v8] = nil
			end
		end,
		onStep = function(_, p2)
			local v8 = v7
			v7 += 1
			v5[v8] = p2
			return function()
				v5[v8] = nil
			end
		end,
		destroy = function()
			v3 = false
			v7 = 1
			stop() -- inferred equivalent call
			table.clear(v5)
			table.clear(v6)
			table.clear(v2)

			for _, v8 in state do
				if not v8.destructor then
					continue
				end

				v8.destructor()
				v8.destructor = nil
			end
		end
	}

	if v.start then
		v8:start()
	end

	return v8
end

return createMotion