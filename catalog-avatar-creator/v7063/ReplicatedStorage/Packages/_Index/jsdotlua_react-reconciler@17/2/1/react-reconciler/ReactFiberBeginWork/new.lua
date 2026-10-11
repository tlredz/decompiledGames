local function unimplemented(p: string)
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
	print("UNIMPLEMENTED ERROR: " .. tostring(p))
	error("FIXME (roblox): " .. p .. " is unimplemented", 2)
end

local __DEV__ = _G.__DEV__
local __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__ = _G.__DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__
local __COMPAT_WARNINGS__ = _G.__COMPAT_WARNINGS__
local Shared = require(script.Parent.Parent:WaitForChild("shared"))
local console = Shared.console
local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local object = luaupolyfill.Object
local inspect = luaupolyfill.util.inspect
require(script.Parent.Parent:WaitForChild("shared"))
require(script.Parent.Parent:WaitForChild("react"))
require(script.Parent:WaitForChild("ReactInternalTypes"))
local ReactFiberLane = require(script.Parent:WaitForChild("ReactFiberLane"))
require(script.Parent:WaitForChild("ReactFiberSuspenseComponent.new"))
luaupolyfill = require(script.Parent:WaitForChild("ReactFiberSuspenseContext.new"))
require(script.Parent:WaitForChild("ReactFiberOffscreenComponent"))
local Shared2 = require(script.Parent.Parent:WaitForChild("shared"))
local checkPropTypes = Shared2.checkPropTypes
local ReactWorkTags = require(script.Parent:WaitForChild("ReactWorkTags"))
local FunctionComponent = ReactWorkTags.FunctionComponent
local ClassComponent = ReactWorkTags.ClassComponent
local HostRoot = ReactWorkTags.HostRoot
local HostComponent = ReactWorkTags.HostComponent
local HostText = ReactWorkTags.HostText
local HostPortal = ReactWorkTags.HostPortal
local ForwardRef = ReactWorkTags.ForwardRef
local Fragment = ReactWorkTags.Fragment
local Mode = ReactWorkTags.Mode
local ContextProvider = ReactWorkTags.ContextProvider
local ContextConsumer = ReactWorkTags.ContextConsumer
local Profiler = ReactWorkTags.Profiler
local SuspenseComponent = ReactWorkTags.SuspenseComponent
local SuspenseListComponent = ReactWorkTags.SuspenseListComponent
local MemoComponent = ReactWorkTags.MemoComponent
local SimpleMemoComponent = ReactWorkTags.SimpleMemoComponent
local LazyComponent = ReactWorkTags.LazyComponent
local IncompleteClassComponent = ReactWorkTags.IncompleteClassComponent
local OffscreenComponent = ReactWorkTags.OffscreenComponent
local LegacyHiddenComponent = ReactWorkTags.LegacyHiddenComponent
local ReactFiberFlags = require(script.Parent:WaitForChild("ReactFiberFlags"))
local NoFlags = ReactFiberFlags.NoFlags
local StaticMask = ReactFiberFlags.StaticMask
local PerformedWork = ReactFiberFlags.PerformedWork
local Placement = ReactFiberFlags.Placement
local Hydrating = ReactFiberFlags.Hydrating
local ContentReset = ReactFiberFlags.ContentReset
local DidCapture = ReactFiberFlags.DidCapture
local Ref = ReactFiberFlags.Ref
local Deletion = ReactFiberFlags.Deletion
local ForceUpdateForLegacySuspense = ReactFiberFlags.ForceUpdateForLegacySuspense
local Shared3 = require(script.Parent.Parent:WaitForChild("shared"))
ReactFiberFlags = Shared3.ReactSharedInternals
local Shared4 = require(script.Parent.Parent:WaitForChild("shared"))
local reactFeatureFlags = Shared4.ReactFeatureFlags
local debugRenderPhaseSideEffectsForStrictMode = reactFeatureFlags.debugRenderPhaseSideEffectsForStrictMode
local disableLegacyContext = reactFeatureFlags.disableLegacyContext
local disableModulePatternComponents = reactFeatureFlags.disableModulePatternComponents
local enableProfilerTimer = reactFeatureFlags.enableProfilerTimer
local enableSchedulerTracing = reactFeatureFlags.enableSchedulerTracing
local enableSuspenseServerRenderer = reactFeatureFlags.enableSuspenseServerRenderer
local warnAboutDefaultPropsOnFunctionComponents = reactFeatureFlags.warnAboutDefaultPropsOnFunctionComponents
local Shared5 = require(script.Parent.Parent:WaitForChild("shared"))
local invariant = Shared5.invariant
local Shared6 = require(script.Parent.Parent:WaitForChild("shared"))
local describeError = Shared6.describeError
local Shared7 = require(script.Parent.Parent:WaitForChild("shared"))
local shallowEqual = Shared7.shallowEqual
local Shared8 = require(script.Parent.Parent:WaitForChild("shared"))
local getComponentName = Shared8.getComponentName
local Shared9 = require(script.Parent.Parent:WaitForChild("shared"))
reactFeatureFlags = Shared9.ReactSymbols
local REACT_LAZY_TYPE = reactFeatureFlags.REACT_LAZY_TYPE
local getIteratorFn = reactFeatureFlags.getIteratorFn
local ReactStrictModeWarningsnew = require(script.Parent:WaitForChild("ReactStrictModeWarnings.new"))
reactFeatureFlags = require(script.Parent:WaitForChild("ReactCurrentFiber"))
local getCurrentFiberOwnerNameInDevOrNull = reactFeatureFlags.getCurrentFiberOwnerNameInDevOrNull
local setIsRendering = reactFeatureFlags.setIsRendering
reactFeatureFlags = require(script.Parent:WaitForChild("ReactFiberHotReloading.new"))
local resolveFunctionForHotReloading = reactFeatureFlags.resolveFunctionForHotReloading
local resolveForwardRefForHotReloading = reactFeatureFlags.resolveForwardRefForHotReloading
local resolveClassForHotReloading = reactFeatureFlags.resolveClassForHotReloading
reactFeatureFlags = require(script.Parent:WaitForChild("ReactChildFiber.new"))
local mountChildFibers = reactFeatureFlags.mountChildFibers
local reconcileChildFibers = reactFeatureFlags.reconcileChildFibers
local cloneChildFibers = reactFeatureFlags.cloneChildFibers
reactFeatureFlags = require(script.Parent:WaitForChild("ReactUpdateQueue.new"))
local processUpdateQueue = reactFeatureFlags.processUpdateQueue
local cloneUpdateQueue = reactFeatureFlags.cloneUpdateQueue
local initializeUpdateQueue = reactFeatureFlags.initializeUpdateQueue
reactFeatureFlags = require(script.Parent:WaitForChild("ReactTypeOfMode"))
local concurrentMode = reactFeatureFlags.ConcurrentMode
local noMode = reactFeatureFlags.NoMode
local profileMode = reactFeatureFlags.ProfileMode
local strictMode = reactFeatureFlags.StrictMode
local blockingMode = reactFeatureFlags.BlockingMode
reactFeatureFlags = require(script.Parent:WaitForChild("ReactFiberHostConfig"))
local shouldSetTextContent = reactFeatureFlags.shouldSetTextContent
local isSuspenseInstancePending = reactFeatureFlags.isSuspenseInstancePending
local isSuspenseInstanceFallback = reactFeatureFlags.isSuspenseInstanceFallback
local registerSuspenseInstanceRetry = reactFeatureFlags.registerSuspenseInstanceRetry
local supportsHydration = reactFeatureFlags.supportsHydration
reactFeatureFlags = require(script.Parent:WaitForChild("ReactFiberHostContext.new"))
local pushHostContext = reactFeatureFlags.pushHostContext
local pushHostContainer = reactFeatureFlags.pushHostContainer
local suspenseStackCursor = luaupolyfill.suspenseStackCursor
local hasSuspenseContext = luaupolyfill.hasSuspenseContext
local forceSuspenseFallback = luaupolyfill.ForceSuspenseFallback
local addSubtreeSuspenseContext = luaupolyfill.addSubtreeSuspenseContext
local invisibleParentSuspenseContext = luaupolyfill.InvisibleParentSuspenseContext
local pushSuspenseContext = luaupolyfill.pushSuspenseContext
local setDefaultShallowSuspenseContext = luaupolyfill.setDefaultShallowSuspenseContext
luaupolyfill = require(script.Parent:WaitForChild("ReactFiberNewContext.new"))
local propagateContextChange = luaupolyfill.propagateContextChange
local readContext = luaupolyfill.readContext
local calculateChangedBits = luaupolyfill.calculateChangedBits
local prepareToReadContext = luaupolyfill.prepareToReadContext
local pushProvider = luaupolyfill.pushProvider
local v = { renderWithHooksRef = nil, bailoutHooksRef = nil, shouldSuspendRef = nil }

