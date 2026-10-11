local MouseMovement = require(script.Parent:WaitForChild("MouseMovement"))
local Samples = script.Parent:WaitForChild("Samples")
local Slider = {}
Slider.__index = Slider

function Slider.new(colorPicker, title, layoutOrder, maxValue)
	local self = setmetatable({}, Slider)
	self.ColorPicker = colorPicker
	self.LayoutOrder = layoutOrder
	self.Title = title
	self.MaxValue = maxValue
	self:Init()
	return self
end

function Slider:UpdateVisual()
	if self.GetValue then
		local value = self.GetValue()
		local select = self.Instance:WaitForChild("Slider"):WaitForChild("Select")
		select.Position = UDim2.fromScale(value, 0.5)
		local textBox = self.Instance:WaitForChild("Input"):WaitForChild("TextBox")
		textBox.Text = math.round(value * self.MaxValue)
	end

	if self.OnValueChanged then
		self.OnValueChanged()
	end
end

function Slider:SetVisible(visible)
	if visible then
		self:UpdateVisual()
	end

	self.Instance.Visible = visible
end

function Slider.GetVisible(p)
	return p.Instance.Visible
end

function Slider:Create()
	local clone = Samples:WaitForChild("SliderSample"):Clone()
	clone.Parent = self.ColorPicker.Instance:WaitForChild("Sliders")
	clone.Name = tostring(self.LayoutOrder)
	return clone
end

function Slider:Init()
	self.Instance = self:Create()
	local slider = self.Instance:WaitForChild("Slider")
	self._mouseMovement = MouseMovement.new(function()
		local v = math.clamp(
			(self.ColorPicker:GetMousePos().X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X,
			0,
			1
		)

		if self.OnManualChange then
			self.OnManualChange(v)
			self.ColorPicker:_updateColorVisuals()
			self.ColorPicker:_fireColorChanged()
		end
	end)
	slider:WaitForChild("Button").MouseButton1Down:Connect(function()
		self._mouseMovement:Connect()
	end)
	local textBox = self.Instance:WaitForChild("Input"):WaitForChild("TextBox")
	textBox.FocusLost:Connect(function()
		local v = math.clamp((tonumber(textBox.Text) or 0) / self.MaxValue, 0, 1)

		if self.OnManualChange then
			self.OnManualChange(v)
			self.ColorPicker:_updateColorVisuals()
			self.ColorPicker:_fireColorChanged()
		end
	end)
end

function Slider:Destroy()
	self._mouseMovement:Destroy()

	if self.Instance then
		self.Instance:Destroy()
	end
end

return Slider