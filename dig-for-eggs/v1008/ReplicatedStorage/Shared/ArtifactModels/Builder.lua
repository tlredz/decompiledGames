local Builder = {}
Builder.__index = Builder
Builder.Colors = {
	Gold = Color3.fromRGB(244, 184, 47),
	Cream = Color3.fromRGB(255, 233, 160),
	Copper = Color3.fromRGB(181, 105, 51),
	Iron = Color3.fromRGB(83, 100, 119),
	Dark = Color3.fromRGB(33, 32, 54),
	Bone = Color3.fromRGB(221, 200, 155),
	Red = Color3.fromRGB(234, 61, 70),
	Blue = Color3.fromRGB(61, 163, 255),
	Jade = Color3.fromRGB(57, 192, 117),
	Purple = Color3.fromRGB(161, 79, 226),
	Pink = Color3.fromRGB(255, 107, 207),
	Cyan = Color3.fromRGB(102, 247, 255)
}

function Builder.new(model)
	return (setmetatable({ model = model }, Builder))
end

function Builder:block(name, size, cframe, color, p, p2)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	local material = p2 or Enum.Material.Plastic
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.Massless = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	local smooth = Enum.SurfaceType.Smooth
	local smooth2 = Enum.SurfaceType.Smooth
	part.TopSurface = smooth
	part.BottomSurface = smooth2
	part.Parent = self.model

	if not p then
		return part
	end

	local v = math.clamp(math.floor(size.X / 0.48), 1, 4)
	local v2 = math.clamp(math.floor(size.Z / 0.48), 1, 4)

	for i = 1, v do
		for j = 1, v2 do
			self:block(
				"Stud",
				Vector3.new(math.min(0.21, size.X * 0.48), 0.075, (math.min(0.21, size.Z * 0.48))),
				cframe * CFrame.new((i - (v + 1) / 2) * 0.44, size.Y / 2 + 0.035, (j - (v2 + 1) / 2) * 0.44),
				color:Lerp(Color3.new(1, 1, 1), 0.08)
			)
		end
	end

	return part
end

function Builder:beam(p, p2, p3, p4, p5, p6)
	return self:block(p, Vector3.new(p4, p4, (p3 - p2).Magnitude), CFrame.lookAt((p2 + p3) / 2, p3), p5, false, p6)
end

function Builder:ring(p, p2, p3, p4, p5, p6, value)
	local v = value or 10

	for i = 1, v do
		local v2 = (i - 0.5) * 3.141592653589793 * 2 / v
		self:block(
			p,
			Vector3.new(p4, 2 * p3 * math.tan(3.141592653589793 / v) + 0.025, p5),
			p2 * CFrame.new(math.cos(v2) * p3, math.sin(v2) * p3, 0) * CFrame.Angles(0, 0, v2),
			p6
		)
	end
end

function Builder:gem(p, p2, p3, p4, p5, p6)
	local neon

	if p6 then
		neon = Enum.Material.Neon
	else
		neon = Enum.Material.Plastic
	end

	self:block(p, Vector3.new(p3, p4 * 0.5, p3), p2, p5, true, neon)
	self:block(
		p .. "Crown",
		Vector3.new(p3 * 0.7, p4 * 0.25, p3 * 0.7),
		p2 * CFrame.new(0, p4 * 0.36, 0),
		p5:Lerp(Color3.new(1, 1, 1), 0.2),
		false,
		neon
	)
	self:block(
		p .. "Tip",
		Vector3.new(p3 * 0.35, p4 * 0.17, p3 * 0.35),
		p2 * CFrame.new(0, p4 * 0.56, 0),
		p5,
		false,
		neon
	)
	self:block(
		p .. "Root",
		Vector3.new(p3 * 0.6, p4 * 0.22, p3 * 0.6),
		p2 * CFrame.new(0, -p4 * 0.34, 0),
		p5,
		false,
		neon
	)
end

return Builder