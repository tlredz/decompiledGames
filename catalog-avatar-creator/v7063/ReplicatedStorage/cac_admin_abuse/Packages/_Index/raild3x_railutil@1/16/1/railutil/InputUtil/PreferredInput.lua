local UserInputService = game:GetService("UserInputService")
local Touch = Enum.UserInputType.Touch
local Keyboard = Enum.UserInputType.Keyboard
local frozen = table.freeze({
	MouseKeyboard = "MouseKeyboard",
	Gamepad = "Gamepad",
	Touch = "Touch"
})
local v = nil
local v2 = {}
v = {
	Current = frozen.MouseKeyboard,
	Enum = frozen,
	Observe = function(callback)
		if table.find(v2, callback) then
			error("function already subscribed", 2)
		end

		table.insert(v2, callback)
		task.spawn(callback, v.Current)
		return function()
			local index = table.find(v2, callback)

			if index then
				local count = #v2
				local v3 = v2
				v2[index] = v2[count]
				v3[count] = nil
			end
		end
	end
}

local function SetPreferred(current: string)
	if current == v.Current then
		return
	end

	v.Current = current

	for _, callback in v2 do
		task.spawn(callback, current)
	end
end

local function DeterminePreferred(p)
	if p == Touch then
		SetPreferred("Touch")
	elseif p == Keyboard or string.sub(p.Name, 1, 5) == "Mouse" then
		SetPreferred("MouseKeyboard")
	elseif string.sub(p.Name, 1, 7) == "Gamepad" then
		SetPreferred("Gamepad")
	end
end

local lastInputType = UserInputService:GetLastInputType()

if lastInputType == Touch then
	SetPreferred("Touch")
elseif lastInputType == Keyboard or string.sub(lastInputType.Name, 1, 5) == "Mouse" then
	SetPreferred("MouseKeyboard")
elseif string.sub(lastInputType.Name, 1, 7) == "Gamepad" then
	SetPreferred("Gamepad")
end

UserInputService.LastInputTypeChanged:Connect(DeterminePreferred)
return v