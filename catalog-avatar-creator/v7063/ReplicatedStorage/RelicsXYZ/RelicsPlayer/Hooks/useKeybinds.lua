local parent = script.Parent
local useTagged = require(parent.useTagged)
local useAttribute = require(parent.useAttribute)

local function useKeyCode(p, p2: string, p3) -- 3 equivalent calls inferred from this helper
	return useAttribute(p, p2, function(keyCode)
		if typeof(keyCode) == "EnumItem" then
			if keyCode:IsA("KeyCode") then
				return keyCode
			end
		else
			local v = typeof(keyCode) == "string" and Enum.KeyCode:FromName(keyCode)

			if v then
				return v
			end
		end

		return p3 or Enum.KeyCode.Unknown
	end)
end

local function useKeybinds()
	local v = useTagged("RelicsKeybinds")[1]
	local minimize = useKeyCode(v, "Minimize", Enum.KeyCode.N) -- inferred equivalent call
	local equipWheel = useKeyCode(v, "EquipWheel", Enum.KeyCode.R) -- inferred equivalent call
	return {
		Minimize = minimize,
		EquipWheel = equipWheel,
		TogglePlayer = useKeyCode(v, "TogglePlayer", Enum.KeyCode.M) -- inferred equivalent call
	}
end

return useKeybinds