local function shouldSuspend(state) -- 1 equivalent call inferred from this helper
	if not v.shouldSuspendRef then
		local v2 = v
		local ReactFiberReconciler = require(script.Parent:WaitForChild("ReactFiberReconciler"))
		v2.shouldSuspendRef = ReactFiberReconciler.shouldSuspend
	end

	return v.shouldSuspendRef(state)
end

local function initReactFiberHooks() -- 2 equivalent calls inferred from this helper
	local ReactFiberHooksnew = require(script.Parent:WaitForChild("ReactFiberHooks.new"))
	v.renderWithHooksRef = ReactFiberHooksnew.renderWithHooks
	v.bailoutHooksRef = ReactFiberHooksnew.bailoutHooks
end

local function renderWithHooks(...)
	if not v.renderWithHooksRef then
		initReactFiberHooks() -- inferred equivalent call
	end

	return v.renderWithHooksRef(...)
end

local function bailoutHooks(...)
	if not v.bailoutHooksRef then
		initReactFiberHooks() -- inferred equivalent call
	end

	return v.bailoutHooksRef(...)
end

local ReactProfilerTimernew = require(script.Parent:WaitForChild("ReactProfilerTimer.new"))
local stopProfilerTimerIfRunning = ReactProfilerTimernew.stopProfilerTimerIfRunning
luaupolyfill = require(script.Parent:WaitForChild("ReactFiberContext.new"))
local getMaskedContext = luaupolyfill.getMaskedContext
local getUnmaskedContext = luaupolyfill.getUnmaskedContext
local hasContextChanged = luaupolyfill.hasContextChanged
local pushContextProvider = luaupolyfill.pushContextProvider
local isContextProvider = luaupolyfill.isContextProvider
local pushTopLevelContextObject = luaupolyfill.pushTopLevelContextObject
local invalidateContextProvider = luaupolyfill.invalidateContextProvider
luaupolyfill = require(script.Parent:WaitForChild("ReactFiberHydrationContext.new"))
local resetHydrationState = luaupolyfill.resetHydrationState
local enterHydrationState = luaupolyfill.enterHydrationState
local reenterHydrationStateFromDehydratedSuspenseInstance = luaupolyfill.reenterHydrationStateFromDehydratedSuspenseInstance
local tryToClaimNextHydratableInstance = luaupolyfill.tryToClaimNextHydratableInstance
local warnIfHydrating = luaupolyfill.warnIfHydrating
luaupolyfill = require(script.Parent:WaitForChild("ReactFiberClassComponent.new"))
local adoptClassInstance = luaupolyfill.adoptClassInstance
local applyDerivedStateFromProps = luaupolyfill.applyDerivedStateFromProps
local constructClassInstance = luaupolyfill.constructClassInstance
local mountClassInstance = luaupolyfill.mountClassInstance
local resumeMountClassInstance = luaupolyfill.resumeMountClassInstance
local updateClassInstance = luaupolyfill.updateClassInstance
local ReactFiberLazyComponentnew = require(script.Parent:WaitForChild("ReactFiberLazyComponent.new"))
local resolveDefaultProps = ReactFiberLazyComponentnew.resolveDefaultProps
luaupolyfill = require(script.Parent:WaitForChild("ReactFiber.new"))
local resolveLazyComponentTag = luaupolyfill.resolveLazyComponentTag
local createFiberFromFragment = luaupolyfill.createFiberFromFragment
local createFiberFromOffscreen = luaupolyfill.createFiberFromOffscreen
local createFiberFromTypeAndProps = luaupolyfill.createFiberFromTypeAndProps
local isSimpleFunctionComponent = luaupolyfill.isSimpleFunctionComponent
local createWorkInProgress = luaupolyfill.createWorkInProgress
luaupolyfill = require(script.Parent:WaitForChild("ReactFiberWorkLoop.new"))
local pushRenderLanes = luaupolyfill.pushRenderLanes
local markSpawnedWork = luaupolyfill.markSpawnedWork
local retryDehydratedSuspenseBoundary = luaupolyfill.retryDehydratedSuspenseBoundary
local scheduleUpdateOnFiber = luaupolyfill.scheduleUpdateOnFiber
local renderDidSuspendDelayIfPossible = luaupolyfill.renderDidSuspendDelayIfPossible
local getWorkInProgressRoot = luaupolyfill.getWorkInProgressRoot
local getExecutionContext = luaupolyfill.getExecutionContext
local retryAfterError = luaupolyfill.RetryAfterError
local noContext = luaupolyfill.NoContext
local unstable_wrap = nil
local ReactMutableSourcenew = require(script.Parent:WaitForChild("ReactMutableSource.new"))
local setWorkInProgressVersion = ReactMutableSourcenew.setWorkInProgressVersion
local ReactFiberWorkInProgress = require(script.Parent:WaitForChild("ReactFiberWorkInProgress"))
local markSkippedUpdateLanes = ReactFiberWorkInProgress.markSkippedUpdateLanes
local Shared10 = require(script.Parent.Parent:WaitForChild("shared"))
luaupolyfill = Shared10.ConsolePatchingDev
local disableLogs = luaupolyfill.disableLogs
local reenableLogs = luaupolyfill.reenableLogs
local ReactCurrentOwner = ReactFiberFlags.ReactCurrentOwner
local New = {}
local bailoutOnAlreadyFinishedWork
local updateFunctionComponent
local v2 = false
local v3 = {
	didWarnAboutBadClass = {},
	didWarnAboutModulePatternComponent = {},
	didWarnAboutContextTypeOnFunctionComponent = {},
	didWarnAboutGetDerivedStateOnFunctionComponent = {},
	didWarnAboutFunctionRefs = {},
	didWarnAboutDefaultPropsOnFunctionComponent = {}
}
local updateSimpleMemoComponent

if __DEV__ then
	v3.didWarnAboutBadClass = {}
	v3.didWarnAboutModulePatternComponent = {}
	v3.didWarnAboutContextTypeOnFunctionComponent = {}
	v3.didWarnAboutGetDerivedStateOnFunctionComponent = {}
	v3.didWarnAboutFunctionRefs = {}
	New.didWarnAboutReassigningProps = false
	v3.didWarnAboutDefaultPropsOnFunctionComponent = {}
end

local function reconcileChildren(p, p2, p3, p4) -- 12 equivalent calls inferred from this helper
	if p == nil then
		p2.child = mountChildFibers(p2, nil, p3, p4)
	else
		p2.child = reconcileChildFibers(p2, p.child, p3, p4)
	end
end

local function forceUnmountCurrentAndReconcile(p, current, p2, p3) -- 1 equivalent call inferred from this helper
	current.child = reconcileChildFibers(current, p.child, nil, p3)
	current.child = reconcileChildFibers(current, nil, p2, p3)
end

local function updateForwardRef(p, current, data, p2, p3)
	if (__DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__) and current.type ~= current.elementType then
		local propTypes = data.propTypes
		local validateProps = data.validateProps

		if propTypes or validateProps then
			checkPropTypes(propTypes, validateProps, p2, "prop", getComponentName(data))
		end
	end

	local render = data.render
	local ref = current.ref
	prepareToReadContext(current, p3, New.markWorkInProgressReceivedUpdate)
	local v4

	if __DEV__ then
		ReactCurrentOwner.current = current
		setIsRendering(true)
		v4 = renderWithHooks(p, current, render, p2, ref, p3)

		if debugRenderPhaseSideEffectsForStrictMode and bit32.band(current.mode, strictMode) ~= 0 then
			disableLogs()
			local success, result = xpcall(renderWithHooks, describeError, p, current, render, p2, ref, p3)

			if success then
				v4 = result
			end

			reenableLogs()

			if not success then
				error(result)
			end
		end

		setIsRendering(false)
	else
		v4 = renderWithHooks(p, current, render, p2, ref, p3)
	end

	if p ~= nil and not v2 then
		bailoutHooks(p, current, p3)
		return bailoutOnAlreadyFinishedWork(p, current, p3)
	end

	current.flags = bit32.bor(current.flags, PerformedWork)
	reconcileChildren(p, current, v4, p3) -- inferred equivalent call
	return current.child
end

