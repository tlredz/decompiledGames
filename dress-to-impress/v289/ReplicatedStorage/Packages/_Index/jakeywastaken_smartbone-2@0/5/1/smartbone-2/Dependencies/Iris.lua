require(script.Types)
local Iris = {}
local Internal = require(script.Internal)
local internal = Internal(Iris)
Iris.Disabled = false
Iris.Args = {}
Iris.Events = {}

function Iris.HasInit()
	return internal._started
end

function Iris.Init(playerGui, heartbeat)
	if playerGui == nil then
		local Players = game:GetService("Players")
		playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	end

	if heartbeat == nil then
		local RunService = game:GetService("RunService")
		heartbeat = RunService.Heartbeat
	end

	internal.parentInstance = playerGui
	assert(internal._started == false, "Iris.Init can only be called once.")
	internal._started = true
	internal._generateRootInstance()
	internal._generateSelectionImageObject()
	task.spawn(function()
		if typeof(heartbeat) == "function" then
			while true do
				heartbeat()
				internal._cycle()
			end
		elseif heartbeat ~= nil then
			heartbeat:Connect(function()
				internal._cycle()
			end)
		end
	end)
	return Iris
end

function Iris:Connect(callback)
	if internal._started == false then
		warn("Iris:Connect() was called before calling Iris.Init(), the connected function will never run")
	end

	table.insert(internal._connectedFunctions, callback)
end

function Iris:Append()
	local parentWidget = internal._GetParentWidget()
	local parent

	if internal._config.Parent then
		parent = internal._config.Parent
	else
		parent = internal._widgets[parentWidget.type].ChildAdded(parentWidget, {
			type = "userInstance"
		})
	end

	self.Parent = parent
end

function Iris.End()
	if internal._stackIndex == 1 then
		error("Callback has too many calls to Iris.End()", 2)
	end

	internal._IDStack[internal._stackIndex] = nil
	internal._stackIndex -= 1
end

function Iris.ForceRefresh()
	internal._globalRefreshRequested = true
end

function Iris.UpdateGlobalConfig(items)
	for k, item in items do
		internal._rootConfig[k] = item
	end

	Iris.ForceRefresh()
end

function Iris.PushConfig(p)
	local state = Iris.State(-1)

	if state.value == -1 then
		state:set(p)
	elseif internal._deepCompare(state:get(), p) == false then
		internal._localRefreshActive = true
		state:set(p)
	end

	internal._config = setmetatable(p, { __index = internal._config })
end

function Iris.PopConfig()
	internal._localRefreshActive = false
	internal._config = getmetatable(internal._config).__index
end

Iris.TemplateConfig = require(script.config)
Iris.UpdateGlobalConfig(Iris.TemplateConfig.colorDark)
Iris.UpdateGlobalConfig(Iris.TemplateConfig.sizeDefault)
Iris.UpdateGlobalConfig(Iris.TemplateConfig.utilityDefault)
internal._globalRefreshRequested = false

function Iris.PushId(value)
	assert(typeof(value) == "string", "Iris expected Iris.PushId id to PushId to be a string.")
	internal._pushedId = tostring(value)
end

function Iris.PopId()
	internal._pushedId = nil
end

function Iris.SetNextWidgetID(nextWidgetId)
	internal._nextWidgetId = nextWidgetId
end

function Iris.State(p)
	local id = internal._getID(2)

	if internal._states[id] then
		return internal._states[id]
	end

	internal._states[id] = { value = p, ConnectedWidgets = {}, ConnectedFunctions = {} }
	setmetatable(internal._states[id], internal.StateClass)
	return internal._states[id]
end

function Iris.WeakState(p)
	local id = internal._getID(2)

	if internal._states[id] then
		if #internal._states[id].ConnectedWidgets ~= 0 then
			return internal._states[id]
		end

		internal._states[id] = nil
	end

	internal._states[id] = { value = p, ConnectedWidgets = {}, ConnectedFunctions = {} }
	setmetatable(internal._states[id], internal.StateClass)
	return internal._states[id]
end

function Iris.ComputedState(object, callback)
	local id = internal._getID(2)

	if internal._states[id] then
		return internal._states[id]
	end

	internal._states[id] = {
		value = callback(object.value),
		ConnectedWidgets = {},
		ConnectedFunctions = {}
	}
	object:onChange(function(p)
		internal._states[id]:set(callback(p))
	end)
	setmetatable(internal._states[id], internal.StateClass)
	return internal._states[id]
end

local demoWindow = require(script.demoWindow)
Iris.ShowDemoWindow = demoWindow(Iris)
local widgets = require(script.widgets)
widgets(internal)
local API = require(script.API)
API(Iris)
return Iris