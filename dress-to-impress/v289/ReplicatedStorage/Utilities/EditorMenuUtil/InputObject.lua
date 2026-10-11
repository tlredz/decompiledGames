local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Packages.Signal)
local SliderUtil = require(ReplicatedStorage.Utilities.SliderUtil)
local ColorPickerUtil = require(ReplicatedStorage.Utilities.ColorPickerUtil)
local ToggleUtil = require(ReplicatedStorage.Utilities.ToggleUtil)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local inputTemplate = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI"):WaitForChild("Templates"):WaitForChild("Editor"):WaitForChild("InputTemplate")
local InputObject = {}
InputObject.__index = InputObject

function InputObject:_setupToggle(p)
	self.InputTool = ToggleUtil.new({
		onChanged = function(flag: boolean, flag2: boolean)
			if flag2 then
				self.Changed:Fire(flag)
			end
		end,
		startValue = p.Default
	})
	self.Janitor:Add(self.InputTool.Toggle)
	self.Frame.InputFrame:Destroy()
	self.InputTool.Toggle.Parent = self.Frame
end

function InputObject:_setupColorPicker(p)
	self.InputTool = ColorPickerUtil.new({
		onChanged = function(p2, flag: boolean)
			if flag then
				self.Changed:Fire(p2)
			end
		end,
		Default = p.Default,
		AllowFabrics = p.AllowFabrics
	})
	self.Janitor:Add(self.InputTool.Frame)
	self.Frame.InputFrame:Destroy()
	self.RequestColorMenu = Signal.new()
	self.Janitor:Add(self.RequestColorMenu)
	self.InputTool.Button.Activated:Connect(function()
		self.RequestColorMenu:Fire(self.InputTool.Button)
	end)
	self.InputTool.Frame.Parent = self.Frame
end

function InputObject:_setupSlider(data)
	self.InputTool = SliderUtil.new({
		onChanged = function(text: number, flag: boolean)
			self.Frame.InputFrame.Input.Text = text

			if flag then
				self.Changed:Fire(text)
			end
		end,
		startValue = data.Default,
		range = data.Range,
		decimals = data.Decimals,
		increment = data.Increment
	})
	self.InputTool.Slider.Parent = self.Frame
	self.Janitor:Add(self.InputTool.Slider)
	self.Frame.InputFrame.Input.FocusLost:Connect(function()
		local v = math.clamp(
			tonumber(self.Frame.InputFrame.Input.Text) or self.InputTool:GetValue(),
			data.Range.Min,
			data.Range.Max
		)
		self.Frame.InputFrame.Input.Text = string.format("%.2f", v)
		self.InputTool:SetValue(v, true)
	end)
end

function InputObject:GetValue()
	return self.InputTool and self.InputTool:GetValue() or self.Default
end

function InputObject:SetValue(p, p2)
	self.InputTool:SetValue(p, p2)
end

function InputObject:ResetValue(flag: boolean)
	if self.InputTool then
		self.InputTool:SetValue(self.Default, flag)
	end
end

function InputObject:SetDefault(default, flag: boolean, flag2: boolean)
	self.Default = default

	if flag then
		self:ResetValue(flag2)
	end
end

function InputObject.SetName(p, text: string)
	p.Frame.Label.Text = text
end

function InputObject:Destroy()
	self.Janitor:Destroy()
end

function InputObject.new(p)
	local object = setmetatable({}, InputObject)
	object.Type = p.Type
	object.Default = p.Default
	object.Janitor = Janitor.new()
	object.Frame = inputTemplate:Clone()
	object.Janitor:Add(object.Frame)
	object.Changed = Signal.new()
	object.Janitor:Add(object.Changed)
	local kind = p.Type

	if kind == "Slider" then
		object:_setupSlider(p)
	elseif kind == "ColorPicker" then
		object:_setupColorPicker(p)
	elseif kind == "Toggle" then
		object:_setupToggle(p)
	end

	object.Janitor:Add(object.Frame.Reset.Activated:Connect(function()
		object:ResetValue(true)
	end), "Disconnect")
	return object
end

return InputObject