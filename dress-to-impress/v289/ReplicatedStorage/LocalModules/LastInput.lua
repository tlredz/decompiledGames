local UserInputService = game:GetService("UserInputService")
local Signal = require(game.ReplicatedStorage.Packages.Signal)
local LastInput = { Changed = Signal.new() }
local v = "MouseKeyboard"

local function lastInputTypeChanged(lastInputType)
	local v2 = v

	if string.match(lastInputType.Name, "Gamepad") then
		v = "Gamepad"
	elseif lastInputType.Name == "Keyboard" or string.match(lastInputType.Name, "Mouse") then
		v = "MouseKeyboard"
	elseif lastInputType.Name == "Touch" then
		v = "Touch"
	end

	if v2 ~= v then
		LastInput.Changed:Fire(v)
	end
end

function LastInput.Get(_)
	return v
end

lastInputTypeChanged(UserInputService:GetLastInputType())
UserInputService.LastInputTypeChanged:Connect(lastInputTypeChanged)
return LastInput