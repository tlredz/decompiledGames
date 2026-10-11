local createVector = vector.create
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
local fromRGB = Color3.fromRGB
local color = fromRGB(15, 23, 62)
local color2 = fromRGB(112, 57, 186)
local color3 = fromRGB(112, 231, 255)
local color4 = fromRGB(255, 183, 100)
local AstronomicalShovelGeometry = { CoreOffset = createVector(0, -1.63, -0.04), AuraRadius = 0.85 }

function AstronomicalShovelGeometry.build(callback)
	local function block(p, p2, cframe, p3, p4, p5) -- 1 equivalent call inferred from this helper
		local v

		if p4 then
			v = Enum.Material.Neon
		else
			v = Enum.Material.Metal
		end

		return callback(p, p2, cframe, p3, v, p5)
	end

	local function line(p, p2, p3, p4, color5, p5)
		local vector = math.abs((p3 - p2).Unit.Y) > 0.99 and createVector(1, 0, 0) or createVector(0, 1, 0)
		local unit = (p2 - p3).Unit
		local unit2 = vector:Cross(unit).Unit
		local cframe = CFrame.fromMatrix((p2 + p3) / 2, unit2, unit:Cross(unit2), unit)
		return block(p, new(p4, p4, (p3 - p2).Magnitude), cframe, color5, p5)
	end

	local function triangle(p, vector, p2, p3, color5, p4)
		local vector2 = p2 - vector
		local vector3 = p3 - vector
		local vector4 = p3 - p2

		if vector2:Dot(vector2) > vector3:Dot(vector3) and vector2:Dot(vector2) > vector4:Dot(vector4) then
			p3, vector = vector, p3
		elseif vector3:Dot(vector3) > vector4:Dot(vector4) then
			vector, p2 = p2, vector
		end

		local vector5 = p2 - vector
		local vector6 = p3 - vector
		local v = p3 - p2
		local unit = vector6:Cross(vector5).Unit
		local unit2 = v.Unit
		local cross = unit2:Cross(unit)

		for _, v2 in {
			{
				(vector + p2) / 2,
				unit,
				unit2,
				(math.abs((vector5:Dot(unit2))))
			},
			{
				(vector + p3) / 2,
				-unit,
				-unit2,
				(math.abs((vector6:Dot(unit2))))
			}
		} do
			if v2[4] > 0.001 then
				block( -- inferred equivalent call
					p,
					new(0.18, math.abs((vector5:Dot(cross))), v2[4]),
					CFrame.fromMatrix(v2[1], v2[2], cross, v2[3]),
					color5,
					p4,
					"WedgePart"
				)
			end
		end
	end

	local function arc(p, cframe, p2, p3, color5, p4)
		for i = 0, p3 - 1 do
			local v = i * 3.141592653589793 * 2 / p3
			line(
				p,
				cframe:PointToWorldSpace((new(math.cos(v) * p2, math.sin(v) * p2, 0))),
				cframe:PointToWorldSpace((new(
					math.cos(v + 6.283185307179586 / p3) * p2,
					math.sin(v + 6.283185307179586 / p3) * p2,
					0
				))),
				p4,
				color5,
				true
			)
		end
	end

	local cframe = new2(0, 0.49, 0)
	callback("Shaft", createVector(0.24, 3.36, 0.28), cframe, color, Enum.Material.Metal, nil)

	for _, v in { -1, 1 } do
		line("ShaftConduit", new(v * 0.095, -0.78, -0.15), new(v * 0.095, 1.19, -0.15), 0.028, color3, true)
		local v2 = new2(v * 0.49, 2.52, 0) * Angles(0, 0, -v * 0.2)
		callback("GripUpright", createVector(0.17, 0.62, 0.31), v2, color2, Enum.Material.Metal, nil)
		line("GripInlay", new(v * 0.38, 2.21, -0.17), new(v * 0.48, 2.72, -0.17), 0.025, color4, true)
	end

	local cframe2 = new2(0, 2.83, 0)
	callback("GripTop", createVector(1.13, 0.22, 0.34), cframe2, color, Enum.Material.Metal, nil)
	local cframe3 = new2(0, 2.17, 0)
	callback("GripSocket", createVector(0.63, 0.18, 0.35), cframe3, color2, Enum.Material.Metal, nil)

	for i = 0, 5 do
		local cframe4 = new2(0, i * 0.135 + 1.22, 0)
		callback("GripWrap", createVector(0.29, 0.075, 0.33), cframe4, color2, Enum.Material.Metal, nil)
	end

	local cframe4 = new2(0, -0.94, 0)
	callback("BladeSocket", createVector(0.52, 0.42, 0.39), cframe4, color2, Enum.Material.Metal, nil)
	local cframe5 = new2(0, -0.85, 0)
	callback("SocketInlay", createVector(0.55, 0.045, 0.42), cframe5, color4, Enum.Material.Neon, nil)

	for _, v in { -1, 1 } do
		triangle("BladeShoulder", new(v * 0.16, -1.18, 0), new(v * 1.15, -1.03, 0), new(v * 0.88, -1.93, 0), color)
		triangle(
			"BladeWing",
			new(v * 1.15, -1.18, 0.04),
			new(v * 0.93, -2.02, 0.04),
			new(v * 0.44, -2.56, 0.04),
			color2
		)
		triangle("BladeTip", new(v * 0.42, -2.12, 0), new(v * 0.86, -2.04, 0), createVector(0, -3.05, 0), color)
		line("CuttingEdge", new(v * 1.1, -1.22, -0.07), new(v * 0.88, -2.03, -0.07), 0.04, color3, true)
		line("TipEdge", new(v * 0.84, -2.1, -0.07), createVector(0, -3.01, -0.07), 0.035, color3, true)
		line("Fracture", new(v * 0.22, -1.2, -0.12), new(v * 0.7, -1.35, -0.12), 0.025, color4, true)
		local v2 = new2(v * 0.86, -1.56, -0.22) * Angles(0, 0, -v * 0.35)
		callback("OrbitShard", createVector(0.15, 0.38, 0.16), v2, color3, Enum.Material.Neon, nil)
	end

	local cframe6 = new2(AstronomicalShovelGeometry.CoreOffset)
	local callback_2 = callback("StellarCore", createVector(0.52, 0.67, 0.42), cframe6, color4, Enum.Material.Neon, nil)
	callback_2.Shape = Enum.PartType.Ball
	arc("CoreOrbit", new2(AstronomicalShovelGeometry.CoreOffset) * Angles(0.22, 0.55, 0.3), 0.64, 18, color3, 0.025)
	arc("NovaOrbit", new2(AstronomicalShovelGeometry.CoreOffset) * Angles(-0.3, -0.7, -0.35), 0.74, 18, color2, 0.018)
end

return AstronomicalShovelGeometry