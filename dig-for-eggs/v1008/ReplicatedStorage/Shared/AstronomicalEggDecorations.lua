local createVector = vector.create
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
return {
	add = function(callback, data)
		local v = data.Astronomical == "Supernova"
		local accent = data.Accent
		local trim = data.Trim

		local function block(p, p2, cframe, p3, p4, p5) -- 2 equivalent calls inferred from this helper
			local v2 = callback(p, p2, cframe.Position, p3, p5)
			local neon

			if p4 then
				neon = Enum.Material.Neon
			else
				neon = Enum.Material.Metal
			end

			v2.CFrame = cframe
			v2.Material = neon
			v2.CastShadow = false
			return v2
		end

		local function line(p, p2, p3, p4, p5, p6)
			return block(p, new(p4, p4, (p3 - p2).Magnitude), CFrame.lookAt((p2 + p3) / 2, p3), p5, p6, nil) -- inferred equivalent call
		end

		local function triangle(p, p2, p3, p4, p5, p6)
			local vector = p3 - p2
			local vector2 = p4 - p2
			local vector3 = p4 - p3

			if vector:Dot(vector) > vector2:Dot(vector2) and vector:Dot(vector) > vector3:Dot(vector3) then
				p4, p2 = p2, p4
			elseif vector2:Dot(vector2) > vector3:Dot(vector3) then
				p2, p3 = p3, p2
			end

			local vector4 = p3 - p2
			local vector5 = p4 - p2
			local v2 = p4 - p3
			local unit = vector5:Cross(vector4).Unit
			local unit2 = v2.Unit
			local cross = unit2:Cross(unit)
			local v3 = math.abs((vector4:Dot(cross)))

			for _, v4 in {
				{
					(p2 + p3) / 2,
					unit,
					unit2,
					(math.abs((vector4:Dot(unit2))))
				},
				{
					(p2 + p4) / 2,
					-unit,
					-unit2,
					(math.abs((vector5:Dot(unit2))))
				}
			} do
				if not (v4[4] < 0.001) then
					block(p, new(0.035, v3, v4[4]), CFrame.fromMatrix(v4[1], v4[2], cross, v4[3]), p5, p6, "WedgePart") -- inferred equivalent call
				end
			end
		end

		local function ring(p, cframe, p2, p3, p4, p5, p6)
			for i = 0, p3 - 1 do
				if not (not p6 or i % p6 ~= 0) then
					continue
				end

				local v2 = i * 3.141592653589793 * 2 / p3
				local pointToWorldSpace = cframe:PointToWorldSpace((new(math.cos(v2) * p2, 0, math.sin(v2) * p2)))
				local pointToWorldSpace2 = cframe:PointToWorldSpace((new(
					math.cos(v2 + 6.283185307179586 / p3) * p2,
					0,
					math.sin(v2 + 6.283185307179586 / p3) * p2
				)))
				local vector = new(p5, p5, (pointToWorldSpace2 - pointToWorldSpace).Magnitude)
				local cframe2 = CFrame.lookAt((pointToWorldSpace + pointToWorldSpace2) / 2, pointToWorldSpace2)
				local v3 = callback(p, vector, cframe2.Position, p4, nil)
				local neon = Enum.Material.Neon
				v3.CFrame = cframe2
				v3.Material = neon
				v3.CastShadow = false
			end
		end

		local cframe = new2(0, -0.03, 0)
		local v2 = callback("StellarCore", createVector(1.83, 2.43, 1.83), cframe.Position, accent, nil)
		local neon = Enum.Material.Neon
		v2.CFrame = cframe
		v2.Material = neon
		v2.CastShadow = false
		v2.Shape = Enum.PartType.Ball
		local v3 = {
			{ -1.31, 0.24 },
			{ -0.65, 1.06 },
			{ 0.34, 1.1 },
			{ 1.3, 0.28 }
		}

		local function vertex(p, p2)
			local v4 = p2 * 3.141592653589793 / 4 + (p % 2 == 0 and 0.3 or -0.08)
			local v5 = math.sin(p2 * 2.2 + p) * 0.17
			local v6 = v3[p][2] * (math.sin(p2 * 1.9 + p) * 0.06 + 1)
			return (new(math.cos(v4) * v6, v3[p][1] + v5, math.sin(v4) * v6))
		end

		for i = 1, 3 do
			for j = 0, 7 do
				local v4 = {
					vertex(i, j),
					vertex(i, j + 1),
					vertex(i + 1, j + 1),
					(vertex(i + 1, j))
				}
				local v5 = (v4[1] + v4[2] + v4[3] + v4[4]) / 4
				local v6 = v and i == 2 and 0.53 or v and 0.77 or 0.87
				local v7 = v and 0.12 or 0.045

				for k, v8 in v4 do
					v4[k] = v5 + (v8 - v5) * v6 + new(v5.X, 0, v5.Z).Unit * v7
				end

				local lerped = data.Shell:Lerp(trim, (j + i) % 3 * 0.14 + 0.12)
				triangle("StarPlate", v4[1], v4[2], v4[3], lerped, false)
				triangle("StarPlate", v4[1], v4[3], v4[4], lerped, false)
			end
		end

		if v then
			ring("Shockwave", Angles(0.42, 0, -0.27), 1.87, 24, accent, 0.038)
			ring("OuterShockwave", Angles(0.42, 0, -0.27), 2.04, 24, trim, 0.027, 2)

			for i = 0, 9 do
				local v4 = i * 3.141592653589793 / 5 + 0.21
				local vector = new(math.cos(v4), math.sin(v4), 0)
				local vector2 = new(-vector.Y, vector.X, 0)
				local v5 = vector * (i % 3 == 0 and 2.12 or 1.85) + vector2 * 0.16 + createVector(0, 0, 0.13)
				local v6 = vector * 1.26
				triangle("NovaEjecta", v6 - vector2 * 0.19, v6 + vector2 * 0.19, v5, trim, false)
				local vector3 = new(0.035, 0.035, (v5 - v6).Magnitude)
				local cframe2 = CFrame.lookAt((v6 + v5) / 2, v5)
				local v7 = callback("EjectaHeat", vector3, cframe2.Position, accent, nil)
				local neon2 = Enum.Material.Neon
				v7.CFrame = cframe2
				v7.Material = neon2
				v7.CastShadow = false
			end
		else
			ring("AccretionArc", Angles(0.32, 0, 0.48), 1.77, 24, accent, 0.045)
			ring("NebulaArc", Angles(-0.53, 0, -0.52), 1.97, 24, trim, 0.028, 3)

			for i = 0, 5 do
				local cframe2 = Angles(0.32, i * 3.141592653589793 / 3, 0.48) * new2(0, 0, 1.84) * Angles(0, 0, 0.7853981633974483)
				local v4 = callback("OrbitShard", createVector(0.13, 0.26, 0.13), cframe2.Position, accent, nil)
				local neon2 = Enum.Material.Neon
				v4.CFrame = cframe2
				v4.Material = neon2
				v4.CastShadow = false
			end

			for _, v4 in { -1, 1 } do
				local vector = new(0, v4 * 1.32, 0)
				local vector2 = new(0, v4 * 1.93, 0)
				local vector3 = new(0.052, 0.052, (vector2 - vector).Magnitude)
				local cframe2 = CFrame.lookAt((vector + vector2) / 2, vector2)
				local v5 = callback("PolarJet", vector3, cframe2.Position, accent, nil)
				local neon2 = Enum.Material.Neon
				v5.CFrame = cframe2
				v5.Material = neon2
				v5.CastShadow = false
				triangle(
					"PolarFlare",
					new(-0.15, v4 * 1.37, 0),
					new(0.15, v4 * 1.37, 0),
					new(0, v4 * 2.07, 0),
					trim,
					false
				)
			end
		end
	end
}