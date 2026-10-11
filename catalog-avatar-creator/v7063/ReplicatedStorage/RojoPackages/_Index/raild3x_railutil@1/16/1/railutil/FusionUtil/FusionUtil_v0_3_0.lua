local RunService = game:GetService("RunService")
local parent = script.Parent.Parent
local MathUtil = require(parent.MathUtil)
local Fusion_v0_3_0 = require(parent.Parent.Fusion_v0_3_0)
local Promise = require(parent.Parent.Promise)
require(parent.RailUtilTypes)
local peek = Fusion_v0_3_0.peek
local value = Fusion_v0_3_0.Value
local Observer = Fusion_v0_3_0.Observer
local Computed = Fusion_v0_3_0.Computed
local doCleanup = Fusion_v0_3_0.doCleanup
local innerScope = Fusion_v0_3_0.innerScope

local function isState(p) -- 15 equivalent calls inferred from this helper
	return typeof(p) == "table" and p.type == "State"
end

local function isValue(p) -- 10 equivalent calls inferred from this helper
	return isState(p) and p.set -- inferred equivalent call
end

local v = { isState = isState, isValue = isValue, ["scope"] = nil }
v.scopeless = table.freeze({
	Value = function(p)
		return v.scope:Value(p)
	end,
	Computed = function(callback)
		return v.scope:Computed(callback)
	end,
	Observer = function(p)
		return v.scope:Observer(p)
	end,
	Spring = function(self, p, p2)
		return v.scope:Spring(self, p, p2)
	end,
	Tween = function(self, p)
		return v.scope:Tween(self, p)
	end,
	New = function(self: string)
		return v.scope:New(self)
	end,
	Hydrate = function(self)
		return (v.scope:Hydrate(self))
	end,
	ForKeys = function(self, callback)
		return v.scope:ForKeys(self, callback)
	end,
	ForValues = function(self, callback)
		return v.scope:ForValues(self, callback)
	end,
	ForPairs = function(self, callback)
		return v.scope:ForPairs(self, callback)
	end
})
local v2 = newproxy(false)

function v.removeTask(list, p, flag: boolean?)
	for i = 1, #list do
		local v3 = list[i]

		if not (typeof(v3) == "table" and v3[v2] and v3.Id == p) then
			continue
		end

		table.remove(list, i)

		if not flag then
			v3.Destroy()
		end

		return v3.Task
	end

	return nil
end

v.RemoveTask = v.removeTask

function v.addTask(list, value2, value3, id)
	if id then
		v.removeTask(list, id)
	end

	if value3 and typeof(value2) ~= "table" and typeof(value2) ~= "Instance" then
		warn("FusionUtil.addTask: methodName not supported for tasks of type:", (typeof(value2)))
	end

	table.insert(list, {
		[v2] = true,
		Id = id,
		Task = value2,
		Destroy = function()
			if typeof(value3) == "string" then
				value2[value3](value2)
			elseif typeof(value2) == "thread" then
				task.cancel(value2)
			else
				Fusion_v0_3_0.doCleanup(value2)
			end
		end
	})
	return value2
end

v.AddTask = v.addTask

function v.getTask(list, p)
	for i = 1, #list do
		local v3 = list[i]

		if typeof(v3) == "table" and v3[v2] and v3.Id == p then
			return v3.Task
		end
	end

	return nil
end

v.GetTask = v.getTask

function v.promiseState(list, state, callback, flag: boolean?)
	local v3 = Promise.new(function(callback2, _, callback3)
		local v3 = nil
		local flag2 = false

		local function Check()
			if flag2 then
				return
			end

			local v4 = peek(state)

			if not callback or callback(v4) then
				flag2 = true

				if v3 then
					v3()
				end

				callback2(v4)
			end
		end

		v3 = Observer(list, state):onChange(Check)
		callback3(v3)

		if flag and not flag2 then
			local v4 = peek(state)

			if not callback or callback(v4) then
				flag2 = true

				if v3 then
					v3()
				end

				callback2(v4)
			end
		end
	end)

	if list then
		table.insert(list, function()
			v3:cancel()
		end)
	end

	return v3
end

function v.bindTo(connections, instance)
	local v3 = false

	local function TryCleanup()
		if not v3 then
			v3 = true
			Fusion_v0_3_0.doCleanup(connections)
		end
	end

	v.addTask(connections, function()
		v3 = true
	end)
	table.insert(connections, instance.Destroying:Connect(TryCleanup))
	return instance
end