local function updateMemoComponent(p, return_, data, p2, p3, p4)
	if p == nil then
		local kind = data.type

		if isSimpleFunctionComponent(kind) and data.compare == nil and data.defaultProps == nil then
			local v4

			if __DEV__ then
				v4 = resolveFunctionForHotReloading(kind)
			else
				v4 = kind
			end

			return_.tag = SimpleMemoComponent
			return_.type = v4

			if __DEV__ then
				validateFunctionComponentInDev(return_, kind)
			end

			return updateSimpleMemoComponent(nil, return_, v4, p2, p3, p4)
		else
			if __DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__ then
				local propTypes, validateProps

				if type(kind) == "table" then
					propTypes = kind.propTypes
					validateProps = kind.validateProps
				end

				if propTypes or validateProps then
					checkPropTypes(propTypes, validateProps, p2, "prop", getComponentName(kind))
				end
			end

			local fiberFromTypeAndProps = createFiberFromTypeAndProps(data.type, nil, p2, return_, return_.mode, p4)
			fiberFromTypeAndProps.ref = return_.ref
			fiberFromTypeAndProps.return_ = return_
			return_.child = fiberFromTypeAndProps
			return fiberFromTypeAndProps
		end
	else
		if __DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__ then
			local kind = data.type
			local propTypes, validateProps

			if type(kind) == "table" then
				propTypes = kind.propTypes
				validateProps = kind.validateProps
			end

			if propTypes or validateProps then
				checkPropTypes(propTypes, validateProps, p2, "prop", getComponentName(kind))
			end
		end

		local child = p.child

		if not ReactFiberLane.includesSomeLane(p3, p4) then
			local memoizedProps = child.memoizedProps
			local compare = data.compare

			if compare == nil then
				compare = shallowEqual
			end

			if compare(memoizedProps, p2) and p.ref == return_.ref then
				return bailoutOnAlreadyFinishedWork(p, return_, p4)
			end
		end

		return_.flags = bit32.bor(return_.flags, PerformedWork)
		local workInProgress = createWorkInProgress(child, p2)
		workInProgress.ref = return_.ref
		workInProgress.return_ = return_
		return_.child = workInProgress
		return workInProgress
	end
end

updateSimpleMemoComponent = function(data, state, p, p2, p3, p4)
	if (__DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__) and state.type ~= state.elementType then
		local elementType = state.elementType

		if elementType["$$typeof"] == REACT_LAZY_TYPE then
			local payload = elementType._payload
			local init = elementType._init
			local success, result = xpcall(init, describeError, payload)

			if not success then
				result = nil
			end

			local propTypes, validateProps

			if not (result == nil or type(result) ~= "table") then
				propTypes = result.propTypes
				validateProps = result.validateProps
			end

			if propTypes or validateProps then
				checkPropTypes(propTypes, validateProps, p2, "prop", getComponentName(result))
			end
		end
	end

	if data == nil then
		return updateFunctionComponent(nil, state, p, p2, p4)
	end

	local memoizedProps = data.memoizedProps
	local v4 = not __DEV__ or state.type == data.type

	if not (shallowEqual(memoizedProps, p2) and data.ref == state.ref and v4) then
		return updateFunctionComponent(data, state, p, p2, p4)
	end

	v2 = false

	if ReactFiberLane.includesSomeLane(p4, p3) then
		if bit32.band(data.flags, ForceUpdateForLegacySuspense) ~= NoFlags then
			v2 = true
		end
	else
		state.lanes = data.lanes
		return bailoutOnAlreadyFinishedWork(data, state, p4)
	end

	return updateFunctionComponent(data, state, p, p2, p4)
end

local function updateOffscreenComponent(data, state, baseLanes2)
	local pendingProps = state.pendingProps
	local children = pendingProps.children
	local memoizedState

	if data ~= nil then
		memoizedState = data.memoizedState
	end

	if pendingProps.mode == "hidden" or pendingProps.mode == "unstable-defer-without-hiding" then
		if bit32.band(state.mode, concurrentMode) == noMode then
			state.memoizedState = { baseLanes = ReactFiberLane.NoLanes }
			pushRenderLanes(state, baseLanes2)
		elseif ReactFiberLane.includesSomeLane(baseLanes2, ReactFiberLane.OffscreenLane) then
			state.memoizedState = { baseLanes = ReactFiberLane.NoLanes }
			local v4

			if memoizedState == nil then
				v4 = baseLanes2
			else
				v4 = memoizedState.baseLanes
			end

			pushRenderLanes(state, v4)
		else
			if memoizedState ~= nil then
				local baseLanes = memoizedState.baseLanes
				baseLanes2 = ReactFiberLane.mergeLanes(baseLanes, baseLanes2)
			end

			if enableSchedulerTracing then
				markSpawnedWork(ReactFiberLane.OffscreenLane)
			end

			state.childLanes = ReactFiberLane.laneToLanes(ReactFiberLane.OffscreenLane)
			state.lanes = state.childLanes
			state.memoizedState = { baseLanes = baseLanes2 }
			pushRenderLanes(state, baseLanes2)
			return nil
		end
	else
		local v4

		if memoizedState == nil then
			v4 = baseLanes2
		else
			v4 = ReactFiberLane.mergeLanes(memoizedState.baseLanes, baseLanes2)
			state.memoizedState = nil
		end

		pushRenderLanes(state, v4)
	end

	reconcileChildren(data, state, children, baseLanes2) -- inferred equivalent call
	return state.child
end

function updateFragment(p, p2, p3)
	reconcileChildren(p, p2, p2.pendingProps, p3) -- inferred equivalent call
	return p2.child
end

function updateMode(p, p2, p3)
	reconcileChildren(p, p2, p2.pendingProps.children, p3) -- inferred equivalent call
	return p2.child
end

function updateProfiler(p, data, p2)
	if enableProfilerTimer then
		local stateNode = data.stateNode
		stateNode.effectDuration = 0
		stateNode.passiveEffectDuration = 0
	end

	reconcileChildren(p, data, data.pendingProps.children, p2) -- inferred equivalent call
	return data.child
end

local function markRef(p, state) -- 2 equivalent calls inferred from this helper
	local ref = state.ref

	if p == nil and ref ~= nil or p ~= nil and p.ref ~= ref then
		state.flags = bit32.bor(state.flags, Ref)
	end
end

updateFunctionComponent = function(p, current, value, p2, p3)
	if
		(__DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__)
		and type(value) ~= "function"
		and current.type ~= current.elementType
	then
		local propTypes, validateProps

		if type(value) == "table" then
			propTypes = value.propTypes
			validateProps = value.validateProps
		end

		if propTypes or validateProps then
			checkPropTypes(propTypes, validateProps, p2, "prop", getComponentName(value))
		end
	end

	local v4

	if not disableLegacyContext then
		v4 = getMaskedContext(current, (getUnmaskedContext(current, value, true)))
	end

	prepareToReadContext(current, p3, New.markWorkInProgressReceivedUpdate)
	local v5

	if __DEV__ then
		ReactCurrentOwner.current = current
		setIsRendering(true)
		v5 = renderWithHooks(p, current, value, p2, v4, p3)

		if debugRenderPhaseSideEffectsForStrictMode and bit32.band(current.mode, strictMode) ~= 0 then
			disableLogs()
			local success, result = xpcall(renderWithHooks, describeError, p, current, value, p2, v4, p3)
			reenableLogs()

			if success then
				v5 = result
			else
				error(result)
			end
		end

		setIsRendering(false)
	else
		v5 = renderWithHooks(p, current, value, p2, v4, p3)
	end

	if p ~= nil and not v2 then
		bailoutHooks(p, current, p3)
		return bailoutOnAlreadyFinishedWork(p, current, p3)
	end

	current.flags = bit32.bor(current.flags, PerformedWork)
	reconcileChildren(p, current, v5, p3) -- inferred equivalent call
	return current.child
end

local function updateClassComponent(p, state, p2, p3, p4)
	if (__DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__) and state.type ~= state.elementType then
		local propTypes = p2.propTypes
		local validateProps = p2.validateProps

		if propTypes or validateProps then
			checkPropTypes(propTypes, validateProps, p3, "prop", getComponentName(p2))
		end
	end

	local v4

	if isContextProvider(p2) then
		pushContextProvider(state)
		v4 = true
	else
		v4 = false
	end

	prepareToReadContext(state, p4, New.markWorkInProgressReceivedUpdate)
	local v5

	if state.stateNode == nil then
		if p ~= nil then
			p.alternate = nil
			state.alternate = nil
			state.flags = bit32.bor(state.flags, Placement)
		end

		constructClassInstance(state, p2, p3)
		mountClassInstance(state, p2, p3, p4)
		v5 = true
	elseif p == nil then
		v5 = resumeMountClassInstance(state, p2, p3, p4)
	else
		v5 = updateClassInstance(p, state, p2, p3, p4)
	end

	local v6 = finishClassComponent(p, state, p2, v5, v4, p4)

	if not __DEV__ then
		return v6
	end

	local stateNode = state.stateNode

	if v5 and stateNode.props ~= p3 then
		if not New.didWarnAboutReassigningProps then
			console.error(
				"It looks like %s is reassigning its own `this.props` while rendering. This is not supported and can lead to confusing bugs.",
				getComponentName(state.type) or "a component"
			)
		end

		New.didWarnAboutReassigningProps = true
	end

	return v6
