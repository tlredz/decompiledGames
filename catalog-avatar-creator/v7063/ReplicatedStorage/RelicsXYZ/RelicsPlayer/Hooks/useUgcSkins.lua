local parent = script.Parent
local Shared = parent.Parent.Parent.Shared
local React = require(Shared.React)
local Boombox = require(Shared.Boombox)
local useSignal = require(parent.useSignal)

local function useUgcSkins()
	local state, setState = React.useState(Boombox.GetSkins)
	useSignal(Boombox.SkinAdded, function()
		setState(Boombox.GetSkins())
	end, {})
	useSignal(Boombox.SkinRemoved, function()
		setState(Boombox.GetSkins())
	end, {})
	return state
end

return useUgcSkins