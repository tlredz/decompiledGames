return function(parent, value)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "EggOutline"
	imageLabel.BackgroundTransparency = 1
	local color = Color3.new(0, 0, 0)
	imageLabel.Image = value or ""
	imageLabel.ImageColor3 = color
	local udim = UDim2.fromScale(1, 1)
	local udim2 = UDim2.fromScale(0, 0)
	imageLabel.Size = udim
	imageLabel.Position = udim2
	local fit = Enum.ScaleType.Fit
	local zIndex = parent.ZIndex + 1
	imageLabel.ScaleType = fit
	imageLabel.ZIndex = zIndex
	imageLabel.Active = false
	imageLabel.Interactable = false
	imageLabel.Selectable = false
	imageLabel.ImageTransparency = parent.ImageTransparency
	imageLabel.Parent = parent
	local imageTransparencyChangedConnection = parent:GetPropertyChangedSignal("ImageTransparency"):Connect(function()
		imageLabel.ImageTransparency = parent.ImageTransparency
	end)
	imageLabel.Destroying:Once(function()
		imageTransparencyChangedConnection:Disconnect()
	end)
	return imageLabel
end