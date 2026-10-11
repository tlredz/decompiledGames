local UserInputService = game:GetService("UserInputService")
local bindableEvent = Instance.new("BindableEvent")
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
	bindableEvent:Fire(UserInputService.PreferredInput)
end)
local v = { Changed = bindableEvent.Event }

function v.get()
	return UserInputService.PreferredInput
end

function v.getGamepadGlyph(p)
	local success, result = pcall(function()
		return UserInputService:GetImageForKeyCode(p)
	end)

	if success then
		return result
	end

	return ""
end

return table.freeze(v)