function v.ensureIsState(p, state, p2, value2)
	if state == nil then
		return (value(p, p2))
	end

	if value2 then
		local v3 = typeof(value2) == "string" and { value2 } or value2
		local typeName = typeof(peek(state))

		if not table.find(v3, typeName) then
			warn(
				"FusionUtil.ensureIsState: Expected data to be of type",
				table.concat(v3, ", "),
				", got " .. typeName .. ". Defaulting to",
				p2
			)
			return (value(p, p2))
		end
	end

	if isState(state) then -- inferred equivalent call
		return state
	end

	return (value(p, state))
end

function v.ensureIsValue(p, state, p2, value2)
	if state == nil then
		return value(p, p2)
	end

	if value2 then
		local v3 = typeof(value2) == "string" and { value2 } or value2
		local typeName = typeof(peek(state))

		if not table.find(v3, typeName) then
			warn(
				"FusionUtil.ensureIsState: Expected data to be of type",
				table.concat(v3, ", "),
				", got " .. typeName .. ". Defaulting to",
				p2
			)
			return (value(p, p2))
		end
	end

	if isValue(state) then -- inferred equivalent call
		return state
	end

	if isState(state) then -- inferred equivalent call
		warn("FusionUtil.ensureIsValue: Expected a Value, got a State. ", state, "\n", debug.traceback())
	end

	return value(p, peek(state))
end

function v.formatAssetId(p, state, p2)
	local function transform(callback)
		local v3 = callback(state) or p2

		if not v3 then
			return ""
		end

		local typeName = typeof(v3)
		assert(typeName == "string" or typeName == "number", "Expected a string or number, got " .. typeName)
		return "rbxassetid://" .. string.match(tostring(v3), "%d+")
	end

	local v3 = isState(state) and Computed(p, transform) -- inferred equivalent call

	if v3 then
		return v3
	end

	local v4 = peek(state) or p2

	if not v4 then
		return ""
	end

	local typeName = typeof(v4)
	assert(typeName == "string" or typeName == "number", "Expected a string or number, got " .. typeName)
	return "rbxassetid://" .. string.match(tostring(v4), "%d+")
end

function v.ratio(p, p2, p3, callback)
	return Computed(p, function(callback2)
		local v3 = callback2(p2) / (callback2(p3) or 1)
		callback = callback2(callback)

		if not callback then
			return v3
		end

		if typeof(callback) == "function" then
			return callback(v3, callback2)
		end

		return callback * v3
	end)
end

function v.ratioUDim2(p, p2, p3, p4)
	return (v.ratio(p, p2, p3, function(p5, callback)
		local v3 = callback(p4)
		return UDim2.new(v3.X.Scale * p5, v3.X.Offset * p5, v3.Y.Scale * p5, v3.Y.Offset * p5)
	end))
end

function v.screenRatio(p, p2, p3)
	local v3 = p3 or v.ratio
	local CameraUtil = require(parent.CameraUtil)
	return v3(p, CameraUtil.ViewportSizeY, 1080, p2)
end

function v.lerpNumber(p, p2, p3, p4, callback)
	if callback then
		return MathUtil.lerp(callback(p2), callback(p3), callback(p4))
	end

	return Computed(p, function(callback2)
		return (MathUtil.lerp(callback2(p2), callback2(p3), callback2(p4)))
	end)
end

function v.UDim(p, p2, p3)
	if not isState(p2) and not isState(p3) then -- inferred equivalent call
		return UDim.new(p2, p3)
	end

	return Computed(p, function(callback)
		return UDim.new(callback(p2), callback(p3))
	end)
end

function v.eq(p, p2, p3)
	return Computed(p, function(callback)
		return callback(p2) == callback(p3)
	end)
end

v.Eq = v.eq
v.Equal = v.eq
v.Equals = v.eq

function v.If(p, p2, p3, p4)
	return Computed(p, function(callback)
		if callback(p2) then
			return (callback(p3))
		end

		return (callback(p4))
	end)
end

function v.Not(p, p2)
	return Computed(p, function(callback)
		return not callback(p2)
	end)
end

function v.Or(p, p2, p3)
	return Computed(p, function(callback)
		return callback(p2) or callback(p3)
	end)
end

function v.And(p, p2, p3)
	return (Computed(p, function(callback)
		return callback(p2) and callback(p3)
	end))
end

function v.observeState(p, state, callback)
	local function onStateChange() -- 1 equivalent call inferred from this helper
		callback(peek(state))
	end

	onStateChange() -- inferred equivalent call

	if isState(state) then -- inferred equivalent call
		return Observer(p, state):onChange(onStateChange)
	end

	warn("FusionUtil.observeState: Expected a State object, got " .. typeof(state))
	return function() end
end

function v.outAttribute(connections, instance, attributeName: string, p)
	local selected = p or Fusion_v0_3_0.Value(connections, nil)
	selected:set(instance:GetAttribute(attributeName))
	local connection = instance:GetAttributeChangedSignal(attributeName):Connect(function()
		selected:set(instance:GetAttribute(attributeName))
	end)
	table.insert(connections, connection)
	return selected, connection