end

function finishClassComponent(p, current, p2, flag: boolean, flag2: boolean, p3)
	markRef(p, current) -- inferred equivalent call
	local v4 = bit32.band(current.flags, DidCapture) ~= NoFlags

	if flag or v4 then
		local stateNode = current.stateNode
		ReactCurrentOwner.current = current
		local v5

		if v4 and (p2.getDerivedStateFromError == nil or type(p2.getDerivedStateFromError) ~= "function") then
			if enableProfilerTimer then
				stopProfilerTimerIfRunning(current)
			end
		elseif __DEV__ then
			setIsRendering(true)
			v5 = stateNode:render()

			if debugRenderPhaseSideEffectsForStrictMode and bit32.band(current.mode, strictMode) ~= 0 then
				disableLogs()
				local success, result = xpcall(stateNode.render, describeError, stateNode)
				reenableLogs()

				if not success then
					error(result)
				end
			end

			setIsRendering(false)
		else
			v5 = stateNode:render()
		end

		current.flags = bit32.bor(current.flags, PerformedWork)

		if p == nil or not v4 then
			reconcileChildren(p, current, v5, p3) -- inferred equivalent call
		else
			forceUnmountCurrentAndReconcile(p, current, v5, p3) -- inferred equivalent call
		end

		current.memoizedState = stateNode.state

		if flag2 then
			invalidateContextProvider(current, p2, true)
		end

		return current.child
	else
		if flag2 then
			invalidateContextProvider(current, p2, false)
		end

		return bailoutOnAlreadyFinishedWork(p, current, p3)
	end
end

local function pushHostRootContext(state) -- 2 equivalent calls inferred from this helper
	local stateNode = state.stateNode

	if stateNode.pendingContext then
		pushTopLevelContextObject(state, stateNode.pendingContext, stateNode.pendingContext ~= stateNode.context)
	elseif stateNode.context then
		pushTopLevelContextObject(state, stateNode.context, false)
	end

	pushHostContainer(state, stateNode.containerInfo)
end

local function updateHostRoot(data, state, p)
	pushHostRootContext(state) -- inferred equivalent call
	local updateQueue = state.updateQueue
	invariant(
		data ~= nil and updateQueue ~= nil,
		"If the root does not have an updateQueue, we should have already bailed out. This error is likely caused by a bug in React. Please file an issue."
	)
	local pendingProps = state.pendingProps
	local memoizedState = state.memoizedState
	local element

	if memoizedState ~= nil then
		element = memoizedState.element
	end

	cloneUpdateQueue(data, state)
	processUpdateQueue(state, pendingProps, nil, p)
	local element2 = state.memoizedState.element

	if element2 == element then
		resetHydrationState()
		return bailoutOnAlreadyFinishedWork(data, state, p)
	end

	local stateNode = state.stateNode

	if stateNode.hydrate and enterHydrationState(state) then
		if supportsHydration then
			local mutableSourceEagerHydrationData = stateNode.mutableSourceEagerHydrationData

			if mutableSourceEagerHydrationData ~= nil then
				for i = 1, #mutableSourceEagerHydrationData, 2 do
					setWorkInProgressVersion(mutableSourceEagerHydrationData[i], mutableSourceEagerHydrationData[i + 1])
				end
			end
		end

		local sibling = mountChildFibers(state, nil, element2, p)
		state.child = sibling

		while sibling do
			sibling.flags = bit32.bor(bit32.band(sibling.flags, (bit32.bnot(Placement))), Hydrating)
			sibling = sibling.sibling
		end
	else
		reconcileChildren(data, state, element2, p) -- inferred equivalent call
		resetHydrationState()
	end

	return state.child
end

local function updateHostComponent(data, state, p)
	pushHostContext(state)

	if data == nil then
		tryToClaimNextHydratableInstance(state)
	end

	local kind = state.type
	local pendingProps = state.pendingProps
	local memoizedProps

	if data ~= nil then
		memoizedProps = data.memoizedProps
	end

	local children = pendingProps.children

	if shouldSetTextContent(kind, pendingProps) then
		children = nil
	elseif memoizedProps ~= nil and shouldSetTextContent(kind, memoizedProps) then
		state.flags = bit32.bor(state.flags, ContentReset)
	end

	state.flags = bit32.bor(state.flags, PerformedWork)
	markRef(data, state) -- inferred equivalent call
	reconcileChildren(data, state, children, p) -- inferred equivalent call
	return state.child
end

local function updateHostText(p, p2)
	if p == nil then
		tryToClaimNextHydratableInstance(p2)
	end

	return nil
end

local function mountLazyComponent(data, state, elementType, lanes, p)
	if data ~= nil then
		data.alternate = nil
		state.alternate = nil
		state.flags = bit32.bor(state.flags, Placement)
	end

	local pendingProps = state.pendingProps
	local payload = elementType._payload
	local v4 = elementType._init(payload)
	state.type = v4
	state.tag = resolveLazyComponentTag(v4)
	local tag = state.tag
	local defaultProps = resolveDefaultProps(v4, pendingProps)

	if tag == FunctionComponent then
		if __DEV__ then
			validateFunctionComponentInDev(state, v4)
			v4 = resolveFunctionForHotReloading(v4)
			state.type = v4
		end

		return (updateFunctionComponent(nil, state, v4, defaultProps, p))
	elseif tag == ClassComponent then
		if __DEV__ then
			v4 = resolveClassForHotReloading(v4)
			state.type = v4
		end

		return (updateClassComponent(nil, state, v4, defaultProps, p))
	elseif tag == ForwardRef then
		if __DEV__ then
			v4 = resolveForwardRefForHotReloading(v4)
			state.type = v4
		end

		return (updateForwardRef(nil, state, v4, defaultProps, p))
	elseif tag == MemoComponent then
		if (__DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__) and state.type ~= state.elementType then
			local propTypes = v4.propTypes
			local validateProps = v4.validateProps

			if propTypes or validateProps then
				checkPropTypes(propTypes, validateProps, defaultProps, "prop", getComponentName(v4))
			end
		end

		return (updateMemoComponent(nil, state, v4, resolveDefaultProps(v4.type, defaultProps), lanes, p))
	else
		local v5 = ""

		if __DEV__ then
			if v4 == nil or type(v4) ~= "table" or v4["$$typeof"] ~= REACT_LAZY_TYPE then
				if type(v4) == "table" and v4["$$typeof"] == nil then
					v5 = "\n" .. inspect(v4)
				end
			else
				v5 = " Did you wrap a component in React.lazy() more than once?"
			end
		end

		invariant(
			false,
			"Element type is invalid. Received a promise that resolves to: %s. Lazy element type must resolve to a class or function.%s",
			tostring(v4),
			v5
		)
		return nil
	end
end

function mountIncompleteClassComponent(p, p2, p3, p4, p5)
	if p ~= nil then
		p.alternate = nil
		p2.alternate = nil
		p2.flags = bit32.bor(p2.flags, Placement)
	end

	p2.tag = ClassComponent
	local v4

	if isContextProvider(p3) then
		pushContextProvider(p2)
		v4 = true
	else
		v4 = false
	end

	prepareToReadContext(p2, p5, New.markWorkInProgressReceivedUpdate)
	constructClassInstance(p2, p3, p4)
	mountClassInstance(p2, p3, p4, p5)
	return finishClassComponent(nil, p2, p3, true, v4, p5)
end

