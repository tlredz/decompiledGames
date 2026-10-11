local Triangle = {}
Triangle.__index = Triangle

local function heightToTriangleHeight(y) -- 1 equivalent call inferred from this helper
	return y / 0.8660254037844386 - 0.0669872981077807
end

local v = { Vector2.new(0.5, 0), Vector2.new(0, 1), (Vector2.new(1, 1)) }

function Triangle.new(colorPicker, parentContainer)
	local self = setmetatable({}, Triangle)
	self.ColorPicker = colorPicker
	self.ParentContainer = parentContainer
	self:Init()
	return self
end

function Triangle:Init()
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)
	frame.Parent = self.ParentContainer
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.Image = "rbxassetid://119614645478849"
	imageLabel.ImageColor3 = Color3.new(1, 0, 0)
	imageLabel.ZIndex = 1
	imageLabel.Parent = frame
	local imageLabel2 = Instance.new("ImageLabel")
	imageLabel2.BackgroundTransparency = 1
	imageLabel2.Size = UDim2.fromScale(1, 1)
	imageLabel2.Image = "rbxassetid://114393129271758"
	imageLabel2.ImageColor3 = Color3.new(1, 1, 1)
	imageLabel2.ZIndex = 2
	imageLabel2.Parent = frame
	local imageLabel3 = Instance.new("ImageLabel")
	imageLabel3.BackgroundTransparency = 1
	imageLabel3.Size = UDim2.fromScale(1, 1)
	imageLabel3.Image = "rbxassetid://90395096352510"
	imageLabel3.ImageColor3 = Color3.new(1, 1, 1)
	imageLabel3.ZIndex = 3
	imageLabel3.Parent = frame
	self.Instance = frame
	self.ColorImage = imageLabel
	self:SetVisible(false)
end

function Triangle:SetVisible(visible)
	self.Instance.Visible = visible
end

function Triangle.GetColor(p, p2)
	local x = p2.X
	local v2 = math.clamp(heightToTriangleHeight(p2.Y), 0, 1) -- inferred equivalent call
	local v3 = math.clamp(x, 0.5 - v2 / 2, v2 / 2 + 0.5)
	local v4 = v[1]
	local v5 = v[2]
	local v6 = v[3]
	local v7 = ((v5.Y - v6.Y) * (v3 - v6.X) + (v6.X - v5.X) * (v2 - v6.Y)) / ((v5.Y - v6.Y) * (v4.X - v6.X) + (v6.X - v5.X) * (v4.Y - v6.Y))
	local v8 = ((v6.Y - v4.Y) * (v3 - v6.X) + (v4.X - v6.X) * (v2 - v6.Y)) / ((v5.Y - v6.Y) * (v4.X - v6.X) + (v6.X - v5.X) * (v4.Y - v6.Y))
	local v9 = 1 - v7 - v8
	local v10 = math.clamp(v7, 0, 1)
	local v11 = math.clamp(v8, 0, 1)
	local v12 = math.clamp(v9, 0, 1)
	local color = Color3.fromHSV(p.ColorPicker.Color.Hue, 1, 1)
	local _, v13, v14 = Color3.new(
		v10 * color.R + v11 * 0 + v12 * 1,
		v10 * color.G + v11 * 0 + v12 * 1,
		v10 * color.B + v11 * 0 + v12 * 1
	):ToHSV()
	return p.ColorPicker.Color.Hue, v13, v14
end

function Triangle.GetPointerPositionFromColor(_, _, p, p2)
	local lerped = Vector2.new(0.5, 0):Lerp(Vector2.new(1, 1), 1 - p):Lerp(Vector2.new(0, 1), 1 - p2)
	return UDim2.fromScale(lerped.X, 0.0669872981077807 + lerped.Y * 0.8660254037844386)
end

function Triangle.UpdateVisual(p)
	p.ColorImage.ImageColor3 = Color3.fromHSV(p.ColorPicker.Color.Hue, 1, 1)
end

return Triangle