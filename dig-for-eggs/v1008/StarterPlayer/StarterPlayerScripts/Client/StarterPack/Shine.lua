local TweenService = game:GetService("TweenService")
return {
	mount = function(p, instance, instance2)
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Name = "StarterPackShine"
		imageLabel.BackgroundTransparency = 1
		local vector = Vector2.new(0.5, 0.5)
		local udim = UDim2.fromScale(0.5, 0.5)
		imageLabel.AnchorPoint = vector
		imageLabel.Position = udim
		local udim2 = UDim2.fromScale(1.773596124588079, 1.773596124588079)
		local stretch = Enum.ScaleType.Stretch
		imageLabel.Size = udim2
		imageLabel.ScaleType = stretch
		local color = Color3.fromRGB(64, 255, 30)
		imageLabel.Image = "rbxassetid://80206242703746"
		imageLabel.ImageColor3 = color
		imageLabel.ImageTransparency = 0
		imageLabel.Active = false
		imageLabel.Selectable = false
		imageLabel.Interactable = false
		local zIndex = p.ZIndex - 1
		local parent = p.Parent
		imageLabel.ZIndex = zIndex
		imageLabel.Parent = parent
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint.AspectRatio = 1
		uiAspectRatioConstraint.Parent = imageLabel
		local tween = TweenService:Create(
			imageLabel,
			TweenInfo.new(14.285714285714285, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
			{ Rotation = 360 }
		)

		local function refresh()
			if instance.Visible and instance2.Enabled then
				tween:Play()
			else
				tween:Pause()
			end
		end

		local visibleChangedConnection = instance:GetPropertyChangedSignal("Visible"):Connect(refresh)
		local enabledChangedConnection = instance2:GetPropertyChangedSignal("Enabled"):Connect(refresh)
		imageLabel.Destroying:Once(function()
			visibleChangedConnection:Disconnect()
			enabledChangedConnection:Disconnect()
			tween:Cancel()
			tween:Destroy()
		end)

		if instance.Visible and instance2.Enabled then
			tween:Play()
			return imageLabel
		end

		tween:Pause()
		return imageLabel
	end
}