local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local parent = script.Parent
local Promise = require(parent.Promise)
local Janitor = require(parent.Janitor)
local RailUtil = require(parent.RailUtil)
local Symbol = require(parent.Symbol)
local Signal = require(parent.Signal)
local Trove = require(parent.Trove)
local isServer = RunService:IsServer()
local v = { workspace, game:GetService("Players") }
local classes = {}
local symbol = Symbol("Ancestors")
local symbol2 = Symbol("InstancesToComponents")
local symbol3 = Symbol("LockConstruct")
local symbol4 = Symbol("Components")
local symbol5 = Symbol("Trove")
local symbol6 = Symbol("Extensions")
local symbol7 = Symbol("ActiveExtensions")
local symbol8 = Symbol("Starting")
local symbol9 = Symbol("Started")
local symbol10 = Symbol("ClassActiveExtensions")
local count = 0

local function NextRenderName() -- 1 equivalent call inferred from this helper
	count += 1
	return "ComponentRender" .. tostring(count)
end

local function InvokeExtensionFn(p, p2: string)
	for _, v2 in ipairs(p[symbol7]) do
		local v3 = v2[p2]

		if type(v3) == "function" then
			v3(p)
		end
	end
end

local function ShouldConstruct(self)
	for _, v2 in ipairs(self[symbol7]) do
		local shouldConstruct = v2.ShouldConstruct

		if type(shouldConstruct) == "function" and not shouldConstruct(self) then
			return false
		end
	end

	return true
end

local function GetActiveExtensions(p, options, options2, p2)
	local result = options2 or {}

	for _, v2 in ipairs(options or {}) do
		local index = table.find(result, v2)
		local v3 = false

		if not index then
			local shouldExtend = v2.ShouldExtend

			if shouldExtend then
				if not p2 and type(shouldExtend) == "function" then
					v3 = shouldExtend(p)
				end
			else
				v3 = true
			end
		end

		if not (index or v3) then
			continue
		end

		if index then
			table.remove(result, index)
			table.insert(result, 1, v2)
		else
			table.insert(result, v2)
		end

		GetActiveExtensions(p, v2.Extensions, result, p2)
	end

	if p2 then
		return result
	end

	for i = #result, 1, -1 do
		local shouldExtend = result[i].ShouldExtend

		if type(shouldExtend) ~= "function" or shouldExtend(p) then
			continue
		end

		table.remove(result, i)
	end

	return result
end

local function BindExtensionMethod(methods, p)
	if p.Methods then
		for k, method in p.Methods do
			if type(method) == "function" then
				methods[k] = method
			else
				error("Invalid extension method: " .. tostring(k))
			end
		end
	end
end

local function BindExtensionMethods(object, list) -- 1 equivalent call inferred from this helper
	for _, v2 in ipairs(list) do
		BindExtensionMethod(object, v2)
	end
end

local Component = {}
Component.__index = Component
Component.DelaySetup = script:GetAttribute("DelaySetup") or false

function Component.new(data)
	local class = {}
	class.__index = class
	class[symbol] = data.Ancestors or v
	class[symbol2] = {}
	class[symbol4] = {}
	class[symbol3] = {}
	class[symbol5] = Trove.new()
	class[symbol6] = data.Extensions or {}
	class[symbol9] = false
	class.Tag = data.Tag
	class.AncestorsChanged = class[symbol5]:Construct(Signal)
	class.Started = class[symbol5]:Construct(Signal)
	class.Stopped = class[symbol5]:Construct(Signal)
	setmetatable(class, Component)
	table.insert(classes, class)
	local v2

	if data.DelaySetup then
		v2 = data.DelaySetup
	else
		v2 = class.DelaySetup
	end

	if v2 then
		task.delay(30, function()
			if table.find(classes, class) then
				warn(class, "Component:_setup() was not called within 30 seconds of instantiation.")
			end
		end)
		return class
	end

	Component._setup(class)
	return class
end

function Component.getUnsetupComponents()
	return (table.clone(classes))
end

function Component._instantiate(p, instance)
	local self = setmetatable({}, p)
	self.Instance = instance
	self[symbol7] = GetActiveExtensions(self, p[symbol6], table.clone(p[symbol10]))

	for _, v2 in ipairs(self[symbol7]) do
		if not table.find(p[symbol10], v2) then
			BindExtensionMethod(self, v2)
		end
	end

	if not ShouldConstruct(self) then
		return nil
	end

	InvokeExtensionFn(self, "Constructing")

	if type(self.Construct) == "function" then
		self:Construct()
	end

	InvokeExtensionFn(self, "Constructed")
	return self
end

