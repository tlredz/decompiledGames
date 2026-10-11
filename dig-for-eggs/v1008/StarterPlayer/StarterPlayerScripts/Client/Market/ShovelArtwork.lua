local ShovelAssets = require(script.Parent.ShovelAssets)
return {
	create = function(parent, p)
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Name = "ShovelArtwork"
		imageLabel.BackgroundTransparency = 1
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		local udim = UDim2.fromScale(0.5, 0.465)
		local udim2 = UDim2.fromScale(0.94, 0.58)
		imageLabel.Position = udim
		imageLabel.Size = udim2
		local shovelAsset = ShovelAssets[p]
		local fit = Enum.ScaleType.Fit
		imageLabel.Image = shovelAsset
		imageLabel.ScaleType = fit
		imageLabel.Active = false
		imageLabel.Selectable = false
		imageLabel.Interactable = false
		imageLabel.BorderSizePixel = 0
		imageLabel.ZIndex = 14
		imageLabel.Parent = parent
		return imageLabel
	end
}