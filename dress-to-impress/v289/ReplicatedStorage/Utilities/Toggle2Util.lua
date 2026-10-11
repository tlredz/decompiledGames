local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local LocalModules = ReplicatedStorage.LocalModules
local Janitor = require(Packages.Janitor)
local Spring = require(LocalModules.Spring)
local ButtonHandler = require(LocalModules.ButtonHandler)
local Toggle2Template = ReplicatedStorage.Assets.UI.Templates.Editor.Toggle2Template
local Toggle2Util = {}
Toggle2Util.__index = Toggle2Util

function Toggle2Util:GetValue()
	return self.Value
end

function Toggle2Util:SetValue(flag: boolean, flag2: boolean)
	self.Value = flag
	Spring.target(self.Toggle.Background.Handle, 1, 3.25, {
		Position = UDim2.fromScale(self.Value and 0.595 or 0.023, 0.063)
	})
	Spring.target(self.Toggle.Background, 1, 3.1, {
		ImageColor3 = self.Value and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(173, 173, 173)
	})
	local success, result = pcall(self.Callback, self.Value, flag2)

	if not success then
		warn("[⚠️ Toggle2Util]: Error in toggle callback: " .. result)
	end
end

function Toggle2Util.Destroy(p)
	p.Janitor:Cleanup()
end

function Toggle2Util.new(p)
	local object = setmetatable({}, Toggle2Util)
	object.Janitor = Janitor.new()
	object.Toggle = Toggle2Template:Clone()
	object.Janitor:Add(object.Toggle)
	object.Value = p.startValue
	object.Callback = p.onChanged
	object:SetValue(object.Value, false)
	object.Janitor:Add(object.Toggle.Background.Activated:Connect(function()
		object:SetValue(not object:GetValue(), true)
	end), "Disconnect")
	ButtonHandler(object.Toggle.Background)
	return object
end

return Toggle2Util