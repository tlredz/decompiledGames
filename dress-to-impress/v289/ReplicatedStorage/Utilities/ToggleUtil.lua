local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local LocalModules = ReplicatedStorage.LocalModules
local Janitor = require(Packages.Janitor)
local Spring = require(LocalModules.Spring)
local ButtonHandler = require(LocalModules.ButtonHandler)
local ToggleTemplate = ReplicatedStorage.Assets.UI.Templates.ToggleTemplate
local ToggleUtil = {}
ToggleUtil.__index = ToggleUtil

function ToggleUtil:GetValue()
	return self.Value
end

function ToggleUtil:SetValue(flag: boolean, flag2: boolean)
	self.Value = flag
	Spring.target(self.Toggle.Handle, 1, 2.5, {
		Position = UDim2.fromScale(self.Value and 0.855 or 0.145, 0.5)
	})
	Spring.target(self.Toggle, 1, 2.5, {
		BackgroundColor3 = self.Value and Color3.fromRGB(255, 143, 219) or Color3.fromRGB(131, 131, 131)
	})
	local success, result = pcall(self.Callback, self.Value, flag2)

	if not success then
		warn("[⚠️ ToggleUtil]: Error in toggle callback: " .. result)
	end
end

function ToggleUtil.Destroy(p)
	p.Janitor:Cleanup()
end

function ToggleUtil.new(data)
	local object = setmetatable({}, ToggleUtil)
	object.Janitor = Janitor.new()
	object.Toggle = ToggleTemplate:Clone()
	object.Janitor:Add(object.Toggle)

	if data.size then
		object.Toggle.Size = data.size
	end

	if data.position then
		object.Toggle.Position = data.position
	end

	object.Value = data.startValue
	object.Callback = data.onChanged
	object:SetValue(object.Value, false)
	object.Janitor:Add(object.Toggle.Activated:Connect(function()
		object:SetValue(not object:GetValue(), true)
	end), "Disconnect")
	ButtonHandler(object.Toggle)
	return object
end

return ToggleUtil