function Component:_setup()
	local index = table.find(classes, self)

	if index then
		table.remove(classes, index)
	else
		warn(self, ":_setup was already called for this component.")
	end

	self[symbol10] = GetActiveExtensions(self, self[symbol6], {}, true)
	local v2 = {}
	BindExtensionMethods(self, self[symbol10]) -- inferred equivalent call

	local function StartComponent(object)
		object[symbol8] = coroutine.running()
		InvokeExtensionFn(object, "Starting")
		object:Start()

		if object[symbol8] == nil then
			return
		end

		InvokeExtensionFn(object, "Started")
		local v3 = typeof(object.HeartbeatUpdate) == "function"
		local v4 = typeof(object.SteppedUpdate) == "function"
		local v5 = typeof(object.RenderSteppedUpdate) == "function"

		if v3 then
			object._heartbeatUpdate = RunService.Heartbeat:Connect(function(dt)
				object:HeartbeatUpdate(dt)
			end)
		end

		if v4 then
			object._steppedUpdate = RunService.Stepped:Connect(function(_, dt)
				object:SteppedUpdate(dt)
			end)
		end

		if v5 and not isServer then
			if object.RenderPriority then
				object._renderName = NextRenderName() -- inferred equivalent call
				RunService:BindToRenderStep(object._renderName, object.RenderPriority, function(p)
					object:RenderSteppedUpdate(p)
				end)
			else
				object._renderSteppedUpdate = RunService.RenderStepped:Connect(function(dt)
					object:RenderSteppedUpdate(dt)
				end)
			end
		end

		object[symbol9] = true
		object[symbol8] = nil
		self.Started:Fire(object)
	end

	local function StopComponent(object)
		if object[symbol8] then
			local v3 = object[symbol8]

			if coroutine.status(v3) == "normal" then
				task.defer(function()
					pcall(function()
						task.cancel(v3)
					end)
				end)
			else
				pcall(function()
					task.cancel(v3)
				end)
			end

			object[symbol8] = nil
		end

		if object._heartbeatUpdate then
			object._heartbeatUpdate:Disconnect()
		end

		if object._steppedUpdate then
			object._steppedUpdate:Disconnect()
		end

		if object._renderSteppedUpdate then
			object._renderSteppedUpdate:Disconnect()
		elseif object._renderName then
			RunService:UnbindFromRenderStep(object._renderName)
		end

		InvokeExtensionFn(object, "Stopping")
		object:Stop()
		InvokeExtensionFn(object, "Stopped")
		self.Stopped:Fire(object)
	end

	local function SafeConstruct(p, p2)
		if self[symbol3][p] ~= p2 then
			return nil
		end

		local instance = self:_instantiate(p)

		if self[symbol3][p] == p2 then
			return instance
		end

		return nil
	end

	local function TryConstructComponent(instance) -- 1 equivalent call inferred from this helper
		if self[symbol2][instance] then
			return
		end

		local v3 = (self[symbol3][instance] or 0) + 1
		self[symbol3][instance] = v3
		task.defer(function()
			local v4 = instance
			local v5 = v3
			local v6

			if self[symbol3][v4] == v5 then
				v6 = self:_instantiate(v4)

				if self[symbol3][v4] ~= v5 then
					v6 = nil
				end
			else
				v6 = nil
			end

			if not v6 then
				return
			end

			self[symbol2][instance] = v6
			table.insert(self[symbol4], v6)
			task.defer(function()
				if self[symbol2][instance] == v6 then
					StartComponent(v6)
				end
			end)
		end)
	end

	local function TryDeconstructComponent(p)
		local v3 = self[symbol2][p]

		if not v3 then
			return
		end

		self[symbol2][p] = nil
		self[symbol3][p] = nil
		local v4 = self[symbol4]
		local index2 = table.find(v4, v3)

		if index2 then
			local count2 = #v4
			v4[index2] = v4[count2]
			v4[count2] = nil
		end

		if v3[symbol9] or v3[symbol8] then
			task.spawn(StopComponent, v3)
		end
	end

	local function StartWatchingInstance(instance)
		if v2[instance] then
			return
		end

		local function IsInAncestorList() -- 2 equivalent calls inferred from this helper
			for _, ancestor in ipairs(self[symbol]) do
				if instance:IsDescendantOf(ancestor) then
					return true
				end
			end

			return false
		end

		v2[instance] = self[symbol5]:Connect(
			RailUtil.Signal.combine({ instance.AncestryChanged, self.AncestorsChanged }),
			function(_, p)
				if p and IsInAncestorList() then -- inferred equivalent call
					local v3 = instance

					if self[symbol2][v3] then
						return
					end

					local v4 = (self[symbol3][v3] or 0) + 1
					self[symbol3][v3] = v4
					task.defer(function()
						local v5 = v3
						local v6 = v4
						local v7

						if self[symbol3][v5] == v6 then
							v7 = self:_instantiate(v5)

							if self[symbol3][v5] ~= v6 then
								v7 = nil
							end
						else
							v7 = nil
						end

						if not v7 then
							return
						end

						self[symbol2][v3] = v7
						table.insert(self[symbol4], v7)
						task.defer(function()
							if self[symbol2][v3] == v7 then
								StartComponent(v7)
							end
						end)
					end)
					return
				end

				TryDeconstructComponent(instance)
			end
		)

		if IsInAncestorList() then -- inferred equivalent call
			TryConstructComponent(instance) -- inferred equivalent call
		end
	end

	local function InstanceTagged(p)
		StartWatchingInstance(p)
	end

	local function InstanceUntagged(p)
		local v3 = v2[p]

		if v3 then
			v2[p] = nil
			self[symbol5]:Remove(v3)
		end

		TryDeconstructComponent(p)
	end

	self[symbol5]:Connect(CollectionService:GetInstanceAddedSignal(self.Tag), InstanceTagged)
	self[symbol5]:Connect(CollectionService:GetInstanceRemovedSignal(self.Tag), InstanceUntagged)
	local tagged = CollectionService:GetTagged(self.Tag)

	for _, v3 in ipairs(tagged) do
		task.defer(InstanceTagged, v3)
	end
