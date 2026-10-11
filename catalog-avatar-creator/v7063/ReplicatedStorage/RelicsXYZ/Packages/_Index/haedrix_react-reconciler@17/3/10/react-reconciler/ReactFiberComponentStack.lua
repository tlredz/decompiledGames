local parent = script.Parent.Parent
local ReactGlobals = require(parent.ReactGlobals)
require(parent.LuauPolyfill)
require(script.Parent.ReactInternalTypes)
local ReactWorkTags = require(script.Parent.ReactWorkTags)
local HostComponent = ReactWorkTags.HostComponent
local LazyComponent = ReactWorkTags.LazyComponent
local SuspenseComponent = ReactWorkTags.SuspenseComponent
local SuspenseListComponent = ReactWorkTags.SuspenseListComponent
local FunctionComponent = ReactWorkTags.FunctionComponent
local IndeterminateComponent = ReactWorkTags.IndeterminateComponent
local ForwardRef = ReactWorkTags.ForwardRef
local SimpleMemoComponent = ReactWorkTags.SimpleMemoComponent
local ClassComponent = ReactWorkTags.ClassComponent
local Shared = require(parent.Shared)
local ReactComponentStackFrame = Shared.ReactComponentStackFrame
local describeBuiltInComponentFrame = ReactComponentStackFrame.describeBuiltInComponentFrame
local describeFunctionComponentFrame = ReactComponentStackFrame.describeFunctionComponentFrame
local describeClassComponentFrame = ReactComponentStackFrame.describeClassComponentFrame

local function describeFiber(return_)
	local kind = nil

	if ReactGlobals.__DEV__ then
		local debugOwner = return_._debugOwner

		if debugOwner then
			kind = debugOwner.type
		end
	end

	local debugSource

	if ReactGlobals.__DEV__ then
		debugSource = return_._debugSource
	end

	if return_.tag == HostComponent then
		return describeBuiltInComponentFrame(return_.type, debugSource, kind)
	end

	if return_.tag == LazyComponent then
		return describeBuiltInComponentFrame("Lazy", debugSource, kind)
	end

	if return_.tag == SuspenseComponent then
		return describeBuiltInComponentFrame("Suspense", debugSource, kind)
	end

	if return_.tag == SuspenseListComponent then
		return describeBuiltInComponentFrame("SuspenseList", debugSource, kind)
	end

	if
		return_.tag == FunctionComponent
		or return_.tag == IndeterminateComponent
		or return_.tag == SimpleMemoComponent
	then
		return describeFunctionComponentFrame(return_.type, debugSource, kind)
	end

	if return_.tag == ForwardRef then
		return describeFunctionComponentFrame(return_.type.render, debugSource, kind)
	end

	if return_.tag == ClassComponent then
		return describeClassComponentFrame(return_.type, debugSource, kind)
	end

	return ""
end

return {
	getStackByFiberInDevAndProd = function(p)
		local success, result = pcall(function()
			local return_ = p
			local v = ""

			repeat
				v ..= describeFiber(return_)
				return_ = return_.return_
			until return_ == nil

			return v
		end)

		if success then
			return result
		end

		if typeof(result) == "table" and result.message and result.stack then
			return "\nError generating stack: " .. result.message .. "\n" .. tostring(result.stack)
		end

		return "\nError generating stack: " .. tostring(result)
	end
}