local createVector = vector.create
return {
	new = function(parent)
		local v = {
			part = function(name, size, cframe, color, p, p2)
				local part = Instance.new("Part")
				part.Name = name
				part.Size = size
				part.CFrame = cframe
				part.Color = color
				local shape

				if p == Enum.PartType.Ball then
					shape = Enum.PartType.Block
				else
					shape = p or Enum.PartType.Block
				end

				part.Shape = shape
				part.Material = p2 or Enum.Material.SmoothPlastic
				local smooth = Enum.SurfaceType.Smooth
				local smooth2 = Enum.SurfaceType.Smooth
				part.TopSurface = smooth
				part.BottomSurface = smooth2

				if p == Enum.PartType.Ball then
					local specialMesh = Instance.new("SpecialMesh")
					specialMesh.MeshType = Enum.MeshType.Sphere
					specialMesh.Parent = part
				end

				part.Anchored = true
				part.Massless = true
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
				part.CastShadow = false
				part.Parent = parent
				return part
			end
		}

		function v.cylinder(p, p2, p3, p4, p5, p6)
			return v.part(
				p,
				Vector3.new(p4, p3 * 2, p3 * 2),
				p2 * CFrame.Angles(0, 0, 1.5707963267948966),
				p5,
				Enum.PartType.Cylinder,
				p6
			)
		end

		function v.beam(p, p2, p3, p4, p5, p6)
			local v2 = p3 - p2
			local vector = math.abs(v2.Unit.Y) > 0.99 and createVector(1, 0, 0) or createVector(0, 1, 0)
			local vector2 = -v2.Unit
			local unit = vector:Cross(vector2).Unit
			local cross = vector2:Cross(unit)
			local midpoint = (p2 + p3) / 2
			local cframe = CFrame.new(
				midpoint.X,
				midpoint.Y,
				midpoint.Z,
				unit.X,
				cross.X,
				vector2.X,
				unit.Y,
				cross.Y,
				vector2.Y,
				unit.Z,
				cross.Z,
				vector2.Z
			)
			return v.part(p, Vector3.new(p4, p4, v2.Magnitude), cframe, p5, nil, p6)
		end

		function v.ring(p, cframe, p2, p3, p4, p5, p6)
			for i = 1, p5 do
				local v2 = (i - 1) * 2 * 3.141592653589793 / p5
				local v3 = i * 2 * 3.141592653589793 / p5
				v.beam(
					p,
					cframe:PointToWorldSpace((Vector3.new(math.cos(v2) * p2, math.sin(v2) * p2, 0))),
					cframe:PointToWorldSpace((Vector3.new(math.cos(v3) * p2, math.sin(v3) * p2, 0))),
					p3,
					p4,
					p6
				)
			end
		end

		return v
	end
}