end

function Component.GetAll(p)
	return p[symbol4]
end

function Component:FromInstance(p)
	return self[symbol2][p]
end

function Component:WaitForInstance(p, value: number?)
	local v2 = self:FromInstance(p)

	if v2 and v2[symbol9] then
		return Promise.resolve(v2)
	end

	return Promise.fromEvent(self.Started, function(p2)
		local selected = p2.Instance == p

		if selected then
			v2 = p2
		end

		return selected
	end):andThen(function()
		return v2
	end):timeout(type(value) ~= "number" and 60 or value)
end

function Component:UpdateAncestors(p)
	local v2 = self[symbol]
	self[symbol] = p
	self.AncestorsChanged:Fire(p, v2)
end

function Component.GetAncestors(p)
	return table.clone(p[symbol])
end

function Component:Construct() end

function Component:Start() end

function Component:Stop() end

function Component:GetComponent(p)
	return p[symbol2][self.Instance]
end

function Component:WhileHasComponent(p, callback)
	local maid = Janitor.new()
	local v2 = { IsConnected = true }

	function v2.Disconnect()
		if v2.IsConnected then
			v2.IsConnected = false
			maid:Destroy()
		end
	end

	v2.Destroy = v2.Disconnect
	setmetatable(v2, {
		__call = function(p2, ...)
			return p2.Destroy(...)
		end
	})
	maid:Add(v2)
	maid:AddPromise(Promise.fromEvent(self.Stopped, function(p2)
		return p2.Instance == self.Instance
	end):andThen(v2.Destroy))
	assert(
		typeof(p) == "table",
		"Component:WhileHasComponent() expects a component class or an array of component classes."
	)
	local v3 = p.Tag == nil
	local v4 = not v3 and { p } or p

	local function getAllComponents()
		local components = {}

		for i, v5 in ipairs(v4) do
			local component = self:GetComponent(v5)

			if not component then
				return nil
			end

			components[i] = component
		end

		return components
	end

	local v5 = {}

	local function SetupIfAllPresent()
		local allComponents = getAllComponents()

		if not allComponents or v5[self.Instance] then
			return
		end

		local maid2 = maid:Add(Janitor.new(), "Destroy", self.Instance)
		v5[self.Instance] = maid2

		if v3 then
			allComponents = table.unpack(allComponents)
		end

		maid2:Add(task.spawn(callback, allComponents, maid2))

		for _, v6 in ipairs(v4) do
			maid2:AddPromise(Promise.fromEvent(v6.Stopped, function(p2)
				return p2.Instance == self.Instance
			end):andThen(function()
				maid2:Destroy()
				v5[self.Instance] = nil
			end))
		end
	end

	for _, v6 in ipairs(v4) do
		maid:Add(v6.Started:Connect(function(p2)
			if p2.Instance == self.Instance then
				SetupIfAllPresent()
			end
		end))
	end

	SetupIfAllPresent()
	return v2
end

function Component:ForEachSibling(...)
	warn("ForEachSibling is deprecated. Use WhileHasComponent instead.")
	return self:WhileHasComponent(...)
end

function Component.Destroy(p)
	local index = table.find(classes, p)

	if index then
		table.remove(classes, index)
	end

	p[symbol5]:Destroy()
end

return Component