local function unimplemented(p: string)
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("UNIMPLEMENTED ERROR: " .. p)
	error("FIXME (roblox): " .. p .. " is unimplemented")
end

local parent = script.Parent.Parent
local ReactGlobals = require(parent.ReactGlobals)
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error
local Object = LuauPolyfill.Object
local __DEV__ = ReactGlobals.__DEV__
local React = require(parent.React)
local createRef = React.createRef
local React2 = require(parent.React)
local createBinding = React2.createBinding
local Shared = require(parent.Shared)
local console = Shared.console
require(parent.Shared)
require(script.Parent.ReactInternalTypes)
local ReactFiberLane = require(script.Parent.ReactFiberLane)
local ReactHookEffectTags = require(script.Parent.ReactHookEffectTags)
local Shared2 = require(parent.Shared)
local ReactSharedInternals = Shared2.ReactSharedInternals
local Shared3 = require(parent.Shared)
local ReactFeatureFlags = Shared3.ReactFeatureFlags
local enableDebugTracing = ReactFeatureFlags.enableDebugTracing
local enableSchedulingProfiler = ReactFeatureFlags.enableSchedulingProfiler
local enableNewReconciler = ReactFeatureFlags.enableNewReconciler
local enableDoubleInvokingEffects = ReactFeatureFlags.enableDoubleInvokingEffects
local ReactTypeOfMode = require(script.Parent.ReactTypeOfMode)
local DebugTracingMode = ReactTypeOfMode.DebugTracingMode
local NoLane = ReactFiberLane.NoLane
local NoLanes = ReactFiberLane.NoLanes
local isSubsetOfLanes = ReactFiberLane.isSubsetOfLanes
local mergeLanes = ReactFiberLane.mergeLanes
local removeLanes = ReactFiberLane.removeLanes
local markRootEntangled = ReactFiberLane.markRootEntangled
local markRootMutableRead = ReactFiberLane.markRootMutableRead
local ReactFiberNewContextnew = require(script.Parent["ReactFiberNewContext.new"])
local readContext = ReactFiberNewContextnew.readContext
local ReactFiberFlags = require(script.Parent.ReactFiberFlags)
local Update = ReactFiberFlags.Update
local Passive = ReactFiberFlags.Passive
local PassiveStatic = ReactFiberFlags.PassiveStatic
local MountLayoutDev = ReactFiberFlags.MountLayoutDev
local MountPassiveDev = ReactFiberFlags.MountPassiveDev
local HasEffect = ReactHookEffectTags.HasEffect
local Layout = ReactHookEffectTags.Layout
local passive = ReactHookEffectTags.Passive
local ReactFiberWorkLoopnew = require(script.Parent["ReactFiberWorkLoop.new"])
local warnIfNotCurrentlyActingUpdatesInDEV = ReactFiberWorkLoopnew.warnIfNotCurrentlyActingUpdatesInDEV
local scheduleUpdateOnFiber = ReactFiberWorkLoopnew.scheduleUpdateOnFiber
local warnIfNotScopedWithMatchingAct = ReactFiberWorkLoopnew.warnIfNotScopedWithMatchingAct
local requestEventTime = ReactFiberWorkLoopnew.requestEventTime
local requestUpdateLane = ReactFiberWorkLoopnew.requestUpdateLane
local markSkippedUpdateLanes = ReactFiberWorkLoopnew.markSkippedUpdateLanes
local getWorkInProgressRoot = ReactFiberWorkLoopnew.getWorkInProgressRoot
local warnIfNotCurrentlyActingEffectsInDEV = ReactFiberWorkLoopnew.warnIfNotCurrentlyActingEffectsInDEV
local Shared4 = require(parent.Shared)
local invariant = Shared4.invariant
local Shared5 = require(parent.Shared)
local getComponentName = Shared5.getComponentName

local function is(p, p2) -- 9 equivalent calls inferred from this helper
	if p == p2 and (p ~= 0 or 1 / p == 1 / p2) then
		return true
	elseif p == p then
		return false
	else
		return p2 ~= p2
	end
end

local ReactFiberBeginWorknew = require(script.Parent["ReactFiberBeginWork.new"])
local markWorkInProgressReceivedUpdate = ReactFiberBeginWorknew.markWorkInProgressReceivedUpdate
local ReactFiberHydrationContextnew = require(script.Parent["ReactFiberHydrationContext.new"])
local getIsHydrating = ReactFiberHydrationContextnew.getIsHydrating
local ReactFiberHostConfig = require(script.Parent.ReactFiberHostConfig)
local makeClientId = ReactFiberHostConfig.makeClientId
local ReactMutableSourcenew = require(script.Parent["ReactMutableSource.new"])
local warnAboutMultipleRenderersDEV = ReactMutableSourcenew.warnAboutMultipleRenderersDEV
local getWorkInProgressVersion = ReactMutableSourcenew.getWorkInProgressVersion
local setWorkInProgressVersion = ReactMutableSourcenew.setWorkInProgressVersion
local markSourceAsDirty = ReactMutableSourcenew.markSourceAsDirty
local DebugTracing = require(script.Parent.DebugTracing)
local logStateUpdateScheduled = DebugTracing.logStateUpdateScheduled
local SchedulingProfiler = require(script.Parent.SchedulingProfiler)
local markStateUpdateScheduled = SchedulingProfiler.markStateUpdateScheduled
local ReactCurrentDispatcher = ReactSharedInternals.ReactCurrentDispatcher
local SafeFlags = require(parent.SafeFlags)
local v = SafeFlags.createGetFFlag("ReactCleanQueueOnUpdateBailout")()
local v2 = __DEV__ and {} or nil
local New = {}
local v3 = NoLanes
local v4 = nil
local v5 = nil
local v6 = nil
local flag = false
local flag2 = false
local v7 = nil
local debugHookTypes = nil
local count = 0
local current2 = nil
local current3 = nil
local current4 = nil
local v8 = nil
local current5 = nil
local current6 = nil
local current7 = nil

local function getHighestIndex(items) -- 2 equivalent calls inferred from this helper
	local v9 = 0

	for k, _ in items do
		if v9 < k then
			v9 = k
		end
	end

	return v9
end

local function isArrayOrSparseArray(items)
	if type(items) ~= "table" then
		return false
	end

	for k, _ in items do
		if type(k) ~= "number" then
			return false
		end
	end

	return true
end

local function mountHookTypesDev() -- 26 equivalent calls inferred from this helper
	if __DEV__ then
		local v9 = v7

		if debugHookTypes == nil then
			debugHookTypes = { v9 }
		else
			table.insert(debugHookTypes, v9)
		end
	end
end

function updateHookTypesDev()
	if __DEV__ then
		local v9 = v7

		if debugHookTypes ~= nil then
			count += 1

			if debugHookTypes[count] ~= v9 then
				warnOnHookMismatchInDev(v9)
			end
		end
	end
