local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
require(Packages.Signal)
local Janitor = require(Packages.Janitor)
local EditorSliderTemplate = ReplicatedStorage.Assets.UI.Templates.EditorSliderTemplate
local SliderUtil = {}
SliderUtil.__index = SliderUtil

local function roundToIncrement(p, increment) -- 1 equivalent call inferred from this helper
	return math.round(p / increment) * increment
end

local function valueToPercent(value: number, min: number, max: number) -- 1 equivalent call inferred from this helper
	return (math.clamp((math.clamp(value, min, max) - min) / (max - min), 0, 1))
end

function SliderUtil:GetRawValue()
	return self.Min + (self.Max - self.Min) * self:GetScale()
end

function SliderUtil.GetValue(p)
	return p.DisplayValue
end

function SliderUtil:GetScale()
	return self.Slider.Handle.Position.X.Scale
end

function SliderUtil:SetScale(value: number, flag: boolean)
	local v = math.clamp(value, 0, 1)
	self.Slider.Handle.Position = UDim2.fromScale(v, 0.5)
	self.Slider.Background.Size = UDim2.fromScale(v, 1)
	local displayValue = math.floor(self:GetRawValue() * self.Decimals + 0.5) / self.Decimals

	if self.Increment then
		displayValue = roundToIncrement(displayValue, self.Increment) -- inferred equivalent call
	end

	self.DisplayValue = displayValue
	local success, result = pcall(self.Callback, self.DisplayValue, flag)

	if not success then
		warn("[⚠️ SliderUtil]: Error in slider callback: " .. result)
	end
end

function SliderUtil:SetValue(value: number, flag: boolean)
	self:SetScale(valueToPercent(value, self.Min, self.Max), flag) -- inferred equivalent call
end

function SliderUtil:Destroy()
	self.Janitor:Cleanup()
end

function SliderUtil.new(data)
	local object = setmetatable({}, SliderUtil)
	object.Janitor = Janitor.new()
	object.Slider = EditorSliderTemplate:Clone()
	object.Janitor:Add(object.Slider)
	object.Slider.Dragger:Destroy()
	object.Slider.Handle.Visible = true
	object.Decimals = math.pow(10, data.decimals or 1)

	if data.size then
		object.Slider.Size = data.size
	end

	if data.position then
		object.Slider.Position = data.position
	end

	object.Increment = data.increment
	object.Min = not data.range and 0 or data.range.Min or 0
	object.Max = not data.range and 1 or data.range.Max or 1
	object.Value = data.startValue
	object.Callback = data.onChanged
	object:SetValue(object.Value, false)
	object.Janitor:Add(object.Slider.Handle.UIDragDetector.DragContinue:Connect(function()
		object:SetValue(object:GetRawValue(), true)
	end), "Disconnect")
	return object
end

return SliderUtil