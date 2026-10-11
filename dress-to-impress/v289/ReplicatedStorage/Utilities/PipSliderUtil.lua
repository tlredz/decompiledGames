local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
require(Packages.Signal)
local Janitor = require(Packages.Janitor)
local LocalModules = ReplicatedStorage.LocalModules
local PipBarTemplate = ReplicatedStorage.Assets.UI.Templates.Editor.PipBarTemplate
local ButtonHandler = require(LocalModules.ButtonHandler)
local PipSliderUtil = {}
PipSliderUtil.__index = PipSliderUtil

local function roundToIncrement(p, increment) -- 1 equivalent call inferred from this helper
	return math.ceil(p / increment) * increment
end

local function valueToPercent(value: number, min: number, max: number) -- 1 equivalent call inferred from this helper
	return (math.clamp((math.clamp(value, min, max) - min) / (max - min), 0, 1))
end

function PipSliderUtil:GetRawValue()
	return self.Min + (self.Max - self.Min) * self:GetScale()
end

function PipSliderUtil:GetValue()
	return self.DisplayValue
end

function PipSliderUtil:GetScale()
	return self.Slider.Slider.Handle.Position.X.Scale
end

function PipSliderUtil:SetScale(value: number, flag: boolean)
	local v = math.clamp(value, 0, 1)
	local displayValue = math.clamp(
		math.floor(roundToIncrement(self.Min + (self.Max - self.Min) * v, self.Increment) * self.Decimals + 0.5) / self.Decimals, -- inferred equivalent call
		self.Min,
		self.Max
	)
	self.DisplayValue = displayValue
	self:SetBarLength((math.round((displayValue - self.Min) / self.Increment)))
	local success, result = pcall(self.Callback, self.DisplayValue, flag)

	if not success then
		warn("[⚠️ SliderUtil]: Error in slider callback: " .. result)
	end
end

function PipSliderUtil:SetBarLength(p: number)
	for i = 1, p do
		self.Pips[i].UIGradient.Enabled = true
		self.Pips[i].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	end

	if #self.Pips <= p then
		return
	end

	for i = p + 1, #self.Pips do
		self.Pips[i].UIGradient.Enabled = false
		self.Pips[i].BackgroundColor3 = Color3.fromRGB(158, 38, 125)
	end
end

function PipSliderUtil:BuildBars(p)
	local v = (self.Max - self.Min) / p.increment
	local barTemplate = self.Slider.Slider.CanvasGroup.BarTemplate
	self.Pips = {}

	for i = 1, v do
		local clone = barTemplate:Clone()
		clone.Name = i
		clone.Visible = true
		clone.Parent = barTemplate.Parent
		table.insert(self.Pips, clone)
	end
end

function PipSliderUtil:SetValue(value: number, flag: boolean)
	self:SetScale(valueToPercent(value, self.Min, self.Max), flag) -- inferred equivalent call
end

function PipSliderUtil.Destroy(p)
	p.Janitor:Cleanup()
end

function PipSliderUtil.new(data)
	local object = setmetatable({}, PipSliderUtil)
	object.Janitor = Janitor.new()
	object.Slider = PipBarTemplate:Clone()
	object.Janitor:Add(object.Slider)
	object.UIGradient = object.Slider.Slider.SliderFill.UIGradient
	object.Decimals = math.pow(10, data.decimals or 1)
	object.Increment = data.increment or 1
	object.Min = not data.range and 0 or data.range.Min or 0
	object.Max = not data.range and 1 or data.range.Max or 1
	object.Value = data.startValue
	object.Callback = data.onChanged
	object:BuildBars(data)
	object:SetValue(object.Value, false)
	local fakeButton = object.Slider.Slider.FakeButton
	fakeButton.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local x = input.Position.X
			local x2 = fakeButton.AbsolutePosition.X
			local x3 = fakeButton.AbsoluteSize.X
			local v = (x - x2) / x3
			print("Relative X Scale:", v)
			object:SetScale(v, true)
		end
	end)
	ButtonHandler(object.Slider.Minus, function()
		print(object:GetValue(), object.Increment)
		object:SetValue(math.clamp(object:GetValue() - object.Increment, object.Min, object.Max), true)
	end)
	ButtonHandler(object.Slider.Plus, function()
		object:SetValue(math.clamp(object:GetValue() + object.Increment, object.Min, object.Max), true)
	end)
	return object
end

return PipSliderUtil