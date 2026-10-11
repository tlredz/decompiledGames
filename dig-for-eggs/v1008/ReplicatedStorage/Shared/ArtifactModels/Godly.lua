local createVector = vector.create
local Builder = require(script.Parent.Builder)
local Colors = Builder.Colors
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
local Godly = {}

function Godly.GenesisOrrery(object)
	object:gem("CreationHeart", new2(), 0.62, 0.9, Colors.Cyan, true)

	for _, v in { -0.65, 0.65 } do
		object:ring("CelestialOrbit", new2() * Angles(v, 0, v), 1.2, 0.1, 0.15, Colors.Gold, 12)
	end

	for i = 0, 3 do
		object:gem(
			"OrbitingWorld",
			Angles(0, i * 3.141592653589793 / 2, 0) * new2(0, 0, 1.2),
			0.22,
			0.28,
			Colors.Purple,
			true
		)
	end

	object:block("OrreryPedestal", createVector(1.4, 0.2, 1.4), new2(0, -1.25, 0), Colors.Gold, true)
end

function Godly.EmpyreanThrone(object)
	object:block("ThroneBase", createVector(1.8, 0.24, 1.4), new2(0, -1, 0), Colors.Dark, true)
	object:block("Seat", createVector(1.1, 0.25, 0.9), new2(0, -0.25, 0), Colors.Gold, true)
	object:block("HighBack", createVector(1, 1.6, 0.24), new2(0, 0.4, 0.45), Colors.Cream, true)
	object:gem("ThroneHeart", new2(0, 0.53, 0.23), 0.34, 0.62, Colors.Cyan, true)

	for _, v in { -1, 1 } do
		object:block("Arm", createVector(0.25, 0.85, 1.1), new2(v * 0.65, -0.3, 0), Colors.Gold, true)

		for i = 1, 3 do
			object:block(
				"CrownWing",
				new(0.18, 1.25 - i * 0.15, 0.22),
				new2(v * (i * 0.19 + 0.5), i * 0.13 + 0.45, 0.48) * Angles(0, 0, -v * 0.38),
				Colors.Cream,
				true
			)
		end
	end

	object:ring("ThroneHalo", new2(0, 1.65, 0.4), 0.42, 0.085, 0.12, Colors.Gold, 8)
end

return Godly