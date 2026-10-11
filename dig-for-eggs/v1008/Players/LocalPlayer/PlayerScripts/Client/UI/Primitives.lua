local Primitives = {
	inert = function(p)
		p.Active = false
		p.Interactable = false
		p.Selectable = false
		p.BorderSizePixel = 0
	end,
	corner = function(parent, p: number)
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(p, 0)
		uiCorner.Parent = parent
		return uiCorner
	end,
	stroke = function(parent, color: Color3, thickness: number, transparency: number, p)
		local uiStroke = Instance.new("UIStroke")
		uiStroke.ApplyStrokeMode = p or Enum.ApplyStrokeMode.Contextual
		uiStroke.Color = color
		uiStroke.LineJoinMode = Enum.LineJoinMode.Round
		uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		uiStroke.Thickness = thickness
		uiStroke.Transparency = transparency
		uiStroke.Parent = parent
		return uiStroke
	end
}

function Primitives.fullFrame(name: string, parent, zIndex: number)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundTransparency = 1
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(1, 1)
	frame.ZIndex = zIndex
	Primitives.inert(frame)
	frame.Parent = parent
	return frame
end

function Primitives.fullImage(name: string, parent, zIndex: number)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = name
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.BackgroundTransparency = 1
	imageLabel.ImageColor3 = Color3.new(1, 1, 1)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.ScaleType = Enum.ScaleType.Stretch
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.ZIndex = zIndex
	Primitives.inert(imageLabel)
	imageLabel.Parent = parent
	return imageLabel
end

return Primitives