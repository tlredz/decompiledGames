local createVector = vector.create
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
local color = Color3.fromRGB(207, 153, 65)
local color2 = Color3.fromRGB(139, 88, 43)
local color3 = Color3.fromRGB(233, 183, 86)
local color4 = Color3.fromRGB(76, 91, 106)
local color5 = Color3.fromRGB(39, 34, 29)
local Metal = Enum.Material.Metal

local function bevel(object, p, p2, p3, p4, p5, p6, color6)
	object:block(p, new(p3 - 2 * p6, p4, p5), p2, color6, false, Metal)
	object:block(p, new(p3, p4 - 2 * p6, p5), p2, color6, false, Metal)

	for _, v in { -1, 1 } do
		for _, v2 in { -1, 1 } do
			object:block(
				p .. "Corner",
				new(p6 * 1.4142135623730951, p6 * 1.4142135623730951, p5),
				p2 * new2(v * (p3 / 2 - p6), v2 * (p4 / 2 - p6), 0) * Angles(0, 0, 0.7853981633974483),
				color6,
				false,
				Metal
			)
		end
	end
end

return function(object)
	bevel(object, "BrassCase", new2(0, -0.4, 0), 1.82, 1.22, 0.76, 0.18, color2)

	for _, v in { -1, 1 } do
		object:block("ShackleLeg", createVector(0.24, 0.55, 0.26), new2(v * 0.56, 0.445, 0), color4, false, Metal)
		object:block("ShackleSocket", createVector(0.36, 0.12, 0.42), new2(v * 0.56, 0.23, 0), color, true, Metal)
	end

	for i = 1, 6 do
		local v = (i - 0.5) * 3.141592653589793 / 6
		object:block(
			"ShackleArch",
			createVector(0.24, 0.3794109, 0.26),
			new2(math.cos(v) * 0.56, math.sin(v) * 0.56 + 0.7, 0) * Angles(0, 0, v),
			color4,
			false,
			Metal
		)
	end

	for _, v in { -1, 1 } do
		local v2 = new2(0, -0.4, v * 0.41) * Angles(0, v == 1 and 0 or 3.141592653589793, 0)
		bevel(object, "BrassFace", v2, 1.62, 1.02, 0.06, 0.15, color3)

		for _, v3 in { -1, 1 } do
			for _, v4 in { -1, 1 } do
				object:block(
					"SquareRivet",
					createVector(0.12, 0.12, 0.05),
					v2 * new2(v3 * 0.61, v4 * 0.32, 0.055) * Angles(0, 0, 0.7853981633974483),
					color,
					false,
					Metal
				)
			end
		end

		local block = object:block(
			"KeyholeRound",
			createVector(0.025, 0.32, 0.32),
			v2 * new2(0, 0.09, 0.044) * Angles(0, 1.5707963267948966, 0),
			color5
		)
		block.Shape = Enum.PartType.Cylinder
		object:block("KeyholeSlot", createVector(0.17, 0.27, 0.025), v2 * new2(0, -0.13, 0.044), color5)
	end
end