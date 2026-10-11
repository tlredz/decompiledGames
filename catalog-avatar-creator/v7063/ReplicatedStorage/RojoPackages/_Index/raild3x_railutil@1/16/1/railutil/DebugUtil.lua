local Fusion_v0_3_0 = require(script.Parent.Parent:FindFirstChild("Fusion_v0_3_0"))
local Promise = require(script.Parent.Parent:FindFirstChild("Promise"))
local peek = Fusion_v0_3_0.peek
local scope = Fusion_v0_3_0:scoped()
local TestService = game:GetService("TestService")
TestService:SetAttribute("Breakpoint_Step", false)
TestService:SetAttribute("Breakpoint_Pause", false)

local function getDebugAttributeInstance() -- 3 equivalent calls inferred from this helper
	return TestService
end

local v = {}

local function upsertFlagState(attributeName: string) -- 4 equivalent calls inferred from this helper
	if not v[attributeName] then
		local value = scope:Value(false)
		v[attributeName] = value
		task.defer(function()
			local debugAttributeInstance = getDebugAttributeInstance() -- inferred equivalent call

			if debugAttributeInstance:GetAttribute(attributeName) == nil then
				debugAttributeInstance:SetAttribute(attributeName, peek(value))
			else
				value:set(debugAttributeInstance:GetAttribute(attributeName))
			end

			scope:Hydrate(debugAttributeInstance)({
				[Fusion_v0_3_0.Attribute(attributeName)] = value,
				[Fusion_v0_3_0.AttributeOut(attributeName)] = value
			})
		end)
	end

	return v[attributeName]
end

return table.freeze({
	breakpoint = function(...)
		local debugAttributeInstance = getDebugAttributeInstance() -- inferred equivalent call

		if debugAttributeInstance:GetAttribute("Breakpoint_Pause") then
			local v2 = "\n------------------------------------------------------------\n [BREAKPOINT ARGS]\n------------------------------------------------------------\n"
			local v3 = { ... }

			if #v3 > 0 then
				table.insert(v3, 1, v2)
				table.insert(v3, "\n")
			end

			local traceback = debug.traceback(
				"\n------------------------------------------------------------\n [BREAKPOINT TRACEBACK]\n------------------------------------------------------------",
				2
			)
			local match = traceback:match("([^\n]*)\n$")

			if match then
				traceback = traceback:gsub(match, "", 1)
			end

			table.insert(v3, traceback)
			warn("[HIT DEBUG BREAKPOINT] Waiting for resume...", table.unpack(v3))
			debugAttributeInstance:SetAttribute("Breakpoint_Step", false)
			Promise.any({
				Promise.fromEvent(debugAttributeInstance:GetAttributeChangedSignal("Breakpoint_Pause")),
				Promise.fromEvent(debugAttributeInstance:GetAttributeChangedSignal("Breakpoint_Step"))
			}):await()
			debugAttributeInstance:SetAttribute("Breakpoint_Step", false)
			print("Resuming Debug...")
		end
	end,
	step = function()
		local debugAttributeInstance = getDebugAttributeInstance() -- inferred equivalent call
		debugAttributeInstance:SetAttribute("Breakpoint_Step", true)
		debugAttributeInstance:SetAttribute("Breakpoint_Step", false)
	end,
	pause = function()
		TestService:SetAttribute("Breakpoint_Pause", true)
	end,
	resume = function()
		TestService:SetAttribute("Breakpoint_Pause", false)
	end,
	measureAvgRuntime = function(callback, value: number?, ...)
		local v2 = value or 1000
		local total = 0

		for _ = 1, v2 do
			local lastTime = os.clock()
			callback(...)
			total += os.clock() - lastTime
		end

		return total / v2
	end,
	getDebugFlag = function(attributeName: string, flag: boolean?)
		local v2 = upsertFlagState(attributeName) -- inferred equivalent call

		if flag then
			return v2
		end

		return (Fusion_v0_3_0.peek(v2))
	end,
	toggleDebugFlag = function(attributeName: string)
		local v2 = upsertFlagState(attributeName) -- inferred equivalent call
		v2:set(not peek(v2))
		return peek(v2)
	end,
	setDebugFlag = function(attributeName: string, flag: boolean)
		assert(typeof(flag) == "boolean", "Value must be a boolean")
		local v2 = upsertFlagState(attributeName) -- inferred equivalent call
		v2:set(flag)
		return v2
	end,
	observeDebugFlag = function(attributeName: string, callback, flag: boolean?)
		local v2 = upsertFlagState(attributeName) -- inferred equivalent call
		local observer = scope:Observer(v2)

		local function fn()
			callback(peek(v2))
		end

		if flag then
			return observer:onChange(fn)
		end

		return observer:onBind(fn)
	end,
	setup = function() end
})