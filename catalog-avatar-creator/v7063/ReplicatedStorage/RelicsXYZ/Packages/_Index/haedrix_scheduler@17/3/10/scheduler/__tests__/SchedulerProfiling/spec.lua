local parent = script.Parent.Parent.Parent
local JestGlobals = require(parent.Dev.JestGlobals)
local beforeEach = JestGlobals.beforeEach
local expect = JestGlobals.expect
local describe = JestGlobals.describe
local it = JestGlobals.it
local jest = JestGlobals.jest
local v = nil
local unstable_ImmediatePriority = nil
local unstable_UserBlockingPriority = nil
local unstable_NormalPriority = nil
local unstable_LowPriority = nil
local unstable_IdlePriority = nil
local unstable_scheduleCallback = nil
local unstable_cancelCallback = nil

local function priorityLevelToString(priorityLevel) -- 1 equivalent call inferred from this helper
	if priorityLevel == unstable_ImmediatePriority then
		return "Immediate"
	end

	if priorityLevel == unstable_UserBlockingPriority then
		return "User-blocking"
	end

	if priorityLevel == unstable_NormalPriority then
		return "Normal"
	end

	if priorityLevel == unstable_LowPriority then
		return "Low"
	end

	if priorityLevel == unstable_IdlePriority then
		return "Idle"
	end

	return nil
end