local function mountIndeterminateComponent(data, current, kind, p)
	if data ~= nil then
		data.alternate = nil
		current.alternate = nil
		current.flags = bit32.bor(current.flags, Placement)
	end

	local pendingProps = current.pendingProps
	local v4

	if not disableLegacyContext then
		v4 = getMaskedContext(current, (getUnmaskedContext(current, kind, false)))
	end

	prepareToReadContext(current, p, New.markWorkInProgressReceivedUpdate)
	local v5

	if __DEV__ then
		if type(kind) == "table" and type(kind.render) == "function" then
			local v6 = getComponentName(kind) or "Unknown"

			if not v3.didWarnAboutBadClass[v6] then
				console.error(
					"The <%s /> component appears to have a render method, but doesn't extend React.Component. This is likely to cause errors. Change %s to extend React.Component instead.",
					v6,
					v6
				)
				v3.didWarnAboutBadClass[v6] = true
			end
		end

		if bit32.band(current.mode, strictMode) ~= 0 then
			ReactStrictModeWarningsnew.recordLegacyContextWarning(current)
		end

		setIsRendering(true)
		ReactCurrentOwner.current = current
		v5 = renderWithHooks(nil, current, kind, pendingProps, v4, p)
		setIsRendering(false)
	else
		v5 = renderWithHooks(nil, current, kind, pendingProps, v4, p)
	end

	current.flags = bit32.bor(current.flags, PerformedWork)
	local typeName = type(v5)

	if __DEV__ and v5 ~= nil and typeName == "table" and type(v5.render) == "function" and v5["$$typeof"] == nil then
		local v6 = getComponentName(kind) or "Unknown"

		if not v3.didWarnAboutModulePatternComponent[v6] then
			console.error(
				"The <%s /> component appears to be a function component that returns a class instance. Change %s to a class that extends React.Component instead. ",
				v6,
				v6
			)
			v3.didWarnAboutModulePatternComponent[v6] = true
		end
	end

	if
		disableModulePatternComponents
		or v5 == nil
		or typeName ~= "table"
		or type(v5.render) ~= "function"
		or v5["$$typeof"] ~= nil
	then
		current.tag = FunctionComponent

		if __DEV__ then
			if disableLegacyContext and kind.contextTypes then
				console.error(
					"%s uses the legacy contextTypes API which is no longer supported. Use React.createContext() with React.useContext() instead.",
					getComponentName(kind) or "Unknown"
				)
			end

			if debugRenderPhaseSideEffectsForStrictMode and bit32.band(current.mode, strictMode) ~= 0 then
				disableLogs()
				local success, result = xpcall(renderWithHooks, describeError, nil, current, kind, pendingProps, v4, p)
				reenableLogs()

				if success then
					v5 = result
				else
					error(result)
				end
			end
		end

		current.child = mountChildFibers(current, nil, v5, p)

		if __DEV__ then
			validateFunctionComponentInDev(current, kind)
		end

		return current.child
	else
		if __DEV__ then
			local v6 = getComponentName(kind) or "Unknown"

			if not v3.didWarnAboutModulePatternComponent[v6] then
				console.error(
					"The <%s /> component appears to be a function component that returns a class instance. " .. "Change %s to a class that extends React.Component instead. " .. v6,
					v6
				)
				v3.didWarnAboutModulePatternComponent[v6] = true
			end
		end

		current.tag = ClassComponent
		current.memoizedState = nil
		current.updateQueue = nil
		local v6

		if isContextProvider(kind) then
			pushContextProvider(current)
			v6 = true
		else
			v6 = false
		end

		current.memoizedState = v5.state
		initializeUpdateQueue(current)
		local getDerivedStateFromProps

		if type(kind) ~= "function" then
			getDerivedStateFromProps = kind.getDerivedStateFromProps
		end

		if getDerivedStateFromProps ~= nil and type(getDerivedStateFromProps) == "function" then
			applyDerivedStateFromProps(current, kind, getDerivedStateFromProps, pendingProps)
		end

		adoptClassInstance(current, v5)
		mountClassInstance(current, kind, pendingProps, p)
		return finishClassComponent(nil, current, kind, true, v6, p)
	end
end

function validateFunctionComponentInDev(data, callback)
	if __DEV__ then
		if data.ref ~= nil then
			local v4 = ""
			local currentFiberOwnerNameInDevOrNull = getCurrentFiberOwnerNameInDevOrNull()

			if currentFiberOwnerNameInDevOrNull then
				v4 ..= "\n\nCheck the render method of `" .. currentFiberOwnerNameInDevOrNull .. "`."
			end

			local v5 = currentFiberOwnerNameInDevOrNull or data._debugID or ""
			local debugSource = data._debugSource

			if debugSource then
				v5 = debugSource.fileName .. ":" .. debugSource.lineNumber
			end

			if not v3.didWarnAboutFunctionRefs[v5] then
				v3.didWarnAboutFunctionRefs[v5] = true
				console.error(
					"Function components cannot be given refs. Attempts to access this ref will fail. Did you mean to use React.forwardRef()?%s",
					v4
				)
			end
		end

		if
			warnAboutDefaultPropsOnFunctionComponents
			and type(callback) ~= "function"
			and callback.defaultProps ~= nil
		then
			local v4 = getComponentName(callback) or "Unknown"

			if not v3.didWarnAboutDefaultPropsOnFunctionComponent[v4] then
				console.error(
					"%s: Support for defaultProps will be removed from function components in a future major release.",
					v4
				)
				v3.didWarnAboutDefaultPropsOnFunctionComponent[v4] = true
			end
		end

		if
			type(callback) ~= "function"
			and callback.getDerivedStateFromProps ~= nil
			and type(callback.getDerivedStateFromProps) == "function"
		then
			local v4 = getComponentName(callback) or "Unknown"

			if not v3.didWarnAboutGetDerivedStateOnFunctionComponent[v4] then
				console.error("%s: Function components do not support getDerivedStateFromProps.", v4)
				v3.didWarnAboutGetDerivedStateOnFunctionComponent[v4] = true
			end
		end

		if type(callback) ~= "function" and callback.contextType ~= nil and type(callback.contextType) == "table" then
			local v4 = getComponentName(callback) or "Unknown"

			if not v3.didWarnAboutContextTypeOnFunctionComponent[v4] then
				console.error("%s: Function components do not support contextType.", v4)
				v3.didWarnAboutContextTypeOnFunctionComponent[v4] = true
			end
		end
	end
end

local memoizedState3 = { dehydrated = nil, retryLane = ReactFiberLane.NoLane }

local function mountSuspenseOffscreenState(baseLanes)
	return { baseLanes = baseLanes }
end

local function updateSuspenseOffscreenState(memoizedState, p) -- 1 equivalent call inferred from this helper
	return {
		baseLanes = ReactFiberLane.mergeLanes(memoizedState.baseLanes, p)
	}
end

local function shouldRemainOnFallback(current, p, _, _) -- 1 equivalent call inferred from this helper
	if p == nil or p.memoizedState ~= nil then
		return hasSuspenseContext(current, forceSuspenseFallback)
	end

	return false
end

local function getRemainingWorkInPrimaryTree(p, p2) -- 1 equivalent call inferred from this helper
	return ReactFiberLane.removeLanes(p.childLanes, p2)
end

local updateSuspensePrimaryChildren
local mountDehydratedSuspenseComponent
local mountSuspensePrimaryChildren
local updateSuspenseFallbackChildren
local updateDehydratedSuspenseComponent

local function updateSuspenseComponent(data, state, baseLanes)
	local pendingProps = state.pendingProps

	if __DEV__ and shouldSuspend(state) then -- inferred equivalent call
		state.flags = bit32.bor(state.flags, DidCapture)
	end

	local current = suspenseStackCursor.current
	local flag = false
	local v4 = bit32.band(state.flags, DidCapture) ~= NoFlags

	if v4 then
		state.flags = bit32.band(state.flags, (bit32.bnot(DidCapture)))
		flag = true
	elseif shouldRemainOnFallback(current, data) then -- inferred equivalent call
		state.flags = bit32.band(state.flags, (bit32.bnot(DidCapture)))
		flag = true
	elseif
		(data == nil or data.memoizedState ~= nil)
		and pendingProps.fallback ~= nil
		and pendingProps.unstable_avoidThisFallback ~= true
	then
		current = addSubtreeSuspenseContext(current, invisibleParentSuspenseContext)
	end

	pushSuspenseContext(state, (setDefaultShallowSuspenseContext(current)))

	if data == nil then
		if pendingProps.fallback ~= nil then
			tryToClaimNextHydratableInstance(state)

			if enableSuspenseServerRenderer then
				local memoizedState = state.memoizedState

				if memoizedState ~= nil then
					local dehydrated = memoizedState.dehydrated

					if dehydrated ~= nil then
						return mountDehydratedSuspenseComponent(state, dehydrated, baseLanes)
					end
				end
			end
		end

		local children = pendingProps.children
		local fallback = pendingProps.fallback

		if flag then
			local v5 = mountSuspenseFallbackChildren(state, children, fallback, baseLanes)
			state.child.memoizedState = { baseLanes = baseLanes }
			state.memoizedState = memoizedState3
			return v5
		else
			if
				pendingProps.unstable_expectedLoadTime == nil
				or type(pendingProps.unstable_expectedLoadTime) ~= "number"
			then
				return mountSuspensePrimaryChildren(state, children, baseLanes)
			end

			local v5 = mountSuspenseFallbackChildren(state, children, fallback, baseLanes)
			state.child.memoizedState = { baseLanes = baseLanes }
			state.memoizedState = memoizedState3
			state.lanes = ReactFiberLane.SomeRetryLane

			if enableSchedulerTracing then
				markSpawnedWork(ReactFiberLane.SomeRetryLane)
			end

			return v5
		end
	else
		local memoizedState = data.memoizedState

		if memoizedState ~= nil and enableSuspenseServerRenderer then
			local dehydrated = memoizedState.dehydrated

			if dehydrated ~= nil then
				if not v4 then
					return updateDehydratedSuspenseComponent(data, state, dehydrated, memoizedState, baseLanes)
				end

				if state.memoizedState == nil then
					local children = pendingProps.children
					local fallback = pendingProps.fallback
					local v5 = mountSuspenseFallbackAfterRetryWithoutHydrating(
						data,
						state,
						children,
						fallback,
						baseLanes
					)
					state.child.memoizedState = { baseLanes = baseLanes }
					state.memoizedState = memoizedState3
					return v5
				else
					state.child = data.child
					state.flags = bit32.bor(state.flags, DidCapture)
					return nil
				end
			end
		end

		if flag then
			local fallback = pendingProps.fallback
			local children = pendingProps.children
			local v5 = updateSuspenseFallbackChildren(data, state, children, fallback, baseLanes)
			local child = state.child
			local memoizedState2 = data.child.memoizedState

			if memoizedState2 == nil then
				child.memoizedState = { baseLanes = baseLanes }
			else
				child.memoizedState = updateSuspenseOffscreenState(memoizedState2, baseLanes) -- inferred equivalent call
			end

			child.childLanes = getRemainingWorkInPrimaryTree(data, baseLanes) -- inferred equivalent call
			state.memoizedState = memoizedState3
			return v5
		else
			local children = pendingProps.children
			local v5 = updateSuspensePrimaryChildren(data, state, children, baseLanes)
			state.memoizedState = nil
			return v5
		end
	end
