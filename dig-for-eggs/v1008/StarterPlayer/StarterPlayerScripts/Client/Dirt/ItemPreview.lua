local createVector = vector.create
local v = { Vector2.new(-1, -1), Vector2.new(1, -1), Vector2.new(-1, 1), Vector2.new(1, 1) }

local function viewport(frame, p, camera, imageColor, zIndex)
	local viewportFrame = Instance.new("ViewportFrame")
	viewportFrame.Name = imageColor == Color3.new(0, 0, 0) and "Outline" or "Item"
	viewportFrame.BackgroundTransparency = 1
	viewportFrame.BorderSizePixel = 0
	viewportFrame.Size = UDim2.fromScale(1, 1)
	viewportFrame.Ambient = Color3.fromRGB(220, 212, 190)
	viewportFrame.LightColor = Color3.fromRGB(255, 243, 207)
	viewportFrame.LightDirection = createVector(-1, -2, -2)
	viewportFrame.Active = false
	viewportFrame.Interactable = false
	viewportFrame.Selectable = false
	viewportFrame.ImageColor3 = imageColor
	viewportFrame.ZIndex = zIndex
	viewportFrame.CurrentCamera = camera
	viewportFrame.Parent = frame
	p.Parent = viewportFrame
	return viewportFrame
end

return {
	mount = function(parent, instance, p, value)
		if instance:GetAttribute("Species") then
			local objectSpace = instance:GetBoundingBox():ToObjectSpace(instance:GetPivot())
			instance:PivotTo(CFrame.Angles(0, 3.141592653589793, 0) * objectSpace)
		end

		local frame = Instance.new("Frame")
		frame.Name = "ItemPreview"
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		local udim = UDim2.fromScale(0.86, 0.8)
		local udim2 = UDim2.fromScale(0.07, 0.04)
		frame.Size = udim
		frame.Position = udim2
		frame.Active = false
		frame.Interactable = false
		frame.Selectable = false
		frame.ZIndex = parent.ZIndex
		frame.Parent = parent
		local camera = Instance.new("Camera")
		camera.FieldOfView = math.deg(math.atan(0.2867453857588079 / (value or 1)) * 2)
		local boundingBox, v2 = instance:GetBoundingBox()
		local v3 = p or v2.Magnitude / 2.3
		camera.CFrame = CFrame.lookAt(boundingBox.Position + createVector(2.4, 2, 3) * v3, boundingBox.Position)
		camera.Parent = frame
		local v4 = {}

		for _, offset in v do
			table.insert(v4, {
				View = viewport(frame, instance:Clone(), camera, Color3.new(0, 0, 0), frame.ZIndex - 1),
				Offset = offset
			})
		end

		viewport(frame, instance, camera, Color3.new(1, 1, 1), frame.ZIndex)

		local function resize()
			local absoluteSize = frame.AbsoluteSize

			if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
				return
			end

			local v5 = 0.025 * absoluteSize.Y / absoluteSize.X

			for _, v6 in v4 do
				v6.View.Position = UDim2.fromScale(v6.Offset.X * v5, v6.Offset.Y * 0.025)
			end
		end

		frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
		resize()
		return frame
	end
}