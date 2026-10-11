local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Packages.Signal)
local PipSliderUtil = require(ReplicatedStorage.Utilities.PipSliderUtil)
local Toggle2Util = require(ReplicatedStorage.Utilities.Toggle2Util)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local panelInputTemplate = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI"):WaitForChild("Templates"):WaitForChild("Editor"):WaitForChild("PanelInputTemplate")
local InputObject2 = {}
InputObject2.__index = InputObject2

function InputObject2:_setupToggle(p)
	self.InputTool = Toggle2Util.new({
		onChanged = function(flag: boolean, flag2: boolean)
			if flag2 then
				self.Changed:Fire(flag)
			end
		end,
		startValue = p.Default
	})
	self.Janitor:Add(self.InputTool.Toggle)
	self.Frame.Size = UDim2.fromScale(0.984, 0.08)
	self.InputTool.Toggle.Parent = self.Frame
end

function InputObject2:_setupSlider(data)
	self.InputTool = PipSliderUtil.new({
		onChanged = function(text: number, flag: boolean)
			if not self.InputTool then
				warn("no tool")
				return
			end

			self.InputTool.Slider.Number.TextBox.Text = text

			if flag then
				self.Changed:Fire(text)
			end
		end,
		startValue = data.Default,
		range = data.Range,
		decimals = data.Decimals,
		increment = data.Increment or 1
	})
	self.InputTool.Slider.Parent = self.Frame
	self.Janitor:Add(self.InputTool.Slider)
	self.InputTool.Slider.Number.TextBox.FocusLost:Connect(function()
		local v = math.clamp(
			tonumber(self.InputTool.Slider.Number.TextBox.Text) or self.InputTool:GetValue(),
			data.Range.Min,
			data.Range.Max
		)
		self.InputTool.Slider.Number.TextBox.Text = string.format("%.2f", v)
		self.InputTool:SetValue(v, true)
	end)
end

function InputObject2:GetValue()
	return self.InputTool and self.InputTool:GetValue() or self.Default
end

function InputObject2:SetValue(p, p2)
	self.InputTool:SetValue(p, p2)
end

function InputObject2:ResetValue(flag: boolean)
	if self.InputTool then
		self.InputTool:SetValue(self.Default, flag)
	end
end

function InputObject2:SetDefault(default, flag: boolean, flag2: boolean)
	self.Default = default

	if flag then
		self:ResetValue(flag2)
	end
end

function InputObject2.SetName(p, text: string)
	local text2 = p.Frame:FindFirstChild("Text", true)

	if text2 then
		text2.Text = text
	else
		print("no label in ", p.Frame)
	end
end

function InputObject2:Destroy()
	self.Janitor:Destroy()
end

function InputObject2.new(p)
	local object = setmetatable({}, InputObject2)
	object.Type = p.Type
	object.Default = p.Default
	object.Janitor = Janitor.new()
	object.Frame = panelInputTemplate:Clone()
	object.Janitor:Add(object.Frame)
	object.Changed = Signal.new()
	object.Janitor:Add(object.Changed)
	local kind = p.Type

	if kind == "PipSlider" then
		object:_setupSlider(p)
		return object
	end

	if kind == "Toggle" then
		object:_setupToggle(p)
	end

	return object
end

return InputObject2