end

function v.outProperty(connections, instance, propertyName: string, p)
	local selected = p or Fusion_v0_3_0.Value(connections, nil)
	selected:set(instance[propertyName])
	local connection = instance:GetPropertyChangedSignal(propertyName):Connect(function()
		selected:set(instance[propertyName])
	end)
	table.insert(connections, connection)
	return selected, connection
end

function v.outStyledProperty(connections, object, p: string, p2)
	local selected = p2 or Fusion_v0_3_0.Value(connections, nil)
	selected:set(object:GetStyled(p))
	local connection = object:GetStyledPropertyChangedSignal(p):Connect(function()
		selected:set(object:GetStyled(p))
	end)
	table.insert(connections, connection)
	return selected, connection
end

function v.bindAttributeToState(cleanups, instance, attributeName: string, state, flag: boolean?)
	local v3 = {}

	local function onStateChange() -- 1 equivalent call inferred from this helper
		instance:SetAttribute(attributeName, peek(state))
	end

	onStateChange() -- inferred equivalent call

	if isState(state) then -- inferred equivalent call
		table.insert(v3, Fusion_v0_3_0.Observer(cleanups, state):onChange(onStateChange))
	else
		warn("FusionUtil.bindAttributeToState: Expected a State object, got " .. typeof(state))
	end

	if flag then
		if isValue(state) then -- inferred equivalent call
			local function onAttributeChange()
				state:set(instance:GetAttribute(attributeName))
			end

			table.insert(v3, instance:GetAttributeChangedSignal(attributeName):Connect(onAttributeChange))
		else
			warn("FusionUtil.bindAttributeToState: Expected a Value object for two-way binding, got " .. typeof(state))
		end
	end

	local flag2 = false

	local function cleanup()
		if flag2 then
			return
		end

		flag2 = true

		for _, connection in ipairs(v3) do
			if typeof(connection) == "function" then
				connection()
			else
				connection:Disconnect()
			end
		end
	end

	table.insert(cleanups, cleanup)
	return cleanup
end

function v.bindPropertyToState(cleanups, instance, propertyName: string, state, flag: boolean?)
	local v3 = {}

	local function onStateChange() -- 1 equivalent call inferred from this helper
		instance[propertyName] = peek(state)
	end

	onStateChange() -- inferred equivalent call

	if isState(state) then -- inferred equivalent call
		table.insert(v3, Fusion_v0_3_0.Observer(cleanups, state):onChange(onStateChange))
	else
		warn("FusionUtil.bindPropertyToState: Expected a State object, got " .. typeof(state))
	end

	if flag then
		if isValue(state) then -- inferred equivalent call
			local function onPropertyChange()
				state:set(instance[propertyName])
			end

			table.insert(v3, instance:GetPropertyChangedSignal(propertyName):Connect(onPropertyChange))
		else
			warn("FusionUtil.bindPropertyToState: Expected a Value object for two-way binding, got " .. typeof(state))
		end
	end

	local flag2 = false

	local function cleanup()
		if flag2 then
			return
		end

		flag2 = true

		for _, connection in ipairs(v3) do
			if typeof(connection) == "function" then
				connection()
			else
				connection:Disconnect()
			end
		end
	end

	table.insert(cleanups, cleanup)
	return cleanup
end

function v.copyState(p, state)
	local value2 = Fusion_v0_3_0.Value(p, peek(state))

	if isState(state) then -- inferred equivalent call
		return value2, (Fusion_v0_3_0.Observer(p, state):onChange(function()
			value2:set(peek(state))
		end))
	end

	return value2, function() end
end

function v.syncValues(p, state, object)
	object:set(peek(state))
	return Observer(p, state):onChange(function()
		object:set(peek(state))
	end)
end

function v.clock(connections, state)
	local value2 = Fusion_v0_3_0.Value(connections, 0)
	table.insert(connections, (RunService.RenderStepped:Connect(function(dt: number)
		if not peek(state) then
			value2:set(peek(value2) + dt)
		end
	end)))
	return value2
end

