local Circle = {}
Circle.__index = Circle

local function toPolar(data) -- 1 equivalent call inferred from this helper
	return math.atan2(data.Y, data.X), data.Magnitude
end

function Circle.new(colorPicker, parentContainer)
	local self = setmetatable({}, Circle)
	self.ColorPicker = colorPicker
	self.ParentContainer = parentContainer
	self:Init()
	return self
end

function Circle:Init()
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxassetid://91671058647239"
	imageLabel.Parent = self.ParentContainer
	self.Instance = imageLabel
	self:SetVisible(false)
end

function Circle:SetVisible(visible)
	self.Instance.Visible = visible
end

function Circle.GetColor(p, p2)
	local polar, v = toPolar(Vector2.new(0.5, 0.5) - p2) -- inferred equivalent call
	return
		math.clamp((polar + 3.141592653589793) / 6.283185307179586, 0, 1),
		math.clamp(v * 2, 0, 1),
		p.ColorPicker.Color.Value
end

function Circle.GetPointerPositionFromColor(_, p, p2, _)
	local v = p * 3.141592653589793 * 2
	return UDim2.fromScale(0.5 + math.cos(v) / 2 * p2, 0.5 + math.sin(v) / 2 * p2)
end

return Circle