local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
	ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
	ColorSequenceKeypoint.new(1 / 3, Color3.fromRGB(0, 255, 0)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
	ColorSequenceKeypoint.new(2 / 3, Color3.fromRGB(0, 0, 255)),
	ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
})
local BuiltinSliders = {}

function BuiltinSliders.Hue(object)
	local slider = object:_createSlider("Hue", 1, 360)
	local gradient = slider.Instance:WaitForChild("Slider"):WaitForChild("Gradient")
	gradient.Color = colorSequence

	function slider.OnManualChange(hue)
		object.Color.Hue = hue
	end

	function slider.GetValue()
		return object.Color.Hue or 0
	end

	slider:UpdateVisual()
	return slider
end

function BuiltinSliders.Saturation(object)
	local slider = object:_createSlider("Saturation", 2, 100)

	function slider.OnManualChange(saturation)
		object.Color.Saturation = saturation
	end

	function slider.GetValue()
		return object.Color.Saturation or 0
	end

	function slider.OnValueChanged()
		local hue = object.Color.Hue
		local _saturation = object.Color.Saturation
		local value = object.Color.Value
		local gradient = slider.Instance:WaitForChild("Slider"):WaitForChild("Gradient")
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV(hue, 1, value))
		})
	end

	slider:UpdateVisual()
	return slider
end

function BuiltinSliders.Value(object)
	local slider = object:_createSlider("Value", 3, 100)

	function slider.OnManualChange(p)
		object.Color.Value = p
	end

	function slider.GetValue()
		return object.Color.Value or 0
	end

	function slider.OnValueChanged()
		local hsv, v, _ = object:GetHSV()
		local gradient = slider.Instance:WaitForChild("Slider"):WaitForChild("Gradient")
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV(hsv, v, 1))
		})
	end

	slider:UpdateVisual()
	return slider
end

function BuiltinSliders.Red(object)
	local slider = object:_createSlider("Red", 1, 255)

	function slider.OnManualChange(p)
		local color = object:GetColor()
		local g = color.G
		local b = color.B
		local color2 = object.Color
		local color3 = object.Color
		local color4 = object.Color
		local hsv, saturation, v = Color3.new(p, g, b):ToHSV()
		color2.Hue = hsv
		color3.Saturation = saturation
		color4.Value = v
	end

	function slider.GetValue()
		return object:GetColor().R or 0
	end

	function slider.OnValueChanged()
		local color = object:GetColor()
		local g = color.G
		local b = color.B
		local gradient = slider.Instance:WaitForChild("Slider"):WaitForChild("Gradient")
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(0, g, b)),
			ColorSequenceKeypoint.new(1, Color3.new(1, g, b))
		})
	end

	slider:UpdateVisual()
	return slider
end

function BuiltinSliders.Green(object)
	local slider = object:_createSlider("Green", 2, 255)

	function slider.OnManualChange(p)
		local color = object:GetColor()
		local r = color.R
		local b = color.B
		local color2 = object.Color
		local color3 = object.Color
		local color4 = object.Color
		local hsv, saturation, v = Color3.new(r, p, b):ToHSV()
		color2.Hue = hsv
		color3.Saturation = saturation
		color4.Value = v
	end

	function slider.GetValue()
		return object:GetColor().G or 0
	end

	function slider.OnValueChanged()
		local color = object:GetColor()
		local r = color.R
		local b = color.B
		local gradient = slider.Instance:WaitForChild("Slider"):WaitForChild("Gradient")
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(r, 0, b)),
			ColorSequenceKeypoint.new(1, Color3.new(r, 1, b))
		})
	end

	slider:UpdateVisual()
	return slider
end

function BuiltinSliders.Blue(object)
	local slider = object:_createSlider("Blue", 3, 255)

	function slider.OnManualChange(p)
		local color = object:GetColor()
		local r = color.R
		local g = color.G
		local color2 = object.Color
		local color3 = object.Color
		local color4 = object.Color
		local hsv, saturation, v = Color3.new(r, g, p):ToHSV()
		color2.Hue = hsv
		color3.Saturation = saturation
		color4.Value = v
	end

	function slider.GetValue()
		return object:GetColor().B or 0
	end

	function slider.OnValueChanged()
		local color = object:GetColor()
		local r = color.R
		local g = color.G
		local gradient = slider.Instance:WaitForChild("Slider"):WaitForChild("Gradient")
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(r, g, 0)),
			ColorSequenceKeypoint.new(1, Color3.new(r, g, 1))
		})
	end

	slider:UpdateVisual()
	return slider
end

function BuiltinSliders.Transparency(object)
	local slider = object:_createSlider("Transparency", 4, 100)
	local gradient = slider.Instance:WaitForChild("Slider"):WaitForChild("Gradient")
	gradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = UDim2.fromScale(0.77, 1)
	imageLabel.Image = "rbxassetid://111137375763311"
	imageLabel.ImageTransparency = 0.5
	imageLabel.ScaleType = Enum.ScaleType.Tile
	imageLabel.TileSize = UDim2.fromScale(0.08, 1)
	imageLabel.ZIndex = -1
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.4, 0)
	uiCorner.Parent = imageLabel
	imageLabel.Parent = slider.Instance

	function slider.OnManualChange(transparency)
		object.Color.Transparency = transparency
	end

	function slider.GetValue()
		return object.Color.Transparency or 0
	end

	function slider.OnValueChanged()
		gradient.Color = ColorSequence.new(object:GetColor())
	end

	return slider
end

return BuiltinSliders