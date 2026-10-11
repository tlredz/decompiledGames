local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local number = luaupolyfill.Number
local err = luaupolyfill.Error
local Shared = require(script.Parent.Parent:WaitForChild("shared"))
local console = Shared.console
require(script.Parent.Parent:WaitForChild("shared"))
require(script.Parent:WaitForChild("ReactInternalTypes"))
local ReactFiberStacknew = require(script.Parent:WaitForChild("ReactFiberStack.new"))
local ReactFiberLane = require(script.Parent:WaitForChild("ReactFiberLane"))
local ReactUpdateQueuenew = require(script.Parent:WaitForChild("ReactUpdateQueue.new"))
local ReactFiberHostConfig = require(script.Parent:WaitForChild("ReactFiberHostConfig"))
local isPrimaryRenderer = ReactFiberHostConfig.isPrimaryRenderer
local createCursor = ReactFiberStacknew.createCursor
local push = ReactFiberStacknew.push
local pop = ReactFiberStacknew.pop
local MaxInts = require(script.Parent:WaitForChild("MaxInts"))
local MAX_SIGNED_31_BIT_INT = MaxInts.MAX_SIGNED_31_BIT_INT
local ReactWorkTags = require(script.Parent:WaitForChild("ReactWorkTags"))
local ContextProvider = ReactWorkTags.ContextProvider
local ClassComponent = ReactWorkTags.ClassComponent
local NoLanes = ReactFiberLane.NoLanes
local NoTimestamp = ReactFiberLane.NoTimestamp
local isSubsetOfLanes = ReactFiberLane.isSubsetOfLanes
local includesSomeLane = ReactFiberLane.includesSomeLane
local mergeLanes = ReactFiberLane.mergeLanes
local pickArbitraryLane = ReactFiberLane.pickArbitraryLane
local Shared2 = require(script.Parent.Parent:WaitForChild("shared"))
local objectIs = Shared2.objectIs
local createUpdate = ReactUpdateQueuenew.createUpdate
local ForceUpdate = ReactUpdateQueuenew.ForceUpdate
local New = {}
local cursor = createCursor(nil)
local currentRenderer = _G.__DEV__ and {} or nil
local v = nil
local v2 = nil
local v3 = nil
local v4 = false

function New.resetContextDependencies()
	v = nil
	v2 = nil
	v3 = nil

	if _G.__DEV__ then
		v4 = false
	end
end

function New.enterDisallowedContextReadInDEV()
	if _G.__DEV__ then
		v4 = true
	end
end

function New.exitDisallowedContextReadInDEV()
	if _G.__DEV__ then
		v4 = false
	end
end

function New.pushProvider(p, currentValue)
	local context = p.type._context

	if isPrimaryRenderer then
		push(cursor, context._currentValue, p)
		context._currentValue = currentValue

		if _G.__DEV__ then
			if context._currentRenderer ~= nil and context._currentRenderer ~= currentRenderer then
				console.error("Detected multiple renderers concurrently rendering the same context provider. This is currently unsupported.")
			end

			context._currentRenderer = currentRenderer
		end
	else
		push(cursor, context._currentValue2, p)
		context._currentValue2 = currentValue

		if _G.__DEV__ then
			if context._currentRenderer2 ~= nil and context._currentRenderer2 ~= currentRenderer then
				console.error("Detected multiple renderers concurrently rendering the same context provider. This is currently unsupported.")
			end

			context._currentRenderer2 = currentRenderer
		end
	end
end

function New.popProvider(p)
	local current = cursor.current
	pop(cursor, p)
	local context = p.type._context

	if isPrimaryRenderer then
		context._currentValue = current
	else
		context._currentValue2 = current
	end
end

function New:calculateChangedBits(p, p2)
	if objectIs(p2, p) then
		return 0
	end

	local v5 = MAX_SIGNED_31_BIT_INT

	if typeof(self._calculateChangedBits) == "function" then
		v5 = self._calculateChangedBits(p2, p)
	end

	return (math.floor(v5))
end