end

mountSuspensePrimaryChildren = function(return_, children, p)
	local fiberFromOffscreen = createFiberFromOffscreen({ mode = "visible", children = children }, return_.mode, p, nil)
	fiberFromOffscreen.return_ = return_
	return_.child = fiberFromOffscreen
	return fiberFromOffscreen
end

function mountSuspenseFallbackChildren(return_, children, p, p2)
	local mode = return_.mode
	local child = return_.child
	local pendingProps = { mode = "hidden", children = children }

	if bit32.band(mode, blockingMode) == noMode and child ~= nil then
		child.childLanes = ReactFiberLane.NoLanes
		child.pendingProps = pendingProps

		if enableProfilerTimer and bit32.band(return_.mode, profileMode) ~= 0 then
			child.actualDuration = 0
			child.actualStartTime = -1
			child.selfBaseDuration = 0
			child.treeBaseDuration = 0
		end
	else
		child = createFiberFromOffscreen(pendingProps, mode, ReactFiberLane.NoLanes, nil)
	end

	local fiberFromFragment = createFiberFromFragment(p, mode, p2, nil)
	child.return_ = return_
	fiberFromFragment.return_ = return_
	child.sibling = fiberFromFragment
	return_.child = child
	return fiberFromFragment
end

local function createWorkInProgressOffscreenFiber(child, p) -- 1 equivalent call inferred from this helper
	return createWorkInProgress(child, p)
end

updateSuspensePrimaryChildren = function(p, return_, children, lanes)
	local child = p.child
	local sibling = child.sibling
	local workInProgressOffscreenFiber = createWorkInProgressOffscreenFiber(child, { -- inferred equivalent call
		mode = "visible",
		children = children
	})

	if bit32.band(return_.mode, blockingMode) == noMode then
		workInProgressOffscreenFiber.lanes = lanes
	end

	workInProgressOffscreenFiber.return_ = return_
	workInProgressOffscreenFiber.sibling = nil

	if sibling ~= nil then
		local deletions = return_.deletions

		if deletions == nil then
			return_.deletions = { sibling }
			return_.flags = bit32.bor(return_.flags, Deletion)
		else
			table.insert(deletions, sibling)
		end
	end

	return_.child = workInProgressOffscreenFiber
	return workInProgressOffscreenFiber
end

updateSuspenseFallbackChildren = function(p, return_, children, fallback, p2)
	local mode = return_.mode
	local child = p.child
	local sibling = child.sibling
	local pendingProps = { mode = "hidden", children = children }
	local child2

	if bit32.band(mode, blockingMode) == noMode and return_.child ~= child then
		child2 = return_.child
		child2.childLanes = ReactFiberLane.NoLanes
		child2.pendingProps = pendingProps

		if enableProfilerTimer and bit32.band(return_.mode, profileMode) ~= 0 then
			child2.actualDuration = 0
			child2.actualStartTime = -1
			child2.selfBaseDuration = child.selfBaseDuration
			child2.treeBaseDuration = child.treeBaseDuration
		end

		return_.deletions = nil
	else
		child2 = createWorkInProgress(child, pendingProps)
		child2.subtreeFlags = bit32.band(child.subtreeFlags, StaticMask)
	end

	local sibling2

	if sibling == nil then
		sibling2 = createFiberFromFragment(fallback, mode, p2, nil)
		sibling2.flags = bit32.bor(sibling2.flags, Placement)
	else
		sibling2 = createWorkInProgress(sibling, fallback)
	end

	sibling2.return_ = return_
	child2.return_ = return_
	child2.sibling = sibling2
	return_.child = child2
	return sibling2
end

local function retrySuspenseComponentWithoutHydrating(p, state, p2) -- 4 equivalent calls inferred from this helper
	reconcileChildFibers(state, p.child, nil, p2)
	local children = state.pendingProps.children
	local v4 = mountSuspensePrimaryChildren(state, children, p2)
	v4.flags = bit32.bor(v4.flags, Placement)
	state.memoizedState = nil
	return v4
end

function mountSuspenseFallbackAfterRetryWithoutHydrating(p, return_, p2, p3, p4)
	local mode = return_.mode
	local fiberFromOffscreen = createFiberFromOffscreen(p2, mode, ReactFiberLane.NoLanes, nil)
	local fiberFromFragment = createFiberFromFragment(p3, mode, p4, nil)
	fiberFromFragment.flags = bit32.bor(fiberFromFragment.flags, Placement)
	fiberFromOffscreen.return_ = return_
	fiberFromFragment.return_ = return_
	fiberFromOffscreen.sibling = fiberFromFragment
	return_.child = fiberFromOffscreen

	if bit32.band(return_.mode, blockingMode) ~= noMode then
		reconcileChildFibers(return_, p.child, nil, p4)
	end

	return fiberFromFragment
end

mountDehydratedSuspenseComponent = function(state, dehydrated, _)
	if bit32.band(state.mode, blockingMode) == noMode then
		if __DEV__ then
			console.error("Cannot hydrate Suspense in legacy mode. Switch fromReactDOM.hydrate(element, container) to ReactDOM.createBlockingRoot(container, { hydrate: true }).render(element) or remove the Suspense componentsthe server rendered components.")
		end

		state.lanes = ReactFiberLane.laneToLanes(ReactFiberLane.SyncLane)
	elseif isSuspenseInstanceFallback(dehydrated) then
		if enableSchedulerTracing then
			markSpawnedWork(ReactFiberLane.DefaultHydrationLane)
		end

		state.lanes = ReactFiberLane.laneToLanes(ReactFiberLane.DefaultHydrationLane)
	else
		state.lanes = ReactFiberLane.laneToLanes(ReactFiberLane.OffscreenLane)

		if enableSchedulerTracing then
			markSpawnedWork(ReactFiberLane.OffscreenLane)
		end
	end

	return nil
end

