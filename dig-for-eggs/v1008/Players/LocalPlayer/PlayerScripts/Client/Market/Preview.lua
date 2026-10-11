local createVector = vector.create
return {
	create = function(parent, instance, position, size, value, value2, p)
		if value2 == nil then
			value2 = instance:GetAttribute("Species") and 3.141592653589793 or 0
		end

		local viewportFrame = Instance.new("ViewportFrame")
		viewportFrame.Name = "Preview"
		viewportFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		viewportFrame.BackgroundTransparency = 1
		viewportFrame.Position = position
		viewportFrame.Size = size
		viewportFrame.Ambient = Color3.fromRGB(190, 190, 190)
		viewportFrame.LightColor = Color3.new(1, 1, 1)
		viewportFrame.LightDirection = createVector(-1, -1, -0.5)
		viewportFrame.ZIndex = value or 10
		viewportFrame.Parent = parent
		local worldModel = Instance.new("WorldModel")
		worldModel.Parent = viewportFrame
		local model = Instance.new("Model")
		model.Name = "Item"
		local clone = instance:Clone()
		clone.Parent = model

		if p and clone:IsA("Model") then
			model.PrimaryPart = clone.PrimaryPart
		end

		for _, part in model:GetDescendants() do
			if not part:IsA("BasePart") then
				continue
			end

			part.Anchored = true
			part.CanCollide = false
		end

		model.Parent = worldModel
		local boundingBox, _ = model:GetBoundingBox()
		local objectSpace = boundingBox:ToObjectSpace(model:GetPivot())
		model:PivotTo(CFrame.Angles(0, value2 or 0, 0) * objectSpace)
		local boundingBox2, v = model:GetBoundingBox()
		local v2 = math.max(v.X, v.Y, v.Z, 0.5)
		local camera = Instance.new("Camera")
		camera.CFrame = CFrame.lookAt(
			boundingBox2.Position + (createVector(1, 0.5, 1)).Unit * v2 * 2.25,
			boundingBox2.Position
		)
		camera.FieldOfView = 36
		camera.Parent = viewportFrame
		viewportFrame.CurrentCamera = camera
		return viewportFrame
	end
}