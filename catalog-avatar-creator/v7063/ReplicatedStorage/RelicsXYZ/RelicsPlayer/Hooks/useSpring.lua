local Shared = script:FindFirstAncestor("RelicsXYZ").Shared
local React = require(Shared.React)
require(Shared.Ripple)
local parent = script.Parent
local useClock = require(parent.useClock)
local useMotion = require(parent.useMotion)

local function getBindingValue(object) -- 2 equivalent calls inferred from this helper
	if type(object) == "table" then
		return object:getValue()
	end

	return object
end

local function useSpring(object, p, value: number?)
	local bindingValue = getBindingValue(object) -- inferred equivalent call
	local v, v2 = useMotion(bindingValue, value)
	local ref = React.useRef(bindingValue)
	useClock(value or 60, function()
		bindingValue = getBindingValue(object) -- inferred equivalent call

		if bindingValue ~= ref.current then
			ref.current = bindingValue
			v2:spring(bindingValue, p)
		end
	end, { value })
	return v, v2
end

return useSpring