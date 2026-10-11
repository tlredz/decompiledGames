local RelicsXYZ = script:FindFirstAncestor("RelicsXYZ")
local Shared = RelicsXYZ.Shared
local Auras = require(Shared.Auras)
local React = require(Shared.React)
local Hooks = RelicsXYZ.RelicsPlayer.Hooks
local useSignal = require(Hooks.useSignal)

local function useAuras()
	local state, setState = React.useState(Auras.GetAuras)
	useSignal(Auras.AuraAdded, function()
		setState(Auras.GetAuras())
	end, {})
	useSignal(Auras.AuraRemoved, function()
		setState(Auras.GetAuras())
	end, {})
	return state
end

return useAuras