updateDehydratedSuspenseComponent = function(p, state, dehydrated, memoizedState, p2)
	warnIfHydrating()

	if bit32.band(getExecutionContext(), retryAfterError) ~= noContext then
		return retrySuspenseComponentWithoutHydrating(p, state, p2) -- inferred equivalent call
	end

	if not (bit32.band(state.mode, blockingMode) ~= noMode and not isSuspenseInstanceFallback(dehydrated)) then
		return retrySuspenseComponentWithoutHydrating(p, state, p2) -- inferred equivalent call
	end

	local includesSomeLane = ReactFiberLane.includesSomeLane(p2, p.childLanes)

	if v2 or includesSomeLane then
		local workInProgressRoot = getWorkInProgressRoot()

		if workInProgressRoot ~= nil then
			local bumpedLaneForHydration = ReactFiberLane.getBumpedLaneForHydration(workInProgressRoot, p2)

			if
				bumpedLaneForHydration ~= ReactFiberLane.NoLane
				and bumpedLaneForHydration ~= memoizedState.retryLane
			then
				memoizedState.retryLane = bumpedLaneForHydration
				scheduleUpdateOnFiber(p, bumpedLaneForHydration, ReactFiberLane.NoTimestamp)
			end
		end

		renderDidSuspendDelayIfPossible()
		return retrySuspenseComponentWithoutHydrating(p, state, p2) -- inferred equivalent call
	elseif isSuspenseInstancePending(dehydrated) then
		state.flags = bit32.bor(state.flags, DidCapture)
		state.child = p.child

		local function fn()
			return retryDehydratedSuspenseBoundary(p)
		end

		if enableSchedulerTracing then
			if unstable_wrap == nil then
				local scheduler = require(script.Parent.Parent:WaitForChild("scheduler"))
				unstable_wrap = scheduler.tracing.unstable_wrap
			end

			fn = unstable_wrap(fn)
		end

		registerSuspenseInstanceRetry(dehydrated, fn)
		return nil
	else
		reenterHydrationStateFromDehydratedSuspenseInstance(state, dehydrated)
		local children = state.pendingProps.children
		local v4 = mountSuspensePrimaryChildren(state, children, p2)
		v4.flags = bit32.bor(v4.flags, Hydrating)
		return v4
	end

	return retrySuspenseComponentWithoutHydrating(p, state, p2) -- inferred equivalent call
end

function updatePortalComponent(p, state, p2)
	pushHostContainer(state, state.stateNode.containerInfo)
	local pendingProps = state.pendingProps

	if p == nil then
		state.child = reconcileChildFibers(state, nil, pendingProps, p2)
	else
		reconcileChildren(p, state, pendingProps, p2) -- inferred equivalent call
	end

	return state.child
end

local v4 = false

local function updateContextProvider(data, data2, p)
	local context = data2.type._context
	local pendingProps = data2.pendingProps
	local memoizedProps = data2.memoizedProps
	local value = pendingProps.value

	if __DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__ then
		if array.indexOf(object.keys(pendingProps), "value") < 1 and not v4 then
			v4 = true
			console.error("The `value` prop is required for the `<Context.Provider>`. Did you misspell it or forget to pass it?")
		end

		local propTypes = data2.type.propTypes
		local validateProps = data2.type.validateProps

		if propTypes or validateProps then
			checkPropTypes(propTypes, validateProps, pendingProps, "prop", "Context.Provider")
		end
	end

	pushProvider(data2, value)

	if memoizedProps ~= nil then
		local v5 = calculateChangedBits(context, value, memoizedProps.value)

		if v5 == 0 then
			if memoizedProps.children == pendingProps.children and not hasContextChanged() then
				return bailoutOnAlreadyFinishedWork(data, data2, p)
			end
		else
			propagateContextChange(data2, context, v5, p)
		end
	end

	reconcileChildren(data, data2, pendingProps.children, p) -- inferred equivalent call
	return data2.child
end

local v5 = { usingContextAsConsumer = false, usingLegacyConsumer = false }

