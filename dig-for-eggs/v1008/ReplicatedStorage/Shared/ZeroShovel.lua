local createVector = vector.create
return {
	apply = function(parent)
		if parent:FindFirstChild("ZeroGeometry") then
			return
		end

		local handle = parent.Handle
		handle.Transparency = 1
		handle.Reflectance = 0
		local folder = Instance.new("Folder")
		folder.Name = "ZeroGeometry"
		folder.Parent = parent
		local new = CFrame.new
		local angles = CFrame.Angles
		local color = Color3.fromRGB(5, 5, 7)
		local color2 = Color3.fromRGB(23, 24, 29)

		local function part(name, size, p, p2)
			local part2 = Instance.new("Part")
			part2.Name = name
			part2.Size = size
			part2.CFrame = handle.CFrame * p
			part2.Color = p2 or color
			part2.Material = Enum.Material.Slate
			part2.Reflectance = 0
			part2.Anchored = false
			part2.CanCollide = false
			part2.CanTouch = false
			part2.CanQuery = false
			part2.Massless = true
			part2.TopSurface = Enum.SurfaceType.Smooth
			part2.BottomSurface = Enum.SurfaceType.Smooth
			part2.Parent = folder
			local weldConstraint = Instance.new("WeldConstraint")
			weldConstraint.Part0 = handle
			weldConstraint.Part1 = part2
			weldConstraint.Parent = part2
		end

		part("Shaft", createVector(0.29, 4.1, 0.32), new(0, 0.65, 0))
		part("GripBar", createVector(1.43, 0.28, 0.38), new(0, 2.86, 0))

		for _, v in { -1, 1 } do
			part("GripEnd", createVector(0.2, 0.39, 0.43), new(v * 0.68, 2.86, 0), color2)
			part(
				"BladeShoulder",
				createVector(0.42, 0.72, 0.32),
				new(v * 1.02, -1.23, 0) * angles(0, 0, v * 0.17),
				color2
			)
		end

		part("Socket", createVector(0.59, 0.62, 0.46), new(0, -0.85, 0), color2)

		for k, v in { 2.36, 2.28, 1.98, 1.45, 0.72 } do
			part("Blade", Vector3.new(v, 0.38, 0.31), new(0, -1.28 - (k - 1) * 0.36, 0))
		end

		for _, v in { -1, 1 } do
			part(
				"BladeRib",
				createVector(0.15, 1.22, 0.09),
				new(v * 0.81, -1.83, -0.195) * angles(0, 0, -v * 0.2),
				color2
			)

			for _, v2 in { -1.42, -1.94 } do
				part("BladeStud", createVector(0.31, 0.28, 0.12), new(v * 0.43, v2, -0.21))
			end
		end

		for i = 0, 11 do
			part(
				"ZeroSigil",
				createVector(0.18, 0.065, 0.07),
				new(0, -1.63, -0.245) * angles(0, 0, i * 3.141592653589793 / 6) * new(0, 0.37, 0),
				color2
			)
		end

		for _, v in { 0.98, 1.2, 1.42, 1.64, 1.86, 2.08 } do
			part("GripWrap", createVector(0.34, 0.07, 0.37), new(0, v, 0), color2)
		end
	end
}