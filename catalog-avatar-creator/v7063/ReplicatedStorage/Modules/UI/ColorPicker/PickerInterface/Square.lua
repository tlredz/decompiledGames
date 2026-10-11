local Square = {}
Square.__index = Square

function Square.new(colorPicker, parentContainer)
	local self = setmetatable({}, Square)
	self.ColorPicker = colorPicker
	self.ParentContainer = parentContainer
	self:Init()
	return self
end

function Square:Init()
	local canvasGroup = Instance.new("CanvasGroup")
	canvasGroup.BackgroundTransparency = 0
	canvasGroup.BackgroundColor3 = Color3.new(1, 1, 1)
	canvasGroup.Size = UDim2.fromScale(1, 1)
	canvasGroup.Parent = self.ParentContainer
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.032, 0)
	uiCorner.Parent = canvasGroup
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
	uiGradient.Parent = canvasGroup
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BackgroundTransparency = 0
	frame.Size = UDim2.fromScale(1, 1)
	frame.Parent = canvasGroup
	local uiGradient2 = Instance.new("UIGradient")
	uiGradient2.Color = ColorSequence.new(Color3.new(0, 0, 0))
	uiGradient2.Rotation = -90
	uiGradient2.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	uiGradient2.Parent = frame
	self.Instance = canvasGroup
	self.Gradient = uiGradient
	self:SetVisible(false)
end

function Square:SetVisible(visible)
	self.Instance.Visible = visible
end

function Square.GetColor(p, p2)
	return p.ColorPicker.Color.Hue, math.clamp(p2.X, 0, 1), (math.clamp(1 - p2.Y, 0, 1))
end

function Square.GetPointerPositionFromColor(_, _, p, p2)
	return UDim2.fromScale(p, 1 - p2)
end

function Square.UpdateVisual(p)
	p.Gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(1, Color3.fromHSV(p.ColorPicker.Color.Hue, 1, 1))
	})
end

return Square