function New.scheduleWorkOnParentPath(return_, p)
	while return_ ~= nil do
		local alternate = return_.alternate

		if isSubsetOfLanes(return_.childLanes, p) then
			if alternate == nil or isSubsetOfLanes(alternate.childLanes, p) then
				break
			else
				alternate.childLanes = mergeLanes(alternate.childLanes, p)
			end
		else
			return_.childLanes = mergeLanes(return_.childLanes, p)

			if alternate ~= nil then
				alternate.childLanes = mergeLanes(alternate.childLanes, p)
			end
		end

		return_ = return_.return_
	end
end

function New.propagateContextChange(return_, p, p2: number, p3)
	local child = return_.child

	if child ~= nil then
		child.return_ = return_
	end

	while child ~= nil do
		local dependencies = child.dependencies
		local child2

		if dependencies == nil then
			if child.tag == ContextProvider then
				if child.type ~= return_.type then
					child2 = child.child
				end
			else
				child2 = child.child
			end
		else
			child2 = child.child
			local firstContext = dependencies.firstContext

			while firstContext ~= nil do
				if firstContext.context == p and bit32.band(firstContext.observedBits, p2) ~= 0 then
					if child.tag == ClassComponent then
						local update = createUpdate(NoTimestamp, pickArbitraryLane(p3))
						update.tag = ForceUpdate
						local updateQueue = child.updateQueue

						if updateQueue ~= nil then
							local Shared3 = updateQueue.shared
							local pending = Shared3.pending

							if pending == nil then
								update.next = update
							else
								update.next = pending.next
								pending.next = update
							end

							Shared3.pending = update
						end
					end

					child.lanes = bit32.bor(child.lanes, p3)
					local alternate = child.alternate

					if alternate ~= nil then
						alternate.lanes = bit32.bor(alternate.lanes, p3)
					end

					New.scheduleWorkOnParentPath(child.return_, p3)
					dependencies.lanes = bit32.bor(dependencies.lanes, p3)
					break
				else
					firstContext = firstContext.next
				end
			end
		end

		if child2 == nil then
			child2 = child

			while child2 ~= nil do
				if child2 == return_ then
					child2 = nil
					break
				end

				local sibling = child2.sibling

				if sibling == nil then
					child2 = child2.return_
				else
					sibling.return_ = child2.return_
					child2 = sibling
					break
				end
			end
		else
			child2.return_ = child
		end

		child = child2
	end
end

function New.prepareToReadContext(p, p2, callback)
	v = p
	v2 = nil
	v3 = nil
	local dependencies = p.dependencies

	if dependencies ~= nil and dependencies.firstContext ~= nil then
		if includesSomeLane(dependencies.lanes, p2) then
			callback()
		end

		dependencies.firstContext = nil
	end
end

function New:readContext(MAX_SAFE_INTEGER)
	if _G.__DEV__ and v4 then
		console.error("Context can only be read while React is rendering. In classes, you can read it in the render method or getDerivedStateFromProps. In function components, you can read it directly in the function body, but not inside Hooks like useReducer() or useMemo().")
	end

	if v3 ~= self and MAX_SAFE_INTEGER ~= false and MAX_SAFE_INTEGER ~= 0 then
		if typeof(MAX_SAFE_INTEGER) ~= "number" or MAX_SAFE_INTEGER == number.MAX_SAFE_INTEGER then
			v3 = self
			MAX_SAFE_INTEGER = number.MAX_SAFE_INTEGER
		end

		local v5 = { context = self, observedBits = MAX_SAFE_INTEGER, next = nil }

		if v2 == nil then
			if v == nil then
				error(err.new("Context can only be read while React is rendering. In classes, you can read it in the render method or getDerivedStateFromProps. In function components, you can read it directly in the function body, but not inside Hooks like useReducer() or useMemo()."))
			end

			v2 = v5
			v.dependencies = { lanes = NoLanes, firstContext = v5, responders = nil }
		else
			v2.next = v5
			v2 = v5
		end
	end

	if isPrimaryRenderer then
		return self._currentValue
	end

	return self._currentValue2
end

return New