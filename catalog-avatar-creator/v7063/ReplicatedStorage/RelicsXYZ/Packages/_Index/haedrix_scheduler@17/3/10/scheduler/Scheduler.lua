return function(p)
	local parent = script.Parent.Parent
	local ReactGlobals = require(parent.ReactGlobals)
	local Shared = require(parent.Shared)
	local describeError = Shared.describeError
	local reactFeatureFlags = Shared.ReactFeatureFlags
	local SchedulerFeatureFlags = require(script.Parent.SchedulerFeatureFlags)
	local enableSchedulerDebugging = SchedulerFeatureFlags.enableSchedulerDebugging
	local enableProfiling = SchedulerFeatureFlags.enableProfiling
	local v = p or require(script.Parent.SchedulerHostConfig)
	local requestHostCallback = v.requestHostCallback
	local requestHostTimeout = v.requestHostTimeout
	local cancelHostTimeout = v.cancelHostTimeout
	local shouldYieldToHost = v.shouldYieldToHost
	local getCurrentTime = v.getCurrentTime
	local forceFrameRate = v.forceFrameRate
	local requestPaint = v.requestPaint
	local setSchedulerFlags = v.setSchedulerFlags
	local getSchedulerFlags = v.getSchedulerFlags
	local NoYield = require(script.Parent.NoYield)
	local fn
	local fn2
	local fn3

	fn2 = function(p2, p3, p4: number)
		while true do
			local v2 = math.floor(p4 / 2)
			local v3 = p2[v2]

			if v3 == nil or not (fn(v3, p3) > 0) then
				break
			end

			p2[v2] = p3
			p2[p4] = v3
			p4 = v2
		end
	end

	fn3 = function(list, p2, p3: number)
		local v2 = #list

		while p3 < v2 do
			local v3 = p3 * 2
			local v4 = list[v3]
			local v5 = v3 + 1
			local v6 = list[v5]

			if v4 == nil or not (fn(v4, p2) < 0) then
				if v6 == nil or not (fn(v6, p2) < 0) then
					break
				end

				list[p3] = v6
				list[v5] = p2
				p3 = v5
			elseif v6 == nil or not (fn(v6, v4) < 0) then
				list[p3] = v4
				list[v3] = p2
				p3 = v3
			else
				list[p3] = v6
				list[v5] = p2
				p3 = v5
			end
		end
	end

	fn = function(p2, p3)
		local v2 = p2.sortIndex - p3.sortIndex

		if v2 == 0 then
			return p2.id - p3.id
		end

		return v2
	end

	local SchedulerPriorities = require(script.Parent.SchedulerPriorities)
	local immediatePriority = SchedulerPriorities.ImmediatePriority
	local userBlockingPriority = SchedulerPriorities.UserBlockingPriority
	local normalPriority = SchedulerPriorities.NormalPriority
	local lowPriority = SchedulerPriorities.LowPriority
	local idlePriority = SchedulerPriorities.IdlePriority
	local SchedulerProfiling = require(script.Parent.SchedulerProfiling)
	local markTaskRun = SchedulerProfiling.markTaskRun
	local markTaskYield = SchedulerProfiling.markTaskYield
	local markTaskCompleted = SchedulerProfiling.markTaskCompleted
	local markTaskCanceled = SchedulerProfiling.markTaskCanceled
	local markTaskErrored = SchedulerProfiling.markTaskErrored
	local markSchedulerSuspended = SchedulerProfiling.markSchedulerSuspended
	local markSchedulerUnsuspended = SchedulerProfiling.markSchedulerUnsuspended
	local markTaskStart = SchedulerProfiling.markTaskStart
	local stopLoggingProfilingEvents = SchedulerProfiling.stopLoggingProfilingEvents
	local startLoggingProfilingEvents = SchedulerProfiling.startLoggingProfilingEvents
	local v2 = {}
	local v3 = {}
	local id = 1
	local v4 = false
	local v5 = nil
	local priorityLevel = normalPriority
	local v6 = false
	local v7 = false
	local flag = false
	local fn4
	local fn5

	local function advanceTimers(p2)
		local v8 = v3[1]

		while v8 ~= nil do
			if v8.callback == nil then
				local v9 = v3
				local v10 = v9[1]

				if v10 ~= nil then
					local v11 = v9[#v9]
					v9[#v9] = nil

					if v11 ~= v10 then
						v9[1] = v11
						fn3(v9, v11, 1)
					end
				end
			else
				if not (v8.startTime <= p2) then
					break
				end

				local v9 = v3
				local v10 = v9[1]

				if v10 ~= nil then
					local v11 = v9[#v9]
					v9[#v9] = nil

					if v11 ~= v10 then
						v9[1] = v11
						fn3(v9, v11, 1)
					end
				end

				v8.sortIndex = v8.expirationTime
				local v11 = v2
				local v12 = #v11 + 1
				v11[v12] = v8
				fn2(v11, v8, v12)

				if enableProfiling then
					markTaskStart(v8, p2)
					v8.isQueued = true
				end
			end

			v8 = v3[1]
		end
	end

	local fn6

	local function fn7(list) -- 4 equivalent calls inferred from this helper
		return list[1]
	end

	fn6 = function(p2)
		flag = false
		advanceTimers(p2)

		if not v7 then
			if fn7(v2) == nil then -- inferred equivalent call
				local v8 = fn7(v3) -- inferred equivalent call

				if v8 ~= nil then
					requestHostTimeout(fn6, v8.startTime - p2)
				end
			else
				v7 = true
				requestHostCallback(fn4)
			end
		end
	end

	fn4 = function(p2, p3)
		if enableProfiling then
			markSchedulerUnsuspended(p3)
		end

		v7 = false

		if flag then
			flag = false
			cancelHostTimeout()
		end

		v6 = true
		local v8 = priorityLevel
		local result, success

		if ReactGlobals.__YOLO__ then
			result = fn5(p2, p3)
			success = true
		elseif enableProfiling then
			success, result = xpcall(fn5, describeError, p2, p3)

			if not success and v5 ~= nil then
				local currentTime = getCurrentTime()
				markTaskErrored(v5, currentTime)
				v5.isQueued = false
			end
		else
			result = fn5(p2, p3)
			success = true
		end

		v5 = nil
		priorityLevel = v8
		v6 = false

		if enableProfiling then
			markSchedulerSuspended((getCurrentTime()))
		end

		if not success then
			error(result)
		end

		return result
	end

	fn5 = function(p2, p3)
		local catchYieldingInDEV = ReactGlobals.__DEV__ and reactFeatureFlags.catchYieldingInDEV
		advanceTimers(p3)
		v5 = v2[1]

		while
			v5 ~= nil
			and not (enableSchedulerDebugging and v4)
			and (not (p3 < v5.expirationTime) or p2 and not shouldYieldToHost())
		do
			local callback = v5.callback

			if typeof(callback) == "function" then
				v5.callback = nil
				priorityLevel = v5.priorityLevel
				local v8 = v5.expirationTime <= p3
				markTaskRun(v5, p3)
				local callback2

				if catchYieldingInDEV then
					callback2 = NoYield(callback, v8)
				else
					callback2 = callback(v8)
				end

				p3 = getCurrentTime()

				if typeof(callback2) == "function" then
					v5.callback = callback2
					markTaskYield(v5, p3)
				else
					if enableProfiling then
						markTaskCompleted(v5, p3)
						v5.isQueued = false
					end

					if v5 == v2[1] then
						local v9 = v2
						local v10 = v9[1]

						if v10 ~= nil then
							local v11 = v9[#v9]
							v9[#v9] = nil

							if v11 ~= v10 then
								v9[1] = v11
								fn3(v9, v11, 1)
							end
						end
					end
				end

				advanceTimers(p3)
			else
				local v8 = v2
				local v9 = v8[1]

				if v9 ~= nil then
					local v10 = v8[#v8]
					v8[#v8] = nil

					if v10 ~= v9 then
						v8[1] = v10
						fn3(v8, v10, 1)
					end
				end
			end

			v5 = v2[1]
		end

		if v5 ~= nil then
			return true
		end

		local v8 = v3[1]

		if v8 ~= nil then
			requestHostTimeout(fn6, v8.startTime - p3)
		end

		return false
	end

	return {
		unstable_ImmediatePriority = immediatePriority,
		unstable_UserBlockingPriority = userBlockingPriority,
		unstable_NormalPriority = normalPriority,
		unstable_IdlePriority = idlePriority,
		unstable_LowPriority = lowPriority,
		unstable_runWithPriority = function(p2, callback)
			if
				p2 ~= immediatePriority
				and p2 ~= userBlockingPriority
				and p2 ~= normalPriority
				and p2 ~= lowPriority
				and p2 ~= idlePriority
			then
				p2 = normalPriority
			end

			local v8 = priorityLevel
			priorityLevel = p2
			local result, success

			if ReactGlobals.__YOLO__ then
				result = callback()
				success = true
			else
				success, result = xpcall(callback, describeError)
			end

			priorityLevel = v8

			if not success then
				error(result)
			end

			return result
		end,
		unstable_next = function(callback)
			local v8

			if
				priorityLevel == immediatePriority
				or priorityLevel == userBlockingPriority
				or priorityLevel == normalPriority
			then
				v8 = normalPriority
			else
				v8 = priorityLevel
			end

			local v9 = priorityLevel
			priorityLevel = v8
			local result, success

			if ReactGlobals.__YOLO__ then
				result = callback()
				success = true
			else
				success, result = xpcall(callback, describeError)
			end

			priorityLevel = v9

			if not success then
				error(result)
			end

			return result
		end,
		unstable_scheduleCallback = function(priorityLevel2, callback, p2)
			local currentTime = getCurrentTime()
			local v8

			if typeof(p2) == "table" then
				local delay = p2.delay

				if typeof(delay) == "number" and delay > 0 then
					v8 = currentTime + delay
				else
					v8 = currentTime
				end
			else
				v8 = currentTime
			end

			local v9 = v8 + (priorityLevel2 == immediatePriority and -1 or priorityLevel2 == userBlockingPriority and 250 or priorityLevel2 == idlePriority and 1073741823 or priorityLevel2 == lowPriority and 10000 or 5000)
			local v10 = {
				id = id,
				callback = callback,
				priorityLevel = priorityLevel2,
				startTime = v8,
				expirationTime = v9,
				sortIndex = -1
			}
			id += 1

			if enableProfiling then
				v10.isQueued = false
			end

			if currentTime < v8 then
				v10.sortIndex = v8
				local v11 = v3
				local v12 = #v11 + 1
				v11[v12] = v10
				fn2(v11, v10, v12)

				if #v2 == 0 and v10 == fn7(v3) then -- inferred equivalent call
					if flag then
						cancelHostTimeout()
					else
						flag = true
					end

					requestHostTimeout(fn6, v8 - currentTime)
					return v10
				end
			else
				v10.sortIndex = v9
				local v11 = v2
				local v12 = #v11 + 1
				v11[v12] = v10
				fn2(v11, v10, v12)

				if enableProfiling then
					markTaskStart(v10, currentTime)
					v10.isQueued = true
				end

				if not (v7 or v6) then
					v7 = true
					requestHostCallback(fn4)
				end
			end

			return v10
		end,
		unstable_cancelCallback = function(p2)
			if enableProfiling and p2.isQueued then
				markTaskCanceled(p2, (getCurrentTime()))
				p2.isQueued = false
			end

			p2.callback = nil
		end,
		unstable_wrapCallback = function(callback)
			local v8 = priorityLevel
			return function(...)
				local v9 = priorityLevel
				priorityLevel = v8
				local result, success

				if ReactGlobals.__YOLO__ then
					result = callback(...)
					success = true
				else
					success, result = xpcall(callback, describeError, ...)
				end

				priorityLevel = v9

				if not success then
					error(result)
				end

				return result
			end
		end,
		unstable_getCurrentPriorityLevel = function()
			return priorityLevel
		end,
		unstable_shouldYield = shouldYieldToHost,
		unstable_requestPaint = requestPaint,
		unstable_continueExecution = function()
			v4 = false

			if not (v7 or v6) then
				v7 = true
				requestHostCallback(fn4)
			end
		end,
		unstable_pauseExecution = function()
			v4 = true
		end,
		unstable_getFirstCallbackNode = function()
			return fn7(v2) -- inferred equivalent call
		end,
		unstable_now = getCurrentTime,
		unstable_forceFrameRate = forceFrameRate,
		unstable_setSchedulerFlags = setSchedulerFlags,
		unstable_getSchedulerFlags = getSchedulerFlags,
		unstable_Profiling = enableProfiling and {
			startLoggingProfilingEvents = startLoggingProfilingEvents,
			stopLoggingProfilingEvents = stopLoggingProfilingEvents
		} or nil
	}
end