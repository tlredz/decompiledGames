--!native
local flag = nil

local function IsDeferred()
	if flag ~= nil then
		return flag
	end

	local bindableEvent = Instance.new("BindableEvent")
	local flag2 = false
	bindableEvent.Event:Once(function()
		flag2 = true
	end)
	bindableEvent:Fire()
	bindableEvent:Destroy()
	flag = not flag2
	return flag
end

return IsDeferred