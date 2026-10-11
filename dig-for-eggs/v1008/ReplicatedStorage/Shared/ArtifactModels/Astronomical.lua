local createVector = vector.create
local Builder = require(script.Parent.Builder)
local Colors = Builder.Colors
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
local Astronomical = {}

function Astronomical.StarChart(object)
	object:block("ChartBase", createVector(1.9, 0.16, 1.45), new2(0, -0.45, 0), Colors.Dark, true)

	for _, v in { -0.98, 0.98 } do
		object:block("SilverBinding", createVector(0.12, 0.24, 1.65), new2(v, -0.42, 0), Colors.Cyan)
	end

	local v = {
		createVector(-0.65, -0.26, 0.35),
		createVector(-0.28, 0.02, -0.35),
		createVector(0.18, 0.36, 0.18),
		createVector(0.7, 0.68, -0.25)
	}

	for k, v2 in v do
		object:gem("ConstellationStar", new2(v2), 0.16, 0.22, Colors.Cream, true)

		if k > 1 then
			object:beam("StarlightLink", v[k - 1], v2, 0.035, Colors.Cyan, Enum.Material.Neon)
		end
	end

	object:ring("ChartHalo", Angles(1.5707963267948966, 0, 0), 1.25, 0.045, 0.065, Colors.Blue, 16)
end

function Astronomical.SupernovaHeart(object)
	object:gem("StellarCore", new2(), 0.7, 0.85, Colors.Cream, true)

	for i = 0, 7 do
		object:block(
			"StellarRay",
			createVector(0.14, 0.65, 0.15),
			Angles(0, 0, i * 3.141592653589793 / 4) * new2(0, 0.92, 0),
			Colors.Cyan,
			false,
			Enum.Material.Neon
		)
	end

	for _, v in { -0.55, 0.55 } do
		object:ring("ExpansionRing", Angles(v, v, 0), 1.35, 0.075, 0.1, Colors.Purple, 16)
	end
end

return Astronomical