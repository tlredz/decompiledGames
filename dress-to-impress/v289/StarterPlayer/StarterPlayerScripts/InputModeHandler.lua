local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local LastInput = require(game.ReplicatedStorage.LocalModules.LastInput)
local KeyImages = require(game.ReplicatedStorage.LocalModules.KeyImages)
game.Players.LocalPlayer:WaitForChild("PlayerGui")
UserInputService.InputBegan:Connect(function(input, _)
	if input.KeyCode == Enum.KeyCode.ButtonB then
		game.GuiService.SelectedObject = nil
	end
end)
local v = nil

local function processIconForImageLabel(guiObject, p)
	local keyCode = guiObject:GetAttribute("KeyCode")

	if keyCode then
		local stringForKeyCode = UserInputService:GetStringForKeyCode(keyCode)
		local v2 = p == "GamepadLabel" and "Gamepad" or "Dark"
		local image = KeyImages[v2][stringForKeyCode] or KeyImages[v2][Enum.KeyCode[keyCode]]

		if image then
			guiObject.Image = image
		else
			warn(
				"missing icon for:",
				guiObject:GetFullName(),
				"// key code name:",
				stringForKeyCode,
				"attribute:",
				keyCode
			)
		end
	elseif guiObject:IsA("ImageLabel") or guiObject:IsA("ImageButton") then
		warn("Missing KeyCode attribute:", guiObject:GetFullName())
	end
end

local function reflectLastInput()
	local v2 = LastInput:Get()

	if v then
		for _, v3 in CollectionService:GetTagged(v .. "Label") do
			v3.Visible = false
		end
	end

	if v2 then
		local v3 = v2 .. "Label"

		for _, v4 in CollectionService:GetTagged(v3) do
			processIconForImageLabel(v4, v3)
			v4.Visible = true
		end
	end

	v = v2
end

reflectLastInput()
LastInput.Changed:Connect(reflectLastInput)
local v2 = { "MouseKeyboardLabel", "TouchLabel", "GamepadLabel" }

local function instanceAdded(instance)
	local v3 = nil

	for _, tag in v2 do
		if instance:HasTag(tag) then
			v3 = tag
		end
	end

	if not v3 then
		return
	end

	local visible = string.match(v3, v)
	instance.Visible = visible

	if visible then
		processIconForImageLabel(instance, v3)
	end
end

CollectionService:GetInstanceAddedSignal("MouseKeyboardLabel"):Connect(instanceAdded)
CollectionService:GetInstanceAddedSignal("TouchLabel"):Connect(instanceAdded)
CollectionService:GetInstanceAddedSignal("GamepadLabel"):Connect(instanceAdded)