function v.mapValuesToStates(outerScope, state, p)
	warn("FusionUtil.mapValuesToStates is not yet released")
	local value2 = Fusion_v0_3_0.Value(outerScope, {})
	local v3 = {}
	Fusion_v0_3_0.Observer(outerScope, state):onBind(function()
		if typeof(peek(state)) ~= "table" then
			warn("FusionUtil.mapValuesToStates: Expected a table, got " .. typeof(peek(state)))
			return
		end

		local v4 = peek(state)
		local v5 = peek(value2)
		local flag = false

		for k, v6 in v4 do
			if v3[k] == nil then
				local scope = innerScope(outerScope)
				local value3 = Fusion_v0_3_0.Value(scope, v6)
				v3[k] = { Scope = scope, Value = value3 }
				local v7 = k
				v5[k] = Fusion_v0_3_0.Computed(scope, function(callback, p2)
					if callback(p) then
						return callback(p)(callback, p2, v7, callback(value3))
					end

					return callback(value3)
				end)
				flag = true
			else
				v3[k].Value:set(v6)
			end
		end

		for k in v5 do
			if v4[k] ~= nil then
				continue
			end

			doCleanup(v3[k].Scope)
			v3[k] = nil
			v5[k] = nil
			flag = true
		end

		if flag then
			value2:set(v5)
		end
	end)
	return value2
end

function v.arrayInsert(state, ...)
	local v3 = peek(state)

	if typeof(v3) ~= "table" then
		error("FusionUtil.arrayInsert: Expected a table, got " .. typeof(v3))
	end

	table.insert(v3, ...)

	if isValue(state) then -- inferred equivalent call
		state:set(v3)
		return
	end

	assert(not isState(state), "Expected a Value, got a State") -- inferred equivalent call
end

function v.arrayRemove(state, p: number?, flag: boolean?)
	if flag then
		assert(p, "Expected an index to swap remove")
		return v.arraySwapRemove(state, p)
	end

	local v3 = peek(state)

	if typeof(v3) ~= "table" then
		error("FusionUtil.arrayRemove: Expected a table, got " .. typeof(v3))
	end

	local v4 = table.remove(v3, p)

	if isValue(state) then -- inferred equivalent call
		state:set(v3)
		return v4
	end

	assert(not isState(state), "Expected a Value, got a State") -- inferred equivalent call
	return v4
end

function v.arraySwapRemove(state, p: number)
	local v3 = peek(state)

	if typeof(v3) ~= "table" then
		error("FusionUtil.arraySwapRemove: Expected a table, got " .. typeof(v3))
	end

	local v4 = v3[p]
	v3[p] = v3[#v3]
	table.remove(v3)

	if isValue(state) then -- inferred equivalent call
		state:set(v3)
		return v4
	end

	assert(not isState(state), "Expected a Value, got a State") -- inferred equivalent call
	return v4
end

function v.arrayRemoveFirstValue(state, p, flag: boolean?)
	local v3 = peek(state)
	local index = table.find(v3, p)

	if index then
		v.arrayRemove(state, index, flag)
	end

	return index
end

function v.arraySwapRemoveFirstValue(p, p2)
	return v.arrayRemoveFirstValue(p, p2, true)
end

function v.tableSet(state, p, p2, flag: boolean?)
	local v3 = peek(state)
	local v4 = v3[p]

	if flag then
		if isValue(v4) then -- inferred equivalent call
			v4:set(p2)
			return v4
		else
			error("FusionUtil.tableSet: Expected a Fusion.Value, got a " .. typeof(v4))
		end
	end

	v3[p] = p2

	if isValue(state) then -- inferred equivalent call
		state:set(v3)
		return v4
	end

	assert(not isState(state), "Expected a Value, got a State") -- inferred equivalent call
	return v4
end

function v.arraySet(state, value2: number, p, flag: boolean?)
	if typeof(value2) ~= "number" then
		error("[FusionUtil.arraySet] Expected typeof 'number' for the index, got " .. typeof(value2) .. ". Did you mean to use [FusionUtil.tableSet]?")
	end

	local v3 = peek(state)
	local v4 = v3[value2]

	if flag then
		if isValue(v4) then -- inferred equivalent call
			v4:set(p)
			return v4
		else
			error("FusionUtil.arraySet: Expected a Fusion.Value, got a " .. typeof(v4))
		end
	end

	v3[value2] = p

	if isValue(state) then -- inferred equivalent call
		state:set(v3)
		return v4
	end

	assert(not isState(state), "Expected a Value, got a State") -- inferred equivalent call
	return v4
end

function v.arraySetFirstValue(state, p, p2, flag: boolean?)
	local v3 = peek(state)
	local index = table.find(v3, p)

	if index then
		return v.arraySet(state, index, p2, flag)
	end

	return nil
end

v.scope = Fusion_v0_3_0:scoped(v)
local clone = nil

local function getComboTbl() -- 1 equivalent call inferred from this helper
	if clone then
		return clone
	end

	clone = table.clone(Fusion_v0_3_0)

	for k, v3 in pairs(v) do
		clone[k] = v3
	end

	return clone
end

setmetatable(v, { __index = Fusion_v0_3_0 })

function v.Scoped(...)
	return (Fusion_v0_3_0.scoped(getComboTbl(), ...)) -- inferred equivalent call
end

v.scoped = v.Scoped
return table.freeze(v)