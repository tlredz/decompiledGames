local createVector = vector.create
local DigConfig = require(script.Parent.DigConfig)
return {
	create = function(p)
		local color2 = p or DigConfig.DirtColor
		local model = Instance.new("Model")
		model.Name = "DirtBlock"

		local function part(name, size, position, color)
			local part2 = Instance.new("Part")
			part2.Name = name
			part2.Size = size
			part2.Position = position
			part2.Color = color
			part2.Material = Enum.Material.Plastic
			part2.TopSurface = Enum.SurfaceType.Smooth
			part2.BottomSurface = Enum.SurfaceType.Smooth
			part2.Anchored = true
			part2.CanCollide = false
			part2.CanTouch = false
			part2.CanQuery = false
			part2.CastShadow = false
			part2.Massless = true
			part2.Parent = model
			return part2
		end

		model.PrimaryPart = part("Handle", createVector(1, 1, 1), createVector(0, 0, 0), color2)

		for _, v in { -0.24, 0.24 } do
			for _, v2 in { -0.24, 0.24 } do
				part(
					"Stud",
					createVector(0.3, 0.09, 0.3),
					Vector3.new(v, 0.545, v2),
					color2:Lerp(Color3.fromRGB(255, 239, 209), 0.18)
				)
			end
		end

		return model
	end
}