local InputMode = require(script.Parent.Parent:WaitForChild("InputMode"))
local View = require(script.Parent:WaitForChild("View"))
local KeyboardGlyph = require(script.Parent:WaitForChild("KeyboardGlyph"))
local InputHint = {}
InputHint.__index = InputHint

local function refresh(data)
	if data.Destroyed then
		return
	end

	local v = InputMode.get()
	local overrideText = data.OverrideText
	local keyboardText = overrideText or data.BaseText
	local visible = false
	local image = ""
	local name = ""

	if overrideText == nil then
		if v == Enum.PreferredInput.KeyboardAndMouse then
			keyboardText = data.KeyboardText or data.BaseText

			if data.KeyboardKeyCode then
				name = data.KeyboardKeyCode.Name
			end
		elseif v == Enum.PreferredInput.Touch then
			keyboardText = data.TouchText or data.BaseText
		elseif v == Enum.PreferredInput.Gamepad and data.GamepadKeyCode then
			image = InputMode.getGamepadGlyph(data.GamepadKeyCode)

			if image == "" then
				visible = false
			else
				visible = true
			end
		end
	end

	data.Refs.Label.Text = keyboardText
	data.Refs.GamepadGlyph.Image = image
	data.Refs.GamepadGlyph.Visible = visible
	local keyboardGlyph = data.Refs.KeyboardGlyph

	if name ~= "" and not keyboardGlyph then
		keyboardGlyph = KeyboardGlyph.new(data.Refs.Label.Parent, data.Refs.GamepadGlyph.ZIndex)
		data.Refs.KeyboardGlyph = keyboardGlyph
	end

	if keyboardGlyph then
		keyboardGlyph.Text = name
		keyboardGlyph.Visible = name ~= ""
	end

	View.layoutContent(data.Refs)
end

function InputHint.new(refs, baseText: string, data)
	local gamepadKeyCode

	if data then
		gamepadKeyCode = data.GamepadKeyCode
	end

	local keyboardKeyCode

	if data then
		keyboardKeyCode = data.KeyboardKeyCode
	end

	local keyboardText

	if data then
		keyboardText = data.KeyboardText
	end

	local touchText

	if data then
		touchText = data.TouchText
	end

	local object = setmetatable({
		Refs = refs,
		BaseText = baseText,
		OverrideText = nil,
		GamepadKeyCode = gamepadKeyCode,
		KeyboardKeyCode = keyboardKeyCode,
		KeyboardText = keyboardText,
		TouchText = touchText,
		Connection = nil,
		Destroyed = false
	}, InputHint)
	object.Connection = InputMode.Changed:Connect(function()
		refresh(object)
	end)
	refresh(object)
	return object
end

function InputHint:SetBaseText(baseText: string)
	self.BaseText = baseText
	refresh(self)
end

function InputHint:SetOverrideText(overrideText: string?)
	self.OverrideText = overrideText
	refresh(self)
end

function InputHint:SetConfig(data)
	self.GamepadKeyCode = data.GamepadKeyCode
	self.KeyboardKeyCode = data.KeyboardKeyCode
	self.KeyboardText = data.KeyboardText
	self.TouchText = data.TouchText
	refresh(self)
end

function InputHint.Refresh(p)
	refresh(p)
end

function InputHint:Destroy()
	if self.Destroyed then
		return
	end

	self.Destroyed = true
	self.Connection:Disconnect()
end

return InputHint