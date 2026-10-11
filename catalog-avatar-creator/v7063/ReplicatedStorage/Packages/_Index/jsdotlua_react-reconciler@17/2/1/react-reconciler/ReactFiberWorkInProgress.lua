local ReactFiberLane = require(script.Parent:WaitForChild("ReactFiberLane"))
local NoLanes = ReactFiberLane.NoLanes
local mergeLanes = ReactFiberLane.mergeLanes
local ReactFiberWorkInProgress = {}

function ReactFiberWorkInProgress.workInProgressRootSkippedLanes(p)
	if p == nil then
		return NoLanes
	end

	NoLanes = p
	return NoLanes
end

function ReactFiberWorkInProgress.markSkippedUpdateLanes(p)
	NoLanes = mergeLanes(p, NoLanes)
end

return ReactFiberWorkInProgress