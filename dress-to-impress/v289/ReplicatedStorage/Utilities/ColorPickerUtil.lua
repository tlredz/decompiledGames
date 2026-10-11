local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Signal = require(Packages.Signal)
local Janitor = require(Packages.Janitor)
local ColorPickerTemplate = ReplicatedStorage.Assets.UI.Templates.Editor.ColorPickerTemplate
local ColorPickerUtil = {}
ColorPickerUtil.__index = ColorPickerUtil

function ColorPickerUtil.GetValue(p)
	return p.DisplayValue
end

function ColorPickerUtil:SetValue(p, flag: boolean)
	self.DisplayValue = p

	if typeof(p) == "Color3" then
		self.Button.BackgroundTransparency = 0
		self.Button.ImageTransparency = 1
		self.Button.BackgroundColor3 = p
	else
		self.Button.BackgroundTransparency = 1
		self.Button.ImageTransparency = 0
		self.Button.Image = p
	end

	if flag then
		local success, result = pcall(self.Callback, self.DisplayValue, flag)

		if not success then
			warn("[⚠️ ColorPickerUtil]: Error in olorPicker callback: " .. result)
		end
	end
end

function ColorPickerUtil.Destroy(p)
	p.Janitor:Cleanup()
end

function ColorPickerUtil.new(data)
	local object = setmetatable({}, ColorPickerUtil)
	object.Janitor = Janitor.new()
	object.Changed = Signal.new()
	object.Janitor:Add(object.Changed)
	object.Frame = ColorPickerTemplate:Clone()
	object.Janitor:Add(object.Frame)
	object.Button = object.Frame.ImageButton
	object.Callback = data.onChanged
	object.AllowFabrics = data.AllowFabrics
	object.Value = data.Default
	return object
end

return ColorPickerUtil