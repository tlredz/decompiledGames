local Shared = script:FindFirstAncestor("RelicsXYZ").Shared
local Mutex = require(Shared.Mutex)
local React = require(Shared.React)

local function useMutex(p, p2: string?)
	local state, setState = React.useState(function()
		if p and p2 then
			return Mutex.HasLock(p, p2)
		end

		return false
	end)
	React.useEffect(function()
		if not (p and p2) then
			setState(false)
			return nil
		end

		local function update() -- 1 equivalent call inferred from this helper
			setState((Mutex.HasLock(p, p2)))
		end

		local connection = Mutex.GetLockChangedSignal(p, p2):Connect(update)
		update() -- inferred equivalent call
		return function()
			connection:Disconnect()
		end
	end, { p, p2 })
	return state
end

return useMutex