require(script.Parent.Types)
return function(state)
	local result = {
		_started = false,
		_cycleTick = 0,
		_globalRefreshRequested = false,
		_localRefreshActive = false,
		_widgets = {},
		_widgetCount = 0,
		_stackIndex = 1,
		["_rootInstance"] = nil
	}
	result._rootWidget = { ID = "R", type = "Root", Instance = result._rootInstance, ZIndex = 0 }
	result._lastWidget = result._rootWidget
	result._rootConfig = {}
	result._config = result._rootConfig
	result._IDStack = { "R" }
	result._usedIDs = {}
	result._pushedId = nil
	result._nextWidgetId = nil
	result._states = {}
	result._postCycleCallbacks = {}
	result._connectedFunctions = {}
	result._cycleCoroutine = coroutine.create(function()
		while true do
			for _, callback in result._connectedFunctions do
				local success, result2 = pcall(callback)

				if not success then
					result._stackIndex = 1
					coroutine.yield(false, result2)
				end

				if result._stackIndex == 1 then
					continue
				end

				result._stackIndex = 1
				error("Callback has too few calls to Iris.End()", 0)
			end

			coroutine.yield(true)
		end
	end)
	local class = {}
	class.__index = class

	function class.get(p)
		return p.value
	end

	function class:set(p)
		if p == self.value then
			return self.value
		end

		self.value = p

		for _, connectedWidget in self.ConnectedWidgets do
			result._widgets[connectedWidget.type].UpdateState(connectedWidget)
		end

		for _, connectedFunction in self.ConnectedFunctions do
			connectedFunction(p)
		end

		return self.value
	end

	function class.onChange(p, callback)
		table.insert(p.ConnectedFunctions, callback)
	end

	result.StateClass = class

	function result._cycle()
		if state.Disabled then
			return
		end

		result._rootWidget.lastCycleTick = result._cycleTick

		if result._rootInstance == nil or result._rootInstance.Parent == nil then
			state.ForceRefresh()
		end

		for _, v in result._lastVDOM do
			if v.lastCycleTick ~= result._cycleTick then
				result._DiscardWidget(v)
			end
		end

		result._lastVDOM = result._VDOM
		result._VDOM = result._generateEmptyVDOM()
		task.spawn(function()
			for _, postCycleCallback in result._postCycleCallbacks do
				postCycleCallback()
			end
		end)

		if result._globalRefreshRequested then
			result._generateSelectionImageObject()
			result._globalRefreshRequested = false

			for _, v in result._lastVDOM do
				result._DiscardWidget(v)
			end

			result._generateRootInstance()
			result._lastVDOM = result._generateEmptyVDOM()
		end

		result._cycleTick += 1
		result._widgetCount = 0
		table.clear(result._usedIDs)

		if
			result.parentInstance:IsA("GuiBase2d")
			and math.min(result.parentInstance.AbsoluteSize.X, result.parentInstance.AbsoluteSize.Y) < 100
		then
			error("Iris Parent Instance is too small")
		end

		if (result.parentInstance:IsA("GuiBase2d") or result.parentInstance:IsA("CoreGui") or result.parentInstance:IsA("PluginGui") or result.parentInstance:IsA("PlayerGui")) == false then
			error("Iris Parent Instance cant contain GUI")
		end

		local RunService = game:GetService("RunService")

		if RunService:IsStudio() then
			for _, connectedFunction in result._connectedFunctions do
				connectedFunction()
			end
		else
			local v = coroutine.status(result._cycleCoroutine)

			if v == "suspended" then
				local _, v2, v3 = coroutine.resume(result._cycleCoroutine)

				if v2 == false then
					error(v3, 0)
				end
			elseif v == "running" then
				error("Iris cycleCoroutine took to long to yield. Connected functions should not yield.")
			else
				error("unrecoverable state")
			end
		end
	end

	function result._NoOp() end

	function result.WidgetConstructor(p: string, p2)
		local v = {
			All = {
				Required = {
					"Generate",
					"Discard",
					"Update",
					"Args",
					"Events",
					"hasChildren",
					"hasState"
				},
				Optional = {}
			},
			IfState = {
				Required = { "GenerateState", "UpdateState" },
				Optional = {}
			},
			IfChildren = {
				Required = { "ChildAdded" },
				Optional = { "ChildDiscarded" }
			}
		}
		local v2 = {}

		for _, v3 in v.All.Required do
			assert(p2[v3] ~= nil, `field {v3} is missing from widget {p}, it is required for all widgets`)
			v2[v3] = p2[v3]
		end

		for _, v3 in v.All.Optional do
			if p2[v3] == nil then
				v2[v3] = result._NoOp
			else
				v2[v3] = p2[v3]
			end
		end

		if p2.hasState then
			for _, v3 in v.IfState.Required do
				assert(
					p2[v3] ~= nil,
					`field {v3} is missing from widget {p}, it is required for all widgets with state`
				)
				v2[v3] = p2[v3]
			end

			for _, v3 in v.IfState.Optional do
				if p2[v3] == nil then
					v2[v3] = result._NoOp
				else
					v2[v3] = p2[v3]
				end
			end
		end

		if p2.hasChildren then
			for _, v3 in v.IfChildren.Required do
				assert(
					p2[v3] ~= nil,
					`field {v3} is missing from widget {p}, it is required for all widgets with children`
				)
				v2[v3] = p2[v3]
			end

			for _, v3 in v.IfChildren.Optional do
				if p2[v3] == nil then
					v2[v3] = result._NoOp
				else
					v2[v3] = p2[v3]
				end
			end
		end

		result._widgets[p] = v2
		state.Args[p] = v2.Args
		local argNames = {}

		for k, arg in v2.Args do
			argNames[arg] = k
		end

		v2.ArgNames = argNames

		for k, _ in v2.Events do
			if state.Events[k] ~= nil then
				continue
			end

			local v3 = k

			state.Events[k] = function()
				return result._EventCall(result._lastWidget, v3)
			end
		end
	end

	function result._Insert(p: string, p2, p3)
		local lastWidget = nil
		local id = result._getID(3)
		local widget = result._widgets[p]
		result._widgetCount += 1

		if result._VDOM[id] then
			return result._ContinueWidget(id, p)
		end

		local providedArguments = {}

		if p2 ~= nil then
			for k, v in type(p2) ~= "table" and { p2 } or p2 do
				providedArguments[widget.ArgNames[k]] = v
			end
		end

		table.freeze(providedArguments)

		if result._lastVDOM[id] and p == result._lastVDOM[id].type then
			if result._localRefreshActive then
				result._DiscardWidget(result._lastVDOM[id])
			else
				lastWidget = result._lastVDOM[id]
			end
		end

		if lastWidget == nil then
			lastWidget = result._GenNewWidget(p, providedArguments, p3, id)
		end

		if result._deepCompare(lastWidget.providedArguments, providedArguments) == false then
			lastWidget.arguments = result._deepCopy(providedArguments)
			lastWidget.providedArguments = providedArguments
			widget.Update(lastWidget)
		end

		lastWidget.lastCycleTick = result._cycleTick

		if widget.hasChildren then
			result._stackIndex += 1
			result._IDStack[result._stackIndex] = lastWidget.ID
		end

		result._VDOM[id] = lastWidget
		result._lastWidget = lastWidget
		return lastWidget
	end

	function result._GenNewWidget(p: string, providedArguments, state2, id)
		local v = result._IDStack[result._stackIndex]
		local widget = result._widgets[p]
		local class2 = {}
		setmetatable(class2, class2)
		class2.ID = id
		class2.type = p
		class2.parentWidget = result._VDOM[v]
		class2.trackedEvents = {}
		class2.ZIndex = class2.parentWidget.ZIndex + result._widgetCount * 64 + result._config.ZIndexOffset
		class2.Instance = widget.Generate(class2)
		local instance = class2.Instance
		local parent

		if result._config.Parent then
			parent = result._config.Parent
		else
			parent = result._widgets[class2.parentWidget.type].ChildAdded(class2.parentWidget, class2)
		end

		instance.Parent = parent
		class2.providedArguments = providedArguments
		class2.arguments = result._deepCopy(providedArguments)
		widget.Update(class2)
		local stateMT

		if widget.hasState then
			if state2 then
				for k, v2 in state2 do
					if not (type(v2) ~= "table" or getmetatable(v2) ~= result.StateClass) then
						continue
					end

					state2[k] = result._widgetState(class2, k, v2)
				end

				class2.state = state2

				for _, v2 in state2 do
					v2.ConnectedWidgets[class2.ID] = class2
				end
			else
				class2.state = {}
			end

			widget.GenerateState(class2)
			widget.UpdateState(class2)
			class2.stateMT = {}
			setmetatable(class2.state, class2.stateMT)
			class2.__index = class2.state
			stateMT = class2.stateMT
		else
			stateMT = class2
		end

		function stateMT.__index(_, p2: string)
			return function()
				return result._EventCall(class2, p2)
			end
		end

		return class2
	end

	function result._ContinueWidget(p, p2: string)
		local widget = result._widgets[p2]
		local lastWidget = result._VDOM[p]

		if widget.hasChildren then
			result._stackIndex += 1
			result._IDStack[result._stackIndex] = lastWidget.ID
		end

		result._lastWidget = lastWidget
		return lastWidget
	end

	function result._DiscardWidget(p)
		local parentWidget = p.parentWidget

		if parentWidget then
			result._widgets[parentWidget.type].ChildDiscarded(parentWidget, p)
		end

		result._widgets[p.type].Discard(p)
	end

	function result._widgetState(p, p2: string, p3)
		local v = p.ID .. p2

		if result._states[v] then
			result._states[v].ConnectedWidgets[p.ID] = p
			return result._states[v]
		end

		local states = result._states
		states[v] = {
			value = p3,
			ConnectedWidgets = { [p.ID] = p },
			ConnectedFunctions = {}
		}
		setmetatable(result._states[v], result.StateClass)
		return result._states[v]
	end

	function result._EventCall(p, p2: string)
		local event = result._widgets[p.type].Events[p2]
		assert(event ~= nil, `widget {p.type} has no event of name {p2}`)

		if p.trackedEvents[p2] == nil then
			event.Init(p)
			p.trackedEvents[p2] = true
		end

		return event.Get(p)
	end

	function result._GetParentWidget()
		return result._VDOM[result._IDStack[result._stackIndex]]
	end

	function result._generateEmptyVDOM()
		return { R = result._rootWidget }
	end

	function result._generateRootInstance()
		result._rootInstance = result._widgets.Root.Generate(result._widgets.Root)
		result._rootInstance.Parent = result.parentInstance
		result._rootWidget.Instance = result._rootInstance
	end

	function result._generateSelectionImageObject()
		if result.SelectionImageObject then
			result.SelectionImageObject:Destroy()
		end

		local frame = Instance.new("Frame")
		frame.Position = UDim2.fromOffset(-1, -1)
		frame.Size = UDim2.new(1, 2, 1, 2)
		frame.BackgroundColor3 = result._config.SelectionImageObjectColor
		frame.BackgroundTransparency = result._config.SelectionImageObjectTransparency
		frame.BorderSizePixel = 0
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Thickness = 1
		uiStroke.Color = result._config.SelectionImageObjectBorderColor
		uiStroke.Transparency = result._config.SelectionImageObjectBorderTransparency
		uiStroke.LineJoinMode = Enum.LineJoinMode.Round
		uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		uiStroke.Parent = frame
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0, 2)
		uiCorner.Parent = frame
		result.SelectionImageObject = frame
	end

	function result._getID(value: number)
		if result._nextWidgetId then
			local nextWidgetId = result._nextWidgetId
			result._nextWidgetId = nil
			return nextWidgetId
		else
			local v = 1 + (value or 1)
			local v2 = debug.info(v, "l")
			local v3 = ""

			while v2 ~= -1 and v2 ~= nil do
				v3 ..= "+" .. v2
				v += 1
				v2 = debug.info(v, "l")
			end

			if result._usedIDs[v3] then
				result._usedIDs[v3] += 1
			else
				result._usedIDs[v3] = 1
			end

			local v4

			if result._pushedId then
				v4 = result._pushedId
			else
				v4 = result._usedIDs[v3]
			end

			return v3 .. ":" .. v4
		end
	end

	function result._deepCompare(items, p)
		for k, item in items do
			local v = p[k]

			if type(item) == "table" then
				if not v or type(v) ~= "table" or result._deepCompare(item, v) == false then
					return false
				end
			elseif type(item) ~= type(v) or item ~= v then
				return false
			end
		end

		return true
	end

	function result._deepCopy(items)
		local result2 = {}

		for k, item in pairs(items) do
			if type(item) == "table" then
				item = result._deepCopy(item)
			end

			result2[k] = item
		end

		return result2
	end

	result._lastVDOM = result._generateEmptyVDOM()
	result._VDOM = result._generateEmptyVDOM()
	state.Internal = result
	state._config = result._config
	return result
end