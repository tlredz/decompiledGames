local createVector = vector.create
return {
	build = function(data)
		local color = Color3.fromRGB(56, 40, 89)
		local color2 = Color3.fromRGB(255, 204, 93)
		local color3 = Color3.fromRGB(208, 165, 255)
		data.cylinder("Base", CFrame.new(0, -0.65, 0), 0.95, 0.24, color)
		data.cylinder("GoldTrim", CFrame.new(0, -0.49, 0), 0.8, 0.09, color2)
		data.cylinder("Pedestal", CFrame.new(0, -0.13, 0), 0.4, 0.65, color)
		data.cylinder("Crown", CFrame.new(0, 0.23, 0), 0.61, 0.13, color2)

		for i = 0, 23 do
			local v = math.rad(i * 250 / 24 + 55)
			local v2 = math.rad((i + 1) * 250 / 24 + 55)
			local v3 = math.sin(3.141592653589793 * (i + 0.5) / 24) * 0.3 + 0.06
			data.beam(
				"Moon",
				createVector(0, 1.25, 0) + Vector3.new(math.cos(v), math.sin(v), 0) * 0.85,
				createVector(0, 1.25, 0) + Vector3.new(math.cos(v2), math.sin(v2), 0) * 0.85,
				v3,
				color3,
				Enum.Material.SmoothPlastic
			)
		end

		for _, position in { createVector(0.45, 1.35, 0), createVector(0.85, 1.95, 0) } do
			data.part(
				"Star",
				createVector(0.19, 0.19, 0.19),
				CFrame.new(position) * CFrame.Angles(0, 0, 0.7853981633974483),
				color2,
				nil,
				Enum.Material.SmoothPlastic
			)
		end
	end
}