function updateContextConsumer(p, current, p2)
	local kind = current.type

	if __DEV__ then
		if kind._context == nil then
			if kind ~= kind.Consumer and not v5.usingContextAsConsumer then
				v5.usingContextAsConsumer = true
				console.error("Rendering <Context> directly is not supported and will be removed in a future major release. Did you mean to render <Context.Consumer> instead?")
			end
		else
			kind = kind._context
		end
	end

	local pendingProps = current.pendingProps
	local render

	if pendingProps.render then
		if __DEV__ and __COMPAT_WARNINGS__ and not v5.usingLegacyConsumer then
			v5.usingLegacyConsumer = true
			console.warn([[
Your Context.Consumer component is using legacy Roact syntax, which won't be supported in future versions of Roact. 
Please provide no props and supply the 'render' function as a child (the 3rd argument of createElement). For example: 
       createElement(ContextConsumer, {render = function(...) end})
becomes:
       createElement(ContextConsumer, nil, function(...) end)
For more info, reference the React documentation here: 
https://reactjs.org/docs/context.html#contextconsumer]])
		end

		render = pendingProps.render
	else
		render = pendingProps.children
	end

	if __DEV__ and type(render) ~= "function" then
		console.error("A context consumer was rendered with multiple children, or a child that isn't a function. A context consumer expects a single child that is a function. If you did pass a function, make sure there is no trailing or leading whitespace around it.")
	end

	prepareToReadContext(current, p2, New.markWorkInProgressReceivedUpdate)
	local v6 = readContext(kind, pendingProps.unstable_observedBits)
	local v7

	if __DEV__ then
		ReactCurrentOwner.current = current
		setIsRendering(true)
		v7 = render(v6)
		setIsRendering(false)
	else
		v7 = render(v6)
	end

	current.flags = bit32.bor(current.flags, PerformedWork)
	reconcileChildren(p, current, v7, p2) -- inferred equivalent call
	return current.child
end

function New.markWorkInProgressReceivedUpdate()
	v2 = true
end

bailoutOnAlreadyFinishedWork = function(p, state, p2)
	if p then
		state.dependencies = p.dependencies
	end

	if enableProfilerTimer then
		stopProfilerTimerIfRunning(state)
	end

	markSkippedUpdateLanes(state.lanes)

	if not ReactFiberLane.includesSomeLane(p2, state.childLanes) then
		return nil
	end

	cloneChildFibers(p, state)
	return state.child
end

function remountFiber(p, state, p2)
	if not __DEV__ then
		error("Did not expect this call in production. This is a bug in React. Please file an issue.")
		return
	end

	local return_ = state.return_

	if return_ == nil then
		error("Cannot swap the root fiber.")
	end

	assert(return_ ~= nil, "returnFiber was nil in remountFiber")
	p.alternate = nil
	state.alternate = nil
	p2.index = state.index
	p2.sibling = state.sibling
	p2.return_ = state.return_
	p2.ref = state.ref

	if state == return_.child then
		return_.child = p2
	else
		local child = return_.child

		if child == nil then
			error("Expected parent to have a child.")
		end

		assert(child ~= nil, "prevSibling was nil in remountFiber")

		while child.sibling ~= state do
			child = child.sibling

			if child == nil then
				error("Expected to find the previous sibling.")
			end
		end

		child.sibling = p2
	end

	local deletions = return_.deletions

	if deletions == nil then
		return_.deletions = { p }
		return_.flags = bit32.bor(return_.flags, Deletion)
	else
		table.insert(deletions, p)
	end

	p2.flags = bit32.bor(p2.flags, Placement)
	return p2
end

function New.beginWork(data, state, p)
	-- [DEDUP] synthesized from 2 duplicated terminal regions
	local function deduplicatedTail2()
		if not (state.tag ~= OffscreenComponent and state.tag ~= LegacyHiddenComponent) then
			return (updateOffscreenComponent(data, state, p))
		end

		invariant(
			false,
			"Unknown unit of work tag (%s). This error is likely caused by a bug in React. Please file an issue.",
			(tostring(state.tag))
		)
		return nil
	end

	local lanes = state.lanes

	if __DEV__ and state._debugNeedsRemount and data ~= nil then
		return remountFiber(
			data,
			state,
			createFiberFromTypeAndProps(
				state.type,
				state.key,
				state.pendingProps,
				state._debugOwner or nil,
				state.mode,
				state.lanes
			)
		)
	end

	local elementType, kind, pendingProps, kind2, pendingProps2, v6, kind3, pendingProps3, kind4, pendingProps4, v7, _, _, _, kind5, pendingProps5, v8

	-- [DEDUP] synthesized from 2 duplicated terminal regions
	local function deduplicatedTail()
		local v9, propTypes, validateProps

		if (__DEV__ or __DISABLE_ALL_WARNINGS_EXCEPT_PROP_VALIDATION__) and state.type ~= state.elementType then
			if type(kind4) == "table" then
				propTypes = kind4.propTypes
				validateProps = kind4.validateProps
			end

			if propTypes or validateProps then
				checkPropTypes(propTypes, validateProps, v7, "prop", getComponentName(kind4))
			end
		end

		v9 = resolveDefaultProps(kind4.type, v7)
		return updateMemoComponent(data, state, kind4, v9, lanes, p)
	end

	if data == nil then
		v2 = false
	else
		if data.memoizedProps == state.pendingProps and not hasContextChanged() then
			local v9

			if __DEV__ then
				v9 = state.type ~= data.type
			else
				v9 = false
			end

			if not v9 then
				if ReactFiberLane.includesSomeLane(p, lanes) then
					if bit32.band(data.flags, ForceUpdateForLegacySuspense) == NoFlags then
						v2 = false
					else
						v2 = true
					end

					state.lanes = ReactFiberLane.NoLanes

					if state.tag == ReactWorkTags.IndeterminateComponent then
						return mountIndeterminateComponent(data, state, state.type, p)
					end

					if state.tag == LazyComponent then
						elementType = state.elementType
						return (mountLazyComponent(data, state, elementType, lanes, p))
					end

					if state.tag == FunctionComponent then
						kind = state.type
						pendingProps = state.pendingProps

						if state.elementType ~= kind then
							pendingProps = resolveDefaultProps(kind, pendingProps)
						end

						return updateFunctionComponent(data, state, kind, pendingProps, p)
					elseif state.tag == ClassComponent then
						kind2 = state.type
						pendingProps2 = state.pendingProps
						v6 = state.elementType == kind2 and pendingProps2 or resolveDefaultProps(kind2, pendingProps2)
						return (updateClassComponent(data, state, kind2, v6, p))
					else
						if state.tag == HostRoot then
							return updateHostRoot(data, state, p)
						end

						if state.tag == HostComponent then
							return (updateHostComponent(data, state, p))
						end

						if state.tag == HostText then
							if data == nil then
								tryToClaimNextHydratableInstance(state)
							end

							return nil
						else
							if state.tag == SuspenseComponent then
								return updateSuspenseComponent(data, state, p)
							end

							if state.tag == HostPortal then
								return updatePortalComponent(data, state, p)
							end

							if state.tag == ForwardRef then
								kind3 = state.type
								pendingProps3 = state.pendingProps

								if state.elementType ~= kind3 then
									pendingProps3 = resolveDefaultProps(kind3, pendingProps3)
								end

								return updateForwardRef(data, state, kind3, pendingProps3, p)
							else
								if state.tag == Fragment then
									return updateFragment(data, state, p)
								end

								if state.tag == Mode then
									return updateMode(data, state, p)
								end

								if state.tag == Profiler then
									return updateProfiler(data, state, p)
								end

								if state.tag == ContextProvider then
									return updateContextProvider(data, state, p)
								end

								if state.tag == ContextConsumer then
									return updateContextConsumer(data, state, p)
								end

								if state.tag == MemoComponent then
									kind4 = state.type
									pendingProps4 = state.pendingProps
									v7 = resolveDefaultProps(kind4, pendingProps4)
									return deduplicatedTail()
								else
									if state.tag == SimpleMemoComponent then
										return updateSimpleMemoComponent(
											data,
											state,
											state.type,
											state.pendingProps,
											lanes,
											p
										)
									end

									if state.tag == IncompleteClassComponent then
										kind5 = state.type
										pendingProps5 = state.pendingProps
										v8 = state.elementType == kind5 and pendingProps5
											or resolveDefaultProps(kind5, pendingProps5)
										return mountIncompleteClassComponent(data, state, kind5, v8, p)
									else
										return deduplicatedTail2()
									end
								end
							end
						end
					end
				else
					v2 = false

					if state.tag == HostRoot then
						pushHostRootContext(state) -- inferred equivalent call
						resetHydrationState()
						return bailoutOnAlreadyFinishedWork(data, state, p)
					else
						if state.tag == HostComponent then
							pushHostContext(state)
							return bailoutOnAlreadyFinishedWork(data, state, p)
						end

						if state.tag == ClassComponent then
							if isContextProvider(state.type) then
								pushContextProvider(state)
							end

							return bailoutOnAlreadyFinishedWork(data, state, p)
						else
							if state.tag == HostPortal then
								pushHostContainer(state, state.stateNode.containerInfo)
								return bailoutOnAlreadyFinishedWork(data, state, p)
							end

							if state.tag == ContextProvider then
								pushProvider(state, state.memoizedProps.value)
								return bailoutOnAlreadyFinishedWork(data, state, p)
							elseif state.tag == Profiler then
								if enableProfilerTimer then
									local stateNode = state.stateNode
									stateNode.effectDuration = 0
									stateNode.passiveEffectDuration = 0
								end

								return bailoutOnAlreadyFinishedWork(data, state, p)
							elseif state.tag == SuspenseComponent then
								local memoizedState = state.memoizedState

								if memoizedState == nil then
									pushSuspenseContext(
										state,
										setDefaultShallowSuspenseContext(suspenseStackCursor.current)
									)
									return bailoutOnAlreadyFinishedWork(data, state, p)
								end

								if enableSuspenseServerRenderer and memoizedState.dehydrated ~= nil then
									pushSuspenseContext(
										state,
										setDefaultShallowSuspenseContext(suspenseStackCursor.current)
									)
									state.flags = bit32.bor(state.flags, DidCapture)
									return nil
								else
									local childLanes = state.child.childLanes

									if ReactFiberLane.includesSomeLane(p, childLanes) then
										return updateSuspenseComponent(data, state, p)
									end

									pushSuspenseContext(
										state,
										setDefaultShallowSuspenseContext(suspenseStackCursor.current)
									)
									local v10 = bailoutOnAlreadyFinishedWork(data, state, p)

									if v10 == nil then
										return nil
									end

									return v10.sibling
								end
							elseif state.tag == SuspenseListComponent then
								print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
								print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!")
								print("UNIMPLEMENTED ERROR: " .. tostring("beginWork: SuspenseListComponent"))
								error("FIXME (roblox): beginWork: SuspenseListComponent is unimplemented", 2)
								return bailoutOnAlreadyFinishedWork(data, state, p)
							else
								if state.tag ~= OffscreenComponent and state.tag ~= LegacyHiddenComponent then
									return bailoutOnAlreadyFinishedWork(data, state, p)
								end

								state.lanes = ReactFiberLane.NoLanes
								return (updateOffscreenComponent(data, state, p))
							end
						end
					end
				end
			end
		end

		v2 = true
	end

	state.lanes = ReactFiberLane.NoLanes

	if state.tag == ReactWorkTags.IndeterminateComponent then
		return mountIndeterminateComponent(data, state, state.type, p)
	end

	if state.tag == LazyComponent then
		elementType = state.elementType
		return (mountLazyComponent(data, state, elementType, lanes, p))
	end

	if state.tag == FunctionComponent then
		kind = state.type
		pendingProps = state.pendingProps

		if state.elementType ~= kind then
			pendingProps = resolveDefaultProps(kind, pendingProps)
		end

		return updateFunctionComponent(data, state, kind, pendingProps, p)
	elseif state.tag == ClassComponent then
		kind2 = state.type
		pendingProps2 = state.pendingProps
		v6 = state.elementType == kind2 and pendingProps2 or resolveDefaultProps(kind2, pendingProps2)
		return (updateClassComponent(data, state, kind2, v6, p))
	else
		if state.tag == HostRoot then
			return updateHostRoot(data, state, p)
		end

		if state.tag == HostComponent then
			return (updateHostComponent(data, state, p))
		end

		if state.tag == HostText then
			if data == nil then
				tryToClaimNextHydratableInstance(state)
			end

			return nil
		else
			if state.tag == SuspenseComponent then
				return updateSuspenseComponent(data, state, p)
			end

			if state.tag == HostPortal then
				return updatePortalComponent(data, state, p)
			end

			if state.tag == ForwardRef then
				kind3 = state.type
				pendingProps3 = state.pendingProps

				if state.elementType ~= kind3 then
					pendingProps3 = resolveDefaultProps(kind3, pendingProps3)
				end

				return updateForwardRef(data, state, kind3, pendingProps3, p)
			else
				if state.tag == Fragment then
					return updateFragment(data, state, p)
				end

				if state.tag == Mode then
					return updateMode(data, state, p)
				end

				if state.tag == Profiler then
					return updateProfiler(data, state, p)
				end

				if state.tag == ContextProvider then
					return updateContextProvider(data, state, p)
				end

				if state.tag == ContextConsumer then
					return updateContextConsumer(data, state, p)
				end

				if state.tag == MemoComponent then
					kind4 = state.type
					pendingProps4 = state.pendingProps
					v7 = resolveDefaultProps(kind4, pendingProps4)
					return deduplicatedTail()
				else
					if state.tag == SimpleMemoComponent then
						return updateSimpleMemoComponent(data, state, state.type, state.pendingProps, lanes, p)
					end

					if state.tag == IncompleteClassComponent then
						kind5 = state.type
						pendingProps5 = state.pendingProps
						v8 = state.elementType == kind5 and pendingProps5 or resolveDefaultProps(kind5, pendingProps5)
						return mountIncompleteClassComponent(data, state, kind5, v8, p)
					else
						return deduplicatedTail2()
					end
				end
			end
		end
	end
end

return New