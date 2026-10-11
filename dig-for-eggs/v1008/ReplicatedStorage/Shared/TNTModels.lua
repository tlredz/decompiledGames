local createVector = vector.create
local TNTGeometry = require(script.Parent.TNTGeometry)
local new = Vector3.new
local new2 = CFrame.new
local fromRGB = Color3.fromRGB
local v = {
	{
		Top = fromRGB(248, 64, 38),
		Bottom = fromRGB(186, 28, 28),
		Trim = fromRGB(67, 35, 34),
		Ember = fromRGB(255, 175, 42)
	},
	{
		Top = fromRGB(255, 162, 37),
		Bottom = fromRGB(218, 51, 24),
		Trim = fromRGB(103, 60, 23),
		Ember = fromRGB(255, 221, 91),
		Armor = fromRGB(255, 195, 66)
	},
	{
		Top = fromRGB(191, 99, 250),
		Bottom = fromRGB(78, 33, 162),
		Trim = fromRGB(44, 26, 75),
		Ember = fromRGB(113, 251, 244),
		Armor = fromRGB(160, 128, 246)
	}
}
return {
	build = function(p, p2)
		local v2 = v[p2]
		p.part("CubeCore", createVector(1.9, 1.9, 1.9), new2(), v2.Bottom)

		for i = 0, 3 do
			TNTGeometry.face(p, i, p2, v2)
		end

		p.part("TopPlate", createVector(2, 0.04, 2), new2(0, 0.97, 0), v2.Top)
		p.part("BottomPlate", createVector(2, 0.04, 2), new2(0, -0.98, 0), v2.Bottom)

		for i = -1, 1 do
			for j = -1, 1 do
				p.part("PowderCap", createVector(0.5, 0.018, 0.5), new2(i * 0.62, 0.982, j * 0.62), v2.Trim)
				p.part(
					"PowderInset",
					createVector(0.34, 0.009, 0.34),
					new2(i * 0.62, 0.9885, j * 0.62),
					v2.Top:Lerp(v2.Bottom, 0.35)
				)
			end
		end

		for _, v3 in { -1, 1 } do
			p.part("TopRim", createVector(2, 0.018, 0.055), new2(0, 0.991, v3 * 0.9725), v2.Armor or v2.Trim)
			p.part("TopRim", createVector(0.055, 0.018, 1.89), new2(v3 * 0.9725, 0.991, 0), v2.Armor or v2.Trim)
		end
	end
}