describe("Scheduler", function()
	it("profiling APIs are not available", function()
		local SchedulerFeatureFlags = require(script.Parent.Parent.SchedulerFeatureFlags)
		SchedulerFeatureFlags.enableProfiling = false
		local Scheduler = require(script.Parent.Parent.Scheduler)
		v = Scheduler()
		expect(v.unstable_Profiling).toBe(nil)
	end)
	beforeEach(function()
		jest.resetModules()
		jest.useFakeTimers()
		local SchedulerFeatureFlags = require(script.Parent.Parent.SchedulerFeatureFlags)
		SchedulerFeatureFlags.enableProfiling = true
		local unstable_mock = require(script.Parent.Parent.unstable_mock)
		v = unstable_mock
		unstable_ImmediatePriority = v.unstable_ImmediatePriority
		unstable_UserBlockingPriority = v.unstable_UserBlockingPriority
		unstable_NormalPriority = v.unstable_NormalPriority
		unstable_LowPriority = v.unstable_LowPriority
		unstable_IdlePriority = v.unstable_IdlePriority
		unstable_scheduleCallback = v.unstable_scheduleCallback
		unstable_cancelCallback = v.unstable_cancelCallback
	end)

	local function stopProfilingAndPrintFlamegraph()
		local v2 = v.unstable_Profiling.stopLoggingProfilingEvents()

		if v2 == nil then
			return "(empty profile)"
		end

		local v3 = { table.unpack(v2) }
		local v4 = 1
		local flag = true
		local v5 = {}
		local v6 = {}

		while v4 <= #v3 do
			local v7 = v3[v4][1]
			local v8 = v3[v4][2]

			if v7 == 0 then
				break
			end

			if v7 == 1 then
				local id = v3[v4][3]
				v5[id] = {
					id = id,
					priorityLevel = v3[v4][4],
					label = nil,
					start = v8,
					end_ = -1,
					exitStatus = nil,
					runs = {}
				}
				v4 += 1
			elseif v7 == 2 then
				if flag then
					error("Task cannot Complete outside the work loop.")
				end

				local v9 = v5[v3[v4][3]]

				if v9 == nil then
					error("Task does not exist.")
				end

				v9.end_ = v8
				v9.exitStatus = "completed"
				v4 += 1
			elseif v7 == 3 then
				if flag then
					error("Task cannot Error outside the work loop.")
				end

				local v9 = v5[v3[v4][3]]

				if v9 == nil then
					error("Task does not exist.")
				end

				v9.end_ = v8
				v9.exitStatus = "errored"
				v4 += 1
			elseif v7 == 4 then
				local v9 = v5[v3[v4][3]]

				if v9 == nil then
					error("Task does not exist.")
				end

				v9.end_ = v8
				v9.exitStatus = "canceled"
				v4 += 1
			elseif v7 == 5 or v7 == 6 then
				if flag then
					error("Task cannot Run or Yield outside the work loop.")
				end

				local v9 = v5[v3[v4][3]]

				if v9 == nil then
					error("Task does not exist.")
				end

				table.insert(v9.runs, v8)
				v4 += 1
			elseif v7 == 7 then
				if flag then
					error("Scheduler cannot Suspend outside the work loop.")
				end

				table.insert(v6, v8)
				v4 += 1
				flag = true
			elseif v7 == 8 then
				if not flag then
					error("Scheduler cannot Resume inside the work loop.")
				end

				table.insert(v6, v8)
				v4 += 1
				flag = false
			else
				error("Unknown instruction type: " + v7)
			end
		end

		local v7 = ""
		local v8 = true

		for _, v9 in v6 do
			for _ = 1, v9 / 50000 - string.len(v7) do
				v7 ..= v8 and "X" or "_"
			end

			v8 = not v8
		end

		local v9 = "" .. "!!! Main thread              " .. "│" .. v7 .. "\n"
		local v10 = {}

		for _, v11 in v5 do
			table.insert(v10, v11)
		end

		table.sort(v10, function(a, b)
			return b.priorityLevel > a.priorityLevel
		end)

		for _, v11 in v10 do
			local _ = v11.label == nil
			local v12 = string.format("Task %d [%s]", v11.id, priorityLevelToString(v11.priorityLevel)) -- inferred equivalent call

			for _ = 1, 30 - string.len(v12) - 1 do
				v12 ..= " "
			end

			local v13 = ""

			for _ = 1, v11.start / 50000 do
				v13 ..= " "
			end

			local v14 = false

			for _, run in v11.runs do
				for _ = 1, run / 50000 - string.len(v13) do
					v13 ..= v14 and "X" or "_"
				end

				v14 = not v14
			end

			for _ = 1, v11.end_ / 50000 - string.len(v13) do
				v13 ..= v14 and "X" or "_"
			end

			if v11.exitStatus ~= "completed" then
				v13 ..= "O " .. (v11.exitStatus or "")
			end

			v9 ..= v12 .. "│" .. v13 .. "\n"
		end

		return "\n" .. v9
	end

	it("creates a basic flamegraph", function()
		v.unstable_Profiling.startLoggingProfilingEvents()
		v.unstable_advanceTime(100)
		unstable_scheduleCallback(unstable_NormalPriority, function()
			v.unstable_advanceTime(300)
			v.unstable_yieldValue("Yield 1")
			unstable_scheduleCallback(unstable_UserBlockingPriority, function()
				v.unstable_yieldValue("Yield 2")
				v.unstable_advanceTime(300)
			end, { label = "Bar" })
			v.unstable_advanceTime(100)
			v.unstable_yieldValue("Yield 3")
			return function()
				v.unstable_yieldValue("Yield 4")
				v.unstable_advanceTime(300)
			end
		end, { label = "Foo" })
		expect(v).toFlushAndYieldThrough({ "Yield 1", "Yield 3" })
		v.unstable_advanceTime(100)
		expect(v).toFlushAndYield({ "Yield 2", "Yield 4" })
		expect((stopProfilingAndPrintFlamegraph())).toEqual("\n!!! Main thread              │XX________XX____________\nTask 2 [User-blocking]       │        ____XXXXXX\nTask 1 [Normal]              │  XXXXXXXX________XXXXXX\n")
	end)
	it("marks when a Task is canceled", function()
		v.unstable_Profiling.startLoggingProfilingEvents()
		local v2 = unstable_scheduleCallback(unstable_NormalPriority, function()
			v.unstable_yieldValue("Yield 1")
			v.unstable_advanceTime(300)
			v.unstable_yieldValue("Yield 2")
			return function()
				v.unstable_yieldValue("Continuation")
				v.unstable_advanceTime(200)
			end
		end)
		expect(v).toFlushAndYieldThrough({ "Yield 1", "Yield 2" })
		v.unstable_advanceTime(100)
		unstable_cancelCallback(v2)
		v.unstable_advanceTime(1000)
		expect(v).toFlushWithoutYielding()
		expect((stopProfilingAndPrintFlamegraph())).toEqual("\n!!! Main thread              │______XXXXXXXXXXXXXXXXXXXXXX\nTask 1 [Normal]              │XXXXXX__O canceled\n")
	end)
	it("marks when a task errors", function()
		v.unstable_Profiling.startLoggingProfilingEvents()
		unstable_scheduleCallback(unstable_NormalPriority, function()
			v.unstable_advanceTime(300)
			error("Oops")
		end)
		expect(v).toFlushAndThrow("Oops")
		v.unstable_advanceTime(100)
		v.unstable_advanceTime(1000)
		expect(v).toFlushWithoutYielding()
		expect((stopProfilingAndPrintFlamegraph())).toEqual("\n!!! Main thread              │______XXXXXXXXXXXXXXXXXXXXXX\nTask 1 [Normal]              │XXXXXXO errored\n")
	end)
	it("marks when multiple tasks are canceled", function()
		v.unstable_Profiling.startLoggingProfilingEvents()
		local v2 = unstable_scheduleCallback(unstable_NormalPriority, function()
			v.unstable_yieldValue("Yield 1")
			v.unstable_advanceTime(300)
			v.unstable_yieldValue("Yield 2")
			return function()
				v.unstable_yieldValue("Continuation")
				v.unstable_advanceTime(200)
			end
		end)
		local v3 = unstable_scheduleCallback(unstable_NormalPriority, function()
			v.unstable_yieldValue("Yield 3")
			v.unstable_advanceTime(300)
			v.unstable_yieldValue("Yield 4")
			return function()
				v.unstable_yieldValue("Continuation")
				v.unstable_advanceTime(200)
			end
		end)
		expect(v).toFlushAndYieldThrough({ "Yield 1", "Yield 2" })
		v.unstable_advanceTime(100)
		unstable_cancelCallback(v2)
		unstable_cancelCallback(v3)
		v.unstable_advanceTime(1000)
		expect(v).toFlushWithoutYielding()
		expect((stopProfilingAndPrintFlamegraph())).toEqual("\n!!! Main thread              │______XXXXXXXXXXXXXXXXXXXXXX\nTask 1 [Normal]              │XXXXXX__O canceled\nTask 2 [Normal]              │________O canceled\n")
	end)
	it("handles cancelling a task_ that already finished", function()
		v.unstable_Profiling.startLoggingProfilingEvents()
		local v2 = unstable_scheduleCallback(unstable_NormalPriority, function()
			v.unstable_yieldValue("A")
			v.unstable_advanceTime(1000)
		end)
		expect(v).toFlushAndYield({ "A" })
		unstable_cancelCallback(v2)
		expect((stopProfilingAndPrintFlamegraph())).toEqual("\n!!! Main thread              │____________________\nTask 1 [Normal]              │XXXXXXXXXXXXXXXXXXXX\n")
	end)
	it("handles cancelling a task multiple times", function()
		v.unstable_Profiling.startLoggingProfilingEvents()
		unstable_scheduleCallback(unstable_NormalPriority, function()
			v.unstable_yieldValue("A")
			v.unstable_advanceTime(1000)
		end, { label = "A" })
		v.unstable_advanceTime(200)
		local v2 = unstable_scheduleCallback(unstable_NormalPriority, function()
			v.unstable_yieldValue("B")
			v.unstable_advanceTime(1000)
		end, { label = "B" })
		v.unstable_advanceTime(400)
		unstable_cancelCallback(v2)
		unstable_cancelCallback(v2)
		unstable_cancelCallback(v2)
		expect(v).toFlushAndYield({ "A" })
		expect((stopProfilingAndPrintFlamegraph())).toEqual("\n!!! Main thread              │XXXXXXXXXXXX____________________\nTask 1 [Normal]              │____________XXXXXXXXXXXXXXXXXXXX\nTask 2 [Normal]              │    ________O canceled\n")
	end)
	it("handles delayed tasks", function()
		v.unstable_Profiling.startLoggingProfilingEvents()
		unstable_scheduleCallback(unstable_NormalPriority, function()
			v.unstable_advanceTime(1000)
			v.unstable_yieldValue("A")
		end, { delay = 1000 })
		expect(v).toFlushWithoutYielding()
		v.unstable_advanceTime(1000)
		expect(v).toFlushAndYield({ "A" })
		expect((stopProfilingAndPrintFlamegraph())).toEqual("\n!!! Main thread              │XXXXXXXXXXXXXXXXXXXX____________________\nTask 1 [Normal]              │                    XXXXXXXXXXXXXXXXXXXX\n")
	end)
	it("handles cancelling a delayed Task", function()
		v.unstable_Profiling.startLoggingProfilingEvents()
		local v2 = unstable_scheduleCallback(unstable_NormalPriority, function()
			return v.unstable_yieldValue("A")
		end, { delay = 1000 })
		unstable_cancelCallback(v2)
		expect(v).toFlushWithoutYielding()
		expect((stopProfilingAndPrintFlamegraph())).toEqual("\n!!! Main thread              │\n")
	end)
	it("automatically stops profiling and warns if event log gets too big", function()
		v.unstable_Profiling.startLoggingProfilingEvents()
		local v2 = 1
		expect(function()
			while v2 < 41000 do
				v2 += 1
				local v3 = unstable_scheduleCallback(unstable_NormalPriority, function()
					return {}
				end)
				unstable_cancelCallback(v3)
				expect(v).toFlushAndYield({})
			end
		end).toErrorDev("Event log exceeded maximum size", { withoutStack = true })
		expect((stopProfilingAndPrintFlamegraph())).toEqual("(empty profile)")
		v.unstable_Profiling.startLoggingProfilingEvents()
		unstable_scheduleCallback(unstable_NormalPriority, function()
			v.unstable_advanceTime(1000)
		end)
		expect(v).toFlushAndYield({})
		expect((stopProfilingAndPrintFlamegraph())).toEqual("\n!!! Main thread              │____________________\nTask 41000 [Normal]          │XXXXXXXXXXXXXXXXXXXX\n")
	end)
end)