end

local function checkDepsAreArrayDev(items) -- 6 equivalent calls inferred from this helper
	if __DEV__ and items ~= nil then
		local v9

		if type(items) == "table" then
			local flag3 = true

			for k, _ in items do
				if type(k) == "number" then
					continue
				end

				v9 = false
				flag3 = false
				break
			end

			if flag3 then
				v9 = true
			end
		else
			v9 = false
		end

		if not v9 then
			console.error(
				"%s received a final argument that is not an array (instead, received `%s`). When specified, the final argument must be an array.",
				v7,
				(type(items))
			)
		end
	end
end

function warnOnHookMismatchInDev(p)
	if __DEV__ then
		local v9 = getComponentName(v4.type) or "Component"

		if not v2[v9] then
			v2[v9] = true

			if debugHookTypes ~= nil then
				local v10 = ""

				for i = 1, count do
					local v11 = debugHookTypes[i]
					local v12

					if i == count then
						v12 = p
					else
						v12 = v11
					end

					local v13 = tostring(i) .. ". " .. (v11 or "undefined")

					while string.len(v13) < 30 do
						v13 ..= " "
					end

					v10 ..= v13 .. v12 .. "\n"
				end

				console.error(
					"React has detected a change in the order of Hooks called by %s. This will lead to bugs and errors if not fixed. For more information, read the Rules of Hooks: https://reactjs.org/link/rules-of-hooks\n\n   Previous render            Next render\n   ------------------------------------------------------\n%s   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^\n",
					v9,
					v10
				)
			end
		end
	end
end

local function throwInvalidHookError()
	error(Error.new([[
Invalid hook call. Hooks can only be called inside of the body of a function component. This could happen for one of the following reasons:
1. You might have mismatching versions of React and the renderer (such as React DOM)
2. You might be breaking the Rules of Hooks
3. You might have more than one copy of React in the same app
See https://reactjs.org/link/invalid-hook-call for tips about how to debug and fix this problem.]]))
end

local function areHookInputsEqual(list, list2)
	if list2 == nil then
		if __DEV__ then
			console.error(
				"%s received a final argument during this render, but not during the previous render. Even though the final argument is optional, its type cannot change between renders.",
				v7
			)
		end

		return false
	else
		local highestIndex = getHighestIndex(list) -- inferred equivalent call
		local highestIndex2 = getHighestIndex(list2) -- inferred equivalent call

		if highestIndex ~= highestIndex2 then
			return false
		end

		for i = 1, math.min(highestIndex2, highestIndex) do
			if not is(list[i], list2[i]) then -- inferred equivalent call
				return false
			end
		end

		return true
	end
end

function New:bailoutHooks(p, p2)
	p.updateQueue = self.updateQueue

	if __DEV__ and enableDoubleInvokingEffects then
		p.flags = bit32.band(p.flags, (bit32.bnot((bit32.bor(MountPassiveDev, Passive, MountLayoutDev, Update)))))
	else
		p.flags = bit32.band(p.flags, (bit32.bnot((bit32.bor(Passive, Update)))))
	end

	self.lanes = removeLanes(self.lanes, p2)
end

local v9 = false

function New.resetHooksAfterThrow()
	ReactCurrentDispatcher.current = New.ContextOnlyDispatcher

	if flag then
		local memoizedState = v4.memoizedState

		while memoizedState ~= nil do
			local queue = memoizedState.queue

			if queue ~= nil then
				queue.pending = nil
			end

			memoizedState = memoizedState.next
		end

		flag = false
	end

	v3 = NoLanes
	v4 = nil
	v5 = nil
	v6 = nil

	if __DEV__ then
		debugHookTypes = nil
		count = 0
		v7 = nil
		v9 = false
	end

	flag2 = false
end

local function mountWorkInProgressHook() -- 8 equivalent calls inferred from this helper
	local v10 = {
		memoizedState = nil,
		baseState = nil,
		baseQueue = nil,
		queue = nil,
		next = nil
	}

	if v6 == nil then
		v4.memoizedState = v10
	else
		v6.next = v10
	end

	v6 = v10
	return v6
end

local function updateWorkInProgressHook()
	local memoizedState

	if v5 == nil then
		local alternate = v4.alternate

		if alternate ~= nil then
			memoizedState = alternate.memoizedState
		end
	else
		memoizedState = v5.next
	end

	local memoizedState2

	if v6 == nil then
		memoizedState2 = v4.memoizedState
	else
		memoizedState2 = v6.next
	end

	if memoizedState2 == nil then
		if memoizedState == nil then
			error(Error.new("Rendered more hooks than during the previous render."))
		end

		v5 = memoizedState
		local v10 = {
			memoizedState = v5.memoizedState,
			baseState = v5.baseState,
			baseQueue = v5.baseQueue,
			queue = v5.queue,
			next = nil
		}

		if v6 == nil then
			v6 = v10
			v4.memoizedState = v10
		else
			v6.next = v10
			v6 = v10
		end
	else
		v6 = memoizedState2
		local _next = v6.next
		v5 = memoizedState
	end

	return v6
end

function basicStateReducer(p, callback)
	if type(callback) == "function" then
		return callback(p)
	end

	return callback
end

function mountReducer(lastRenderedReducer, baseState, callback)
	local v10 = mountWorkInProgressHook() -- inferred equivalent call

	if callback ~= nil then
		baseState = callback(baseState)
	end

	v10.baseState = baseState
	v10.memoizedState = v10.baseState
	local queue = {
		pending = nil,
		dispatch = nil,
		lastRenderedReducer = lastRenderedReducer,
		lastRenderedState = baseState
	}
	v10.queue = queue
	local v11 = v4

	local function fn(p, ...)
		dispatchAction(v11, queue, p, ...)
	end

	queue.dispatch = fn
	return v10.memoizedState, fn
end

function updateReducer(lastRenderedReducer, _, _)
	local v10 = updateWorkInProgressHook()
	local queue = v10.queue
	assert(queue ~= nil, "Should have a queue. This is likely a bug in React. Please file an issue.")
	queue.lastRenderedReducer = lastRenderedReducer
	local v11 = v5
	local baseQueue = v11.baseQueue
	local pending = queue.pending

	if pending ~= nil then
		if baseQueue ~= nil then
			local nextNode = baseQueue.next
			baseQueue.next = pending.next
			pending.next = nextNode
		end

		v11.baseQueue = pending
		queue.pending = nil
		baseQueue = pending
	end

	if baseQueue ~= nil then
		local nextNode = baseQueue.next
		local baseState = v11.baseState
		local nextNode2 = nextNode
		local nextNode3 = nil
		local nextNode4 = nil
		local baseState2 = nil

		repeat
			local lane = nextNode2.lane

			if bit32.band(v3, lane) == lane then
				if nextNode3 ~= nil then
					nextNode3.next = {
						lane = NoLane,
						action = nextNode2.action,
						eagerReducer = nextNode2.eagerReducer,
						eagerState = nextNode2.eagerState,
						next = nil
					}
					nextNode3 = nextNode3.next
				end

				if nextNode2.eagerReducer == lastRenderedReducer then
					baseState = nextNode2.eagerState
				else
					baseState = lastRenderedReducer(baseState, nextNode2.action)
				end
			else
				local nextNode5 = {
					lane = lane,
					action = nextNode2.action,
					eagerReducer = nextNode2.eagerReducer,
					eagerState = nextNode2.eagerState,
					next = nil
				}

				if nextNode3 == nil then
					baseState2 = baseState
					nextNode4 = nextNode5
					nextNode3 = nextNode4
					nextNode4 = nextNode3
				else
					nextNode3.next = nextNode5
					nextNode3 = nextNode3.next
				end

				v4.lanes = mergeLanes(v4.lanes, lane)
				markSkippedUpdateLanes(lane)
			end

			nextNode2 = nextNode2.next
		until nextNode2 == nil or nextNode2 == nextNode

		if nextNode3 == nil then
			baseState2 = baseState
		else
			nextNode3.next = nextNode4
		end

		if not is(baseState, v10.memoizedState) then -- inferred equivalent call
			markWorkInProgressReceivedUpdate()
		end

		v10.memoizedState = baseState
		v10.baseState = baseState2
		v10.baseQueue = nextNode3
		queue.lastRenderedState = baseState
	end

	local dispatch = queue.dispatch
	return v10.memoizedState, dispatch
end

function rerenderReducer(lastRenderedReducer, _, _)
	local v10 = updateWorkInProgressHook()
	local queue = v10.queue
	assert(queue ~= nil, "Should have a queue. This is likely a bug in React. Please file an issue.")
	queue.lastRenderedReducer = lastRenderedReducer
	local dispatch = queue.dispatch
	local pending = queue.pending
	local memoizedState = v10.memoizedState

	if pending == nil then
		return memoizedState, dispatch
	end

	queue.pending = nil
	local nextNode = pending.next
	local nextNode2 = nextNode

	repeat
		memoizedState = lastRenderedReducer(memoizedState, nextNode2.action)
		nextNode2 = nextNode2.next
	until nextNode2 == nextNode

	if not is(memoizedState, v10.memoizedState) then -- inferred equivalent call
		markWorkInProgressReceivedUpdate()
	end

	v10.memoizedState = memoizedState

	if v10.baseQueue == nil then
		v10.baseState = memoizedState
	end

	queue.lastRenderedState = memoizedState
	return memoizedState, dispatch
end

function readFromUnsubcribedMutableSource(p, p2, callback)
	if __DEV__ then
		warnAboutMultipleRenderersDEV(p2)
	end

	local version = p2._getVersion(p2._source)
	local workInProgressVersion = getWorkInProgressVersion(p2)
	local v10

	if workInProgressVersion == nil then
		v10 = isSubsetOfLanes(v3, p.mutableReadLanes)

		if v10 then
			setWorkInProgressVersion(p2, version)
		end
	else
		v10 = workInProgressVersion == version
	end

	if v10 then
		local v11 = callback(p2._source)

		if __DEV__ and type(v11) == "function" then
			console.error("Mutable source should not return a function as the snapshot value. Functions may close over mutable values and cause tearing.")
		end

		return v11
	else
		markSourceAsDirty(p2)
		error(Error.new("Cannot read from mutable source during the current render without tearing. This is a bug in React. Please file an issue."))
	end
end

function useMutableSource(p, source2, getSnapshot, subscribe2)
	local workInProgressRoot = getWorkInProgressRoot()
	invariant(
		workInProgressRoot ~= nil,
		"Expected a work-in-progress root. This is a bug in React. Please file an issue."
	)
	local getVersion = source2._getVersion
	local version = getVersion(source2._source)
	local current = ReactCurrentDispatcher.current
	assert(current ~= nil, "dispatcher was nil, this is a bug in React")
	local state, setState = current.useState(function()
		return readFromUnsubcribedMutableSource(workInProgressRoot, source2, getSnapshot)
	end)
	local v10 = state
	local v11 = v6
	local memoizedState = p.memoizedState

	if memoizedState.refs == nil then
		error((tostring(debug.traceback())))
	end

	local refs = memoizedState.refs
	local getSnapshot2 = refs.getSnapshot
	local source = memoizedState.source
	local subscribe = memoizedState.subscribe
	local v12 = v4
	p.memoizedState = { refs = refs, source = source2, subscribe = subscribe2 }
	current.useEffect(function()
		refs.getSnapshot = getSnapshot
		refs.setSnapshot = setState

		if not is(version, getVersion(source2._source)) then -- inferred equivalent call
			local snapshot = getSnapshot(source2._source)

			if __DEV__ and type(snapshot) == "function" then
				console.error("Mutable source should not return a function as the snapshot value. Functions may close over mutable values and cause tearing.")
			end

			if not is(v10, snapshot) then -- inferred equivalent call
				setState(snapshot)
				markRootMutableRead(workInProgressRoot, (requestUpdateLane(v12)))
			end

			markRootEntangled(workInProgressRoot, workInProgressRoot.mutableReadLanes)
		end
	end, { getSnapshot, source2, subscribe2 })
	current.useEffect(function()
		local function fn()
			local getSnapshot3 = refs.getSnapshot
			local setSnapshot = refs.setSnapshot
			local success, result = pcall(function()
				setSnapshot(getSnapshot3(source2._source))
				markRootMutableRead(workInProgressRoot, (requestUpdateLane(v12)))
			end)

			if not success then
				setSnapshot(function()
					error(result)
				end)
			end
		end

		local v13 = subscribe2(source2._source, fn)

		if __DEV__ and type(v13) ~= "function" then
			console.error("Mutable source subscribe function must return an unsubscribe function.")
		end

		return v13
	end, { source2, subscribe2 })
	local v13 = is(getSnapshot2, getSnapshot) -- inferred equivalent call
	local queue, v14

	if v13 then
		if is(source, source2) then -- inferred equivalent call
			if not is(subscribe, subscribe2) then -- inferred equivalent call
				queue = {
					pending = nil,
					dispatch = nil,
					lastRenderedReducer = basicStateReducer,
					lastRenderedState = v10
				}
				v14 = v4

				setState = function(...)
					dispatchAction(v14, queue, ...)
				end

				queue.dispatch = setState
				v11.queue = queue
				v11.baseQueue = nil
				v10 = readFromUnsubcribedMutableSource(workInProgressRoot, source2, getSnapshot)
				v11.baseState = v10
				v11.memoizedState = v11.baseState
			end
		else
			queue = {
				pending = nil,
				dispatch = nil,
				lastRenderedReducer = basicStateReducer,
				lastRenderedState = v10
			}
			v14 = v4

			setState = function(...)
				dispatchAction(v14, queue, ...)
			end

			queue.dispatch = setState
			v11.queue = queue
			v11.baseQueue = nil
			v10 = readFromUnsubcribedMutableSource(workInProgressRoot, source2, getSnapshot)
			v11.baseState = v10
			v11.memoizedState = v11.baseState
		end
	else
		queue = {
			pending = nil,
			dispatch = nil,
			lastRenderedReducer = basicStateReducer,
			lastRenderedState = v10
		}
		v14 = v4

		setState = function(...)
			dispatchAction(v14, queue, ...)
		end

		queue.dispatch = setState
		v11.queue = queue
		v11.baseQueue = nil
		v10 = readFromUnsubcribedMutableSource(workInProgressRoot, source2, getSnapshot)
		v11.baseState = v10
		v11.memoizedState = v11.baseState
	end

	return v10
end

function mountMutableSource(source, getSnapshot, subscribe)
	local v10 = mountWorkInProgressHook() -- inferred equivalent call
	v10.memoizedState = {
		refs = { getSnapshot = getSnapshot, setSnapshot = nil },
		source = source,
		subscribe = subscribe
	}
	return useMutableSource(v10, source, getSnapshot, subscribe)
end

function updateMutableSource(p, p2, p3)
	local v10 = updateWorkInProgressHook()
	return useMutableSource(v10, p, p2, p3)
end

function mountState(baseState)
	local v10 = mountWorkInProgressHook() -- inferred equivalent call

	if type(baseState) == "function" then
		baseState = baseState()
	end

	v10.baseState = baseState
	v10.memoizedState = v10.baseState
	local queue = {
		pending = nil,
		dispatch = nil,
		lastRenderedReducer = basicStateReducer,
		lastRenderedState = baseState
	}
	v10.queue = queue
	local v11 = v4

	local function fn(p, ...)
		dispatchAction(v11, queue, p, ...)
	end

	queue.dispatch = fn
	return v10.memoizedState, fn
end

function updateState(p)
	return updateReducer(basicStateReducer, p)
end

function rerenderState(p)
	return rerenderReducer(basicStateReducer, p)
end

local function pushEffect(tag, create, destroy, deps)
	local v10 = {
		tag = tag,
		create = create,
		destroy = destroy,
		deps = deps,
		next = nil
	}
	local updateQueue = v4.updateQueue

	if updateQueue == nil then
		local updateQueue2 = { lastEffect = nil }
		v4.updateQueue = updateQueue2
		v10.next = v10
		updateQueue2.lastEffect = v10
		return v10
	else
		local lastEffect = updateQueue.lastEffect

		if lastEffect == nil then
			updateQueue.lastEffect = v10
			v10.next = v10
			return v10
		else
			local nextNode = lastEffect.next
			lastEffect.next = v10
			v10.next = nextNode
			updateQueue.lastEffect = v10
			return v10
		end
	end
end

function mountBinding(p)
	local v10 = mountWorkInProgressHook() -- inferred equivalent call
	local binding, v11 = createBinding(p)
	v10.memoizedState = { binding, v11 }
	return binding, v11
end

function updateBinding(_)
	return unpack(updateWorkInProgressHook().memoizedState)
end

function mountRef(current)
	local v10 = mountWorkInProgressHook() -- inferred equivalent call
	local ref = createRef()
	ref.current = current
	v10.memoizedState = ref
	return ref
end

function updateRef(_)
	return updateWorkInProgressHook().memoizedState
end

local function mountEffectImpl(p, layout, fn, joined) -- 4 equivalent calls inferred from this helper
	local v10 = mountWorkInProgressHook() -- inferred equivalent call
	v4.flags = bit32.bor(v4.flags, p)
	v10.memoizedState = pushEffect(bit32.bor(HasEffect, layout), fn, nil, joined)
end

function updateEffectImpl(p, tag, create, deps)
	local v10 = updateWorkInProgressHook()
	local destroy

	if v5 ~= nil then
		local memoizedState = v5.memoizedState
		destroy = memoizedState.destroy

		if deps ~= nil and areHookInputsEqual(deps, memoizedState.deps) then
			v10.memoizedState = pushEffect(tag, create, destroy, deps)
			return
		end
	end

	v4.flags = bit32.bor(v4.flags, p)
	v10.memoizedState = pushEffect(bit32.bor(HasEffect, tag), create, destroy, deps)
end

local function mountEffect(create, deps)
	if __DEV__ and (type(_G.jest) ~= "nil" or ReactGlobals.__TESTEZ_RUNNING_TEST__) then
		warnIfNotCurrentlyActingEffectsInDEV(v4)
	end

	if __DEV__ and enableDoubleInvokingEffects then
		mountEffectImpl(bit32.bor(MountPassiveDev, Passive, PassiveStatic), passive, create, deps) -- inferred equivalent call
	else
		mountEffectImpl(bit32.bor(Passive, PassiveStatic), passive, create, deps) -- inferred equivalent call
	end
end

local function updateEffect(callback, p)
	if __DEV__ and (type(_G.jest) ~= "nil" or ReactGlobals.__TESTEZ_RUNNING_TEST__) then
		warnIfNotCurrentlyActingEffectsInDEV(v4)
	end

	updateEffectImpl(Passive, passive, callback, p)
end

local function mountLayoutEffect(create, deps)
	if __DEV__ and enableDoubleInvokingEffects then
		mountEffectImpl(bit32.bor(MountLayoutDev, Update), Layout, create, deps) -- inferred equivalent call
	else
		mountEffectImpl(Update, Layout, create, deps) -- inferred equivalent call
	end
end

local function updateLayoutEffect(callback, p)
	updateEffectImpl(Update, Layout, callback, p)
end

function imperativeHandleEffect(callback, callback2)
	if callback2 ~= nil and type(callback2) == "function" then
		callback2((callback()))
		return function()
			return callback2(nil)
		end
	end

	if callback2 == nil then
		return nil
	end

	if __DEV__ then
		local v10

		if getmetatable(callback2) == nil then
			v10 = false
		else
			v10 = #Object.keys(callback2) == 0
		end

		if not v10 then
			console.error(
				"Expected useImperativeHandle() first argument to either be a ref callback or React.createRef() object. Instead received: %s.",
				"an object with keys {" .. Array.join(Object.keys(callback2), ", ") .. "}"
			)
		end
	end

	callback2.current = callback()
	return function()
		callback2.current = nil
	end
end

function mountImperativeHandle(p, callback, p2)
	if __DEV__ and type(callback) ~= "function" then
		console.error(
			"Expected useImperativeHandle() second argument to be a function that creates a handle. Instead received: %s.",
			callback == nil and "nil" or type(callback)
		)
	end

	local joined

	if p2 ~= nil then
		joined = Array.concat(p2, { p })
	end

	if __DEV__ and enableDoubleInvokingEffects then
		return mountEffectImpl(bit32.bor(MountLayoutDev, Update), Layout, function()
			return imperativeHandleEffect(callback, p)
		end, joined)
	end

	return mountEffectImpl(Update, Layout, function()
		return imperativeHandleEffect(callback, p)
	end, joined)
end

function updateImperativeHandle(p, callback, p2)
	if __DEV__ and type(callback) ~= "function" then
		local v10 = not callback and "nil" or type(callback)
		console.error(
			"Expected useImperativeHandle() second argument to be a function that creates a handle. Instead received: %s.",
			v10
		)
	end

	local clone

	if p2 ~= nil then
		clone = table.clone(p2)
		table.insert(clone, p)
	end

	return updateEffectImpl(Update, Layout, function()
		return imperativeHandleEffect(callback, p)
	end, clone)
end

function mountDebugValue(_, _) end

local mountDebugValue2 = mountDebugValue

function mountCallback(p, p2)
	local mountWorkInProgressHook_2 = mountWorkInProgressHook() -- inferred equivalent call
	mountWorkInProgressHook_2.memoizedState = { p, p2 }
	return p
end

function updateCallback(p, p2)
	local v10 = updateWorkInProgressHook()
	local memoizedState = v10.memoizedState

	if memoizedState ~= nil and p2 ~= nil and areHookInputsEqual(p2, memoizedState[2]) then
		return memoizedState[1]
	end

	v10.memoizedState = { p, p2 }
	return p
end

function mountMemo(callback, p)
	local v10 = mountWorkInProgressHook() -- inferred equivalent call
	local v11 = { callback() }
	v10.memoizedState = { v11, p }
	return unpack(v11)
end

function updateMemo(callback, p)
	local v10 = updateWorkInProgressHook()
	local memoizedState = v10.memoizedState

	if memoizedState ~= nil and p ~= nil and areHookInputsEqual(p, memoizedState[2]) then
		return unpack(memoizedState[1])
	end

	local v11 = { callback() }
	v10.memoizedState = { v11, p }
	return unpack(v11)
end

function New.getIsUpdatingOpaqueValueInRenderPhaseInDEV()
	if __DEV__ then
		return false
	end

	return nil
end

function mountOpaqueIdentifier()
	local v10 = nil

	if __DEV__ then
		console.warn("!!! unimplemented: warnOnOpaqueIdentifierAccessInDEV")
	else
		v10 = makeClientId
	end

	if getIsHydrating() then
		print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
		print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
		print("UNIMPLEMENTED ERROR: ReactFiberHooks: getIsHydrating() true")
		error("FIXME (roblox): ReactFiberHooks: getIsHydrating() true is unimplemented")
		return nil
	else
		local v11 = v10()
		mountState(v11)
		return v11
	end
end

function updateOpaqueIdentifier()
	local v10, _ = updateState(nil)
	return v10
end

function rerenderOpaqueIdentifier()
	local v10, _ = rerenderState(nil)
	return v10
end

function dispatchAction(data, state, action, ...)
	if __DEV__ then
		local v10

		if select("#", ...) == 1 then
			v10 = select(1, ...)
		end

		if type(v10) == "function" then
			console.error("State updates from the useState() and useReducer() Hooks don't support the second callback argument. To execute a side effect after rendering, declare it in the component body with useEffect().")
		end
	end

	local v10 = requestEventTime()
	local lane = requestUpdateLane(data)
	local v11 = {
		lane = lane,
		action = action,
		eagerReducer = nil,
		eagerState = nil,
		next = nil
	}
	local pending = state.pending

	if pending == nil then
		v11.next = v11
	else
		v11.next = pending.next
		pending.next = v11
	end

	state.pending = v11
	local alternate = data.alternate

	if data == v4 or alternate ~= nil and alternate == v4 then
		flag = true
		flag2 = true
	else
		if data.lanes == NoLanes and (alternate == nil or alternate.lanes == NoLanes) then
			local lastRenderedReducer = state.lastRenderedReducer

			if lastRenderedReducer ~= nil then
				local current

				if __DEV__ then
					current = ReactCurrentDispatcher.current
					ReactCurrentDispatcher.current = current6
				end

				local lastRenderedState = state.lastRenderedState
				local success, result = pcall(lastRenderedReducer, lastRenderedState, action)

				if success then
					v11.eagerReducer = lastRenderedReducer
					v11.eagerState = result
				end

				if __DEV__ then
					ReactCurrentDispatcher.current = current
				end

				if is(result, lastRenderedState) then -- inferred equivalent call
					if not v then
						return
					end

					if pending == nil then
						state.pending = nil
						return
					else
						pending.next = v11.next
						state.pending = pending
					end

					return
				end
			end
		end

		if __DEV__ and (type(_G.jest) ~= "nil" or ReactGlobals.__TESTEZ_RUNNING_TEST__) then
			warnIfNotScopedWithMatchingAct(data)
			warnIfNotCurrentlyActingUpdatesInDEV(data)
		end

		scheduleUpdateOnFiber(data, lane, v10)
	end

	if __DEV__ and enableDebugTracing and bit32.band(data.mode, DebugTracingMode) ~= 0 then
		logStateUpdateScheduled(getComponentName(data.type) or "Unknown", lane, action)
	end

	if enableSchedulingProfiler then
		markStateUpdateScheduled(data, lane)
	end
end

local v10 = {
	readContext = readContext,
	useCallback = throwInvalidHookError,
	useContext = throwInvalidHookError,
	useEffect = throwInvalidHookError,
	useImperativeHandle = throwInvalidHookError,
	useLayoutEffect = throwInvalidHookError,
	useMemo = throwInvalidHookError,
	useReducer = throwInvalidHookError,
	useRef = throwInvalidHookError,
	useBinding = throwInvalidHookError,
	useState = throwInvalidHookError,
	useDebugValue = throwInvalidHookError,
	useMutableSource = throwInvalidHookError,
	useOpaqueIdentifier = throwInvalidHookError,
	unstable_isNewReconciler = enableNewReconciler
}
New.ContextOnlyDispatcher = v10
local v11 = {
	readContext = readContext,
	useCallback = mountCallback,
	useContext = readContext,
	useEffect = mountEffect,
	useImperativeHandle = mountImperativeHandle,
	useLayoutEffect = mountLayoutEffect,
	useMemo = mountMemo,
	useReducer = mountReducer,
	useRef = mountRef,
	useBinding = mountBinding,
	useState = mountState,
	useDebugValue = mountDebugValue,
	useMutableSource = mountMutableSource,
	useOpaqueIdentifier = mountOpaqueIdentifier,
	unstable_isNewReconciler = enableNewReconciler
}
local v12 = {
	readContext = readContext,
	useCallback = updateCallback,
	useContext = readContext,
	useEffect = updateEffect,
	useImperativeHandle = updateImperativeHandle,
	useLayoutEffect = updateLayoutEffect,
	useMemo = updateMemo,
	useReducer = updateReducer,
	useRef = updateRef,
	useBinding = updateBinding,
	useState = updateState,
	useDebugValue = mountDebugValue2,
	useMutableSource = updateMutableSource,
	useOpaqueIdentifier = updateOpaqueIdentifier,
	unstable_isNewReconciler = enableNewReconciler
}
local v13 = {
	readContext = readContext,
	useCallback = updateCallback,
	useContext = readContext,
	useEffect = updateEffect,
	useImperativeHandle = updateImperativeHandle,
	useLayoutEffect = updateLayoutEffect,
	useMemo = updateMemo,
	useReducer = rerenderReducer,
	useRef = updateRef,
	useBinding = updateBinding,
	useState = rerenderState,
	useDebugValue = mountDebugValue2,
	useMutableSource = updateMutableSource,
	useOpaqueIdentifier = rerenderOpaqueIdentifier,
	unstable_isNewReconciler = enableNewReconciler
}

if __DEV__ then
	current2 = {
		readContext = function(p, p2)
			return readContext(p, p2)
		end,
		useCallback = function(p, items)
			v7 = "useCallback"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(items) -- inferred equivalent call
			return mountCallback(p, items)
		end,
		useContext = function(p, p2)
			v7 = "useContext"
			mountHookTypesDev() -- inferred equivalent call
			return readContext(p, p2)
		end,
		useEffect = function(create, deps)
			v7 = "useEffect"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(deps) -- inferred equivalent call
			return mountEffect(create, deps)
		end,
		useImperativeHandle = function(p, callback, items)
			v7 = "useImperativeHandle"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(items) -- inferred equivalent call
			return mountImperativeHandle(p, callback, items)
		end,
		useLayoutEffect = function(create, deps)
			v7 = "useLayoutEffect"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(deps) -- inferred equivalent call
			return mountLayoutEffect(create, deps)
		end,
		useMemo = function(callback, items)
			v7 = "useMemo"
			mountHookTypesDev() -- inferred equivalent call
			checkDepsAreArrayDev(items) -- inferred equivalent call
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current5
			local v14 = { pcall(mountMemo, callback, items) }
			ReactCurrentDispatcher.current = current

			if not v14[1] then
				error(v14[2])
			end

			return unpack(v14, 2)
		end,
		useReducer = function(callback, p, callback2)
			v7 = "useReducer"
			mountHookTypesDev() -- inferred equivalent call
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current5
			local success, result, v14 = pcall(mountReducer, callback, p, callback2)
			ReactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v14
		end,
		useRef = function(p)
			v7 = "useRef"
			mountHookTypesDev() -- inferred equivalent call
			return mountRef(p)
		end,
		useBinding = function(p)
			v7 = "useBinding"
			mountHookTypesDev() -- inferred equivalent call
			return mountBinding(p)
		end,
		useState = function(p)
			v7 = "useState"
			mountHookTypesDev() -- inferred equivalent call
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current5
			local success, result, v14 = pcall(mountState, p)
			ReactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v14
		end,
		useDebugValue = function(p, callback)
			v7 = "useDebugValue"
			mountHookTypesDev() -- inferred equivalent call
			return mountDebugValue(p, callback)
		end,
		useMutableSource = function(p, p2, p3)
			v7 = "useMutableSource"
			mountHookTypesDev() -- inferred equivalent call
			return mountMutableSource(p, p2, p3)
		end,
		useOpaqueIdentifier = function()
			v7 = "useOpaqueIdentifier"
			mountHookTypesDev() -- inferred equivalent call
			return mountOpaqueIdentifier()
		end,
		unstable_isNewReconciler = enableNewReconciler
	}
	current3 = {
		readContext = function(p, p2)
			return readContext(p, p2)
		end,
		useCallback = function(p, items)
			v7 = "useCallback"
			updateHookTypesDev()
			checkDepsAreArrayDev(items) -- inferred equivalent call
			return mountCallback(p, items)
		end,
		useContext = function(p, p2)
			v7 = "useContext"
			updateHookTypesDev()
			return readContext(p, p2)
		end,
		useEffect = function(create, deps)
			v7 = "useEffect"
			updateHookTypesDev()
			return mountEffect(create, deps)
		end,
		useImperativeHandle = function(p, callback, p2)
			v7 = "useImperativeHandle"
			updateHookTypesDev()
			return mountImperativeHandle(p, callback, p2)
		end,
		useLayoutEffect = function(create, deps)
			v7 = "useLayoutEffect"
			updateHookTypesDev()
			return mountLayoutEffect(create, deps)
		end,
		useMemo = function(callback, p)
			v7 = "useMemo"
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current5
			local v14 = { pcall(mountMemo, callback, p) }
			ReactCurrentDispatcher.current = current

			if not v14[1] then
				error(v14[2])
			end

			return unpack(v14, 2)
		end,
		useReducer = function(callback, p, callback2)
			v7 = "useReducer"
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current5
			local success, result, v14 = pcall(mountReducer, callback, p, callback2)
			ReactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v14
		end,
		useRef = function(p)
			v7 = "useRef"
			updateHookTypesDev()
			return mountRef(p)
		end,
		useBinding = function(p)
			v7 = "useBinding"
			updateHookTypesDev()
			return mountBinding(p)
		end,
		useState = function(p)
			v7 = "useState"
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current5
			local success, result, v14 = pcall(mountState, p)
			ReactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v14
		end,
		useDebugValue = function(p, callback)
			v7 = "useDebugValue"
			updateHookTypesDev()
			return mountDebugValue(p, callback)
		end,
		useMutableSource = function(p, p2, p3)
			v7 = "useMutableSource"
			updateHookTypesDev()
			return mountMutableSource(p, p2, p3)
		end,
		useOpaqueIdentifier = function()
			v7 = "useOpaqueIdentifier"
			updateHookTypesDev()
			return mountOpaqueIdentifier()
		end,
		unstable_isNewReconciler = enableNewReconciler
	}
	current4 = {
		readContext = function(p, p2)
			return readContext(p, p2)
		end,
		useCallback = function(p, p2)
			v7 = "useCallback"
			updateHookTypesDev()
			return updateCallback(p, p2)
		end,
		useContext = function(p, p2)
			v7 = "useContext"
			updateHookTypesDev()
			return readContext(p, p2)
		end,
		useEffect = function(callback, p)
			v7 = "useEffect"
			updateHookTypesDev()
			return updateEffect(callback, p)
		end,
		useImperativeHandle = function(p, callback, p2)
			v7 = "useImperativeHandle"
			updateHookTypesDev()
			return updateImperativeHandle(p, callback, p2)
		end,
		useLayoutEffect = function(callback, p)
			v7 = "useLayoutEffect"
			updateHookTypesDev()
			return updateLayoutEffect(callback, p)
		end,
		useMemo = function(callback, p)
			v7 = "useMemo"
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current6
			local v14 = { pcall(updateMemo, callback, p) }
			ReactCurrentDispatcher.current = current

			if not v14[1] then
				error(v14[2])
			end

			return unpack(v14, 2)
		end,
		useReducer = function(callback, p, callback2)
			v7 = "useReducer"
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current6
			local success, result, v14 = pcall(updateReducer, callback, p, callback2)
			ReactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v14
		end,
		useRef = function(p)
			v7 = "useRef"
			updateHookTypesDev()
			return updateRef(p)
		end,
		useBinding = function(p)
			v7 = "useBinding"
			updateHookTypesDev()
			return updateBinding(p)
		end,
		useState = function(p)
			v7 = "useState"
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current6
			local success, result, v14 = pcall(updateState, p)
			ReactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v14
		end,
		useDebugValue = function(p, callback)
			v7 = "useDebugValue"
			updateHookTypesDev()
			return mountDebugValue2(p, callback)
		end,
		useMutableSource = function(p, p2, p3)
			v7 = "useMutableSource"
			updateHookTypesDev()
			return updateMutableSource(p, p2, p3)
		end,
		useOpaqueIdentifier = function()
			v7 = "useOpaqueIdentifier"
			updateHookTypesDev()
			return updateOpaqueIdentifier()
		end,
		unstable_isNewReconciler = enableNewReconciler
	}
	v8 = {
		readContext = function(p, p2)
			return readContext(p, p2)
		end,
		useCallback = function(p, p2)
			v7 = "useCallback"
			updateHookTypesDev()
			return updateCallback(p, p2)
		end,
		useContext = function(p, p2)
			v7 = "useContext"
			updateHookTypesDev()
			return readContext(p, p2)
		end,
		useEffect = function(callback, p)
			v7 = "useEffect"
			updateHookTypesDev()
			return updateEffect(callback, p)
		end,
		useImperativeHandle = function(p, callback, p2)
			v7 = "useImperativeHandle"
			updateHookTypesDev()
			return updateImperativeHandle(p, callback, p2)
		end,
		useLayoutEffect = function(callback, p)
			v7 = "useLayoutEffect"
			updateHookTypesDev()
			return updateLayoutEffect(callback, p)
		end,
		useMemo = function(callback, p)
			v7 = "useMemo"
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current7
			local v14 = { pcall(updateMemo, callback, p) }
			ReactCurrentDispatcher.current = current

			if not v14[1] then
				error(v14[2])
			end

			return unpack(v14, 2)
		end,
		useReducer = function(callback, p, callback2)
			v7 = "useReducer"
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current7
			local success, result, v14 = pcall(rerenderReducer, callback, p, callback2)
			ReactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v14
		end,
		useRef = function(p)
			v7 = "useRef"
			updateHookTypesDev()
			return updateRef(p)
		end,
		useBinding = function(p)
			v7 = "useBinding"
			updateHookTypesDev()
			return updateBinding(p)
		end,
		useState = function(p)
			v7 = "useState"
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current7
			local success, result, v14 = pcall(rerenderState, p)
			ReactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v14
		end,
		useDebugValue = function(p, callback)
			v7 = "useDebugValue"
			updateHookTypesDev()
			return mountDebugValue2(p, callback)
		end,
		useMutableSource = function(p, p2, p3)
			v7 = "useMutableSource"
			updateHookTypesDev()
			return updateMutableSource(p, p2, p3)
		end,
		useOpaqueIdentifier = function()
			v7 = "useOpaqueIdentifier"
			updateHookTypesDev()
			return rerenderOpaqueIdentifier()
		end,
		unstable_isNewReconciler = enableNewReconciler
	}
	current5 = {
		readContext = function(p, p2)
			console.error("Context can only be read while React is rendering. In classes, you can read it in the render method or getDerivedStateFromProps. In function components, you can read it directly in the function body, but not inside Hooks like useReducer() or useMemo().")
			return readContext(p, p2)
		end,
		useCallback = function(p, p2)
			v7 = "useCallback"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			mountHookTypesDev() -- inferred equivalent call
			return mountCallback(p, p2)
		end,
		useContext = function(p, p2)
			v7 = "useContext"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			mountHookTypesDev() -- inferred equivalent call
			return readContext(p, p2)
		end,
		useEffect = function(create, deps)
			v7 = "useEffect"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			mountHookTypesDev() -- inferred equivalent call
			return mountEffect(create, deps)
		end,
		useImperativeHandle = function(p, callback, p2)
			v7 = "useImperativeHandle"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			mountHookTypesDev() -- inferred equivalent call
			return mountImperativeHandle(p, callback, p2)
		end,
		useLayoutEffect = function(create, deps)
			v7 = "useLayoutEffect"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			mountHookTypesDev() -- inferred equivalent call
			return mountLayoutEffect(create, deps)
		end,
		useMemo = function(callback, p)
			v7 = "useMemo"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			mountHookTypesDev() -- inferred equivalent call
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current5
			local v14 = { pcall(mountMemo, callback, p) }
			ReactCurrentDispatcher.current = current

			if not v14[1] then
				error(v14[2])
			end

			return unpack(v14, 2)
		end,
		useReducer = function(callback, p, callback2)
			v7 = "useReducer"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			mountHookTypesDev() -- inferred equivalent call
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current5
			local success, result, v14 = pcall(mountReducer, callback, p, callback2)
			ReactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v14
		end,
		useRef = function(p)
			v7 = "useRef"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			mountHookTypesDev() -- inferred equivalent call
			return mountRef(p)
		end,
		useBinding = function(p)
			v7 = "useBinding"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			mountHookTypesDev() -- inferred equivalent call
			return mountBinding(p)
		end,
		useState = function(p)
			v7 = "useState"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			mountHookTypesDev() -- inferred equivalent call
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current5
			local success, result, v14 = pcall(mountState, p)
			ReactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v14
		end,
		useDebugValue = function(p, callback)
			v7 = "useDebugValue"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			mountHookTypesDev() -- inferred equivalent call
			return mountDebugValue(p, callback)
		end,
		useMutableSource = function(p, p2, p3)
			v7 = "useMutableSource"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			mountHookTypesDev() -- inferred equivalent call
			return mountMutableSource(p, p2, p3)
		end,
		useOpaqueIdentifier = function()
			v7 = "useOpaqueIdentifier"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			mountHookTypesDev() -- inferred equivalent call
			return mountOpaqueIdentifier()
		end,
		unstable_isNewReconciler = enableNewReconciler
	}
	current6 = {
		readContext = function(p, p2)
			console.error("Context can only be read while React is rendering. In classes, you can read it in the render method or getDerivedStateFromProps. In function components, you can read it directly in the function body, but not inside Hooks like useReducer() or useMemo().")
			return readContext(p, p2)
		end,
		useCallback = function(p, p2)
			v7 = "useCallback"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return mountCallback(p, p2)
		end,
		useContext = function(p, p2)
			v7 = "useContext"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return readContext(p, p2)
		end,
		useEffect = function(callback, p)
			v7 = "useEffect"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return updateEffect(callback, p)
		end,
		useImperativeHandle = function(p, callback, p2)
			v7 = "useImperativeHandle"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return updateImperativeHandle(p, callback, p2)
		end,
		useLayoutEffect = function(callback, p)
			v7 = "useLayoutEffect"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return updateLayoutEffect(callback, p)
		end,
		useMemo = function(callback, p)
			v7 = "useMemo"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current6
			local v14 = { pcall(updateMemo, callback, p) }
			ReactCurrentDispatcher.current = current

			if not v14[1] then
				error(v14[2])
			end

			return unpack(v14, 2)
		end,
		useReducer = function(callback, p, callback2)
			v7 = "useReducer"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current6
			local success, result, v14 = pcall(updateReducer, callback, p, callback2)
			ReactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v14
		end,
		useRef = function(p)
			v7 = "useRef"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return updateRef(p)
		end,
		useBinding = function(p)
			v7 = "useBinding"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return updateBinding(p)
		end,
		useState = function(p)
			v7 = "useState"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current6
			local success, result, v14 = pcall(updateState, p)
			ReactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v14
		end,
		useDebugValue = function(p, callback)
			v7 = "useDebugValue"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return mountDebugValue2(p, callback)
		end,
		useMutableSource = function(p, p2, p3)
			v7 = "useMutableSource"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return updateMutableSource(p, p2, p3)
		end,
		useOpaqueIdentifier = function()
			v7 = "useOpaqueIdentifier"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return updateOpaqueIdentifier()
		end,
		unstable_isNewReconciler = enableNewReconciler
	}
	current7 = {
		readContext = function(p, p2)
			console.error("Context can only be read while React is rendering. In classes, you can read it in the render method or getDerivedStateFromProps. In function components, you can read it directly in the function body, but not inside Hooks like useReducer() or useMemo().")
			return readContext(p, p2)
		end,
		useCallback = function(p, p2)
			v7 = "useCallback"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return updateCallback(p, p2)
		end,
		useContext = function(p, p2)
			v7 = "useContext"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return readContext(p, p2)
		end,
		useEffect = function(callback, p)
			v7 = "useEffect"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return updateEffect(callback, p)
		end,
		useImperativeHandle = function(p, callback, p2)
			v7 = "useImperativeHandle"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return updateImperativeHandle(p, callback, p2)
		end,
		useLayoutEffect = function(callback, p)
			v7 = "useLayoutEffect"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return updateLayoutEffect(callback, p)
		end,
		useMemo = function(callback, p)
			v7 = "useMemo"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current6
			local v14 = { pcall(updateMemo, callback, p) }
			ReactCurrentDispatcher.current = current

			if not v14[1] then
				error(v14[2])
			end

			return unpack(v14, 2)
		end,
		useReducer = function(callback, p, callback2)
			v7 = "useReducer"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current6
			local success, result, v14 = pcall(rerenderReducer, callback, p, callback2)
			ReactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v14
		end,
		useRef = function(p)
			v7 = "useRef"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return updateRef(p)
		end,
		useBinding = function(p)
			v7 = "useBinding"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return updateBinding(p)
		end,
		useState = function(p)
			v7 = "useState"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			local current = ReactCurrentDispatcher.current
			ReactCurrentDispatcher.current = current6
			local success, result, v14 = pcall(rerenderState, p)
			ReactCurrentDispatcher.current = current

			if not success then
				error(result)
			end

			return result, v14
		end,
		useDebugValue = function(p, callback)
			v7 = "useDebugValue"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return mountDebugValue2(p, callback)
		end,
		useMutableSource = function(p, p2, p3)
			v7 = "useMutableSource"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return updateMutableSource(p, p2, p3)
		end,
		useOpaqueIdentifier = function()
			v7 = "useOpaqueIdentifier"
			console.error("Do not call Hooks inside useEffect(...), useMemo(...), or other built-in Hooks. You can only call Hooks at the top level of your React function. For more information, see https://reactjs.org/link/rules-of-hooks")
			updateHookTypesDev()
			return rerenderOpaqueIdentifier()
		end,
		unstable_isNewReconciler = enableNewReconciler
	}
end

function New:renderWithHooks(p, callback, p2, p3, p4)
	v3 = p4
	v4 = p

	if __DEV__ then
		local v14

		if self ~= nil then
			v14 = self._debugHookTypes
		end

		debugHookTypes = v14
		count = 0
	end

	p.memoizedState = nil
	p.updateQueue = nil
	p.lanes = NoLanes

	if __DEV__ then
		if self == nil or self.memoizedState == nil then
			if debugHookTypes == nil then
				ReactCurrentDispatcher.current = current2
			else
				ReactCurrentDispatcher.current = current3
			end
		else
			ReactCurrentDispatcher.current = current4
		end
	else
		ReactCurrentDispatcher.current = (self == nil or self.memoizedState == nil) and v11 or v12
	end

	local v14 = callback(p2, p3)

	if flag2 then
		local count2 = 0

		repeat
			flag2 = false

			if count2 >= 25 then
				error(Error.new("Too many re-renders. React limits the number of renders to prevent an infinite loop."))
			end

			count2 += 1
			v5 = nil
			v6 = nil
			p.updateQueue = nil

			if __DEV__ then
				count = 0
			end

			ReactCurrentDispatcher.current = __DEV__ and v8 or v13
			v14 = callback(p2, p3)
		until not flag2
	end

	ReactCurrentDispatcher.current = v10

	if __DEV__ then
		p._debugHookTypes = debugHookTypes
	end

	local v15

	if v5 == nil then
		v15 = false
	else
		v15 = v5.next ~= nil
	end

	v3 = NoLanes
	v4 = nil
	v5 = nil
	v6 = nil

	if __DEV__ then
		v7 = nil
		debugHookTypes = nil
		count = 0
	end

	flag = false

	if not v15 then
		return v14
	end

	local v16 = "unknown"

	if v14 and v14.type then
		v16 = getComponentName(v14.type) or v16
	end

	error(Error.new("Rendered fewer hooks than expected. This may be caused by an accidental " .. "early return statement. Inside '" .. v16 .. "'"))
	return v14
end

return New