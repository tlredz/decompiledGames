local createVector = vector.create
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
local color = Color3.fromRGB(64, 231, 255)
local color2 = Color3.fromRGB(118, 48, 226)
return {
	build = function(parent, callback)
		local function block(p, p2, cframe, p3, p4)
			local v = callback(p, p2, cframe.Position, p3)
			local neon

			if p4 then
				neon = Enum.Material.Neon
			else
				neon = Enum.Material.Glass
			end

			v.CFrame = cframe
			v.Material = neon
			v.Reflectance = p4 and 0 or 0.12
			return v
		end

		local function line(p, p2, p3, p4, color3) -- 3 equivalent calls inferred from this helper
			local vector = new(p4, p4, (p3 - p2).Magnitude)
			local cframe = CFrame.lookAt((p2 + p3) / 2, p3)
			local v = callback(p, vector, cframe.Position, color3)
			local neon = Enum.Material.Neon
			v.CFrame = cframe
			v.Material = neon
			v.Reflectance = 0
			return v
		end

		local function triangle(p, p2, p3, color3)
			local vector = p2 - p
			local vector2 = p3 - p
			local vector3 = p3 - p2

			if vector:Dot(vector) > vector2:Dot(vector2) and vector:Dot(vector) > vector3:Dot(vector3) then
				p3, p = p, p3
			elseif vector2:Dot(vector2) > vector3:Dot(vector3) then
				p, p2 = p2, p
			end

			local vector4 = p2 - p
			local vector5 = p3 - p
			local v = p3 - p2
			local cross = vector5:Cross(vector4)

			if cross.Magnitude < 0.0001 then
				return
			end

			local unit = cross.Unit
			local unit2 = v.Unit
			local cross2 = unit2:Cross(unit)
			local v2 = math.abs((vector4:Dot(cross2)))

			for _, v3 in {
				{
					(p + p2) / 2,
					unit,
					cross2,
					unit2,
					(math.abs((vector4:Dot(unit2))))
				},
				{
					(p + p3) / 2,
					-unit,
					cross2,
					-unit2,
					(math.abs((vector5:Dot(unit2))))
				}
			} do
				if v3[5] < 0.0001 then
					continue
				end

				local wedgePart = Instance.new("WedgePart")
				local vector6 = new(0.025, v2, v3[5])
				wedgePart.Name = "CrystalFacet"
				wedgePart.Size = vector6
				wedgePart.CFrame = CFrame.fromMatrix(v3[1], v3[2], v3[3], v3[4])
				local glass = Enum.Material.Glass
				wedgePart.Color = color3
				wedgePart.Material = glass
				wedgePart.Reflectance = 0.12
				wedgePart.Anchored = true
				wedgePart.Massless = true
				local smooth = Enum.SurfaceType.Smooth
				local smooth2 = Enum.SurfaceType.Smooth
				wedgePart.TopSurface = smooth
				wedgePart.BottomSurface = smooth2
				wedgePart.CanCollide = false
				wedgePart.CanTouch = false
				wedgePart.CanQuery = false
				wedgePart.Parent = parent
			end
		end

		local function crystal(cframe, p, p2, color3)
			local pointToWorldSpace = cframe:PointToWorldSpace((new(0, p2 / 2, 0)))
			local pointToWorldSpace2 = cframe:PointToWorldSpace((new(0, -p2 / 2, 0)))

			for i = 0, 3 do
				local pointToWorldSpace3 = cframe:PointToWorldSpace((new(
					math.cos(i * 3.141592653589793 / 2) * p,
					0,
					math.sin(i * 3.141592653589793 / 2) * p
				)))
				local pointToWorldSpace4 = cframe:PointToWorldSpace((new(
					math.cos((i + 1) * 3.141592653589793 / 2) * p,
					0,
					math.sin((i + 1) * 3.141592653589793 / 2) * p
				)))
				triangle(pointToWorldSpace, pointToWorldSpace3, pointToWorldSpace4, color3:Lerp(color, i * 0.12))
				triangle(pointToWorldSpace2, pointToWorldSpace4, pointToWorldSpace3, color3)
			end
		end

		local v = {
			{ -1.32, 0.44 },
			{ -0.77, 1.12 },
			{ 0.12, 1.24 },
			{ 0.96, 0.79 },
			{ 1.48, 0.03 }
		}
		local v2 = {
			Color3.fromRGB(26, 45, 126),
			Color3.fromRGB(32, 104, 205),
			Color3.fromRGB(78, 53, 196),
			Color3.fromRGB(25, 136, 191)
		}

		local function vertex(p, p2) -- 4 equivalent calls inferred from this helper
			local v3 = p2 * 3.141592653589793 / 4 + (p % 2 == 0 and 0.16 or 0)
			return (new(math.cos(v3) * v[p][2], v[p][1], math.sin(v3) * v[p][2]))
		end

		for i = 1, #v - 1 do
			for j = 0, 7 do
				local v3 = vertex(i, j) -- inferred equivalent call
				local v4 = vertex(i, j + 1) -- inferred equivalent call
				local v5 = vertex(i + 1, j) -- inferred equivalent call
				local v6 = vertex(i + 1, j + 1) -- inferred equivalent call
				triangle(v3, v4, v5, v2[(j + i) % #v2 + 1])
				triangle(v4, v6, v5, v2[(j + i + 1) % #v2 + 1])
				line("LuminousSeam", v3 * 1.026, v5 * 1.026, 0.027, color) -- inferred equivalent call

				if (j + i) % 2 == 0 then
					line("FacetSeam", v4 * 1.026, v5 * 1.026, 0.025, color) -- inferred equivalent call
				end

				if i > 1 then
					line("CrystalBand", v3 * 1.026, v4 * 1.026, 0.019, color) -- inferred equivalent call
				end
			end
		end

		for i = 0, 3 do
			local cframe = Angles(0, i * 3.141592653589793 / 2, 0)
			local cframe2 = cframe * new2(0, -0.62, 1.15) * Angles(0, 0, 0.7853981633974483)
			local v3 = callback("AmethystGuard", createVector(0.42, 1.22, 0.23), cframe2.Position, color2)
			local glass = Enum.Material.Glass
			v3.CFrame = cframe2
			v3.Material = glass
			v3.Reflectance = 0.12
			local cframe3 = cframe * new2(0, -0.61, 1.16) * Angles(0, 0, 0.7853981633974483)
			local v4 = callback("GuardInlay", createVector(0.13, 0.66, 0.25), cframe3.Position, color)
			local neon = Enum.Material.Neon
			v4.CFrame = cframe3
			v4.Material = neon
			v4.Reflectance = 0
			crystal(cframe * new2(0, 0.35, 1.5) * Angles(0, 0, 0.2), 0.15, 0.69, color2)
			crystal(cframe * new2(0, -0.7, 1.2), 0.23, 1.08, color2)
		end

		for _, v3 in { 1.58, 1.9 } do
			for i = 0, 15 do
				local v4 = i * 3.141592653589793 / 8
				local cframe = new2(0, v3, 0) * Angles(0, v4, 0) * new2(0, 0, 0.7)
				local v5 = callback("Halo", createVector(0.285, 0.033, 0.042), cframe.Position, color)
				local neon = Enum.Material.Neon
				v5.CFrame = cframe
				v5.Material = neon
				v5.Reflectance = 0
			end
		end

		crystal(new2(0, 1.94, 0), 0.37, 0.92, Color3.fromRGB(79, 67, 232))
		local cframe = new2(0, 1.94, 0) * Angles(0, 0, 0.7853981633974483)
		local v3 = callback("CrownHeart", createVector(0.14, 0.3, 0.14), cframe.Position, color)
		local neon = Enum.Material.Neon
		v3.CFrame = cframe
		v3.Material = neon
		v3.Reflectance = 0
	end
}