local createVector = vector.create
local Builder = require(script.Parent.Builder)
local Colors = Builder.Colors
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
local Neon = Enum.Material.Neon
local Wonders = {}

function Wonders.VoidLantern(object)
	for _, v in { -0.8, 0.8 } do
		object:block("LanternCap", createVector(1.4, 0.23, 1.4), new2(0, v, 0), Colors.Dark, true)
		object:block("VioletRim", createVector(1.44, 0.06, 1.44), new2(0, v * 0.84, 0), Colors.Purple, false, Neon)
	end

	for _, v in { -0.54, 0.54 } do
		for _, v2 in { -0.54, 0.54 } do
			object:block("CageBar", createVector(0.14, 1.5, 0.14), new2(v, 0, v2), Colors.Iron)
		end
	end

	object:gem("CapturedVoid", new2(), 0.65, 0.85, Colors.Purple, true)
	object:block("BlackCore", createVector(0.38, 0.5, 0.7), new2(), Colors.Dark)
	object:ring("LanternHandle", new2(0, 1.19, 0), 0.31, 0.12, 0.17, Colors.Iron, 8)
end

function Wonders.AbyssEye(object)
	for _, v in { -1, 1 } do
		object:block(
			"EyeCorner",
			createVector(0.63, 0.5, 0.5),
			new2(v * 0.95, 0, 0) * Angles(0, 0, 0.7853981633974483),
			Colors.Dark,
			true
		)
		object:beam("UpperLid", new(v * 1.04, 0.06, 0), createVector(0, 0.67, 0), 0.24, Colors.Gold)
		object:beam("LowerLid", new(v * 1.04, -0.06, 0), createVector(0, -0.67, 0), 0.24, Colors.Gold)
	end

	object:block(
		"AlienIris",
		createVector(0.9, 0.9, 0.48),
		new2() * Angles(0, 0, 0.7853981633974483),
		Colors.Purple,
		false,
		Neon
	)
	object:block("VerticalPupil", createVector(0.18, 0.95, 0.53), new2(), Colors.Dark)
	object:block("EyeGlint", createVector(0.12, 0.12, 0.1), new2(-0.2, 0.2, 0.3), Colors.Cream, false, Neon)
end

function Wonders.TimeHourglass(object)
	for _, v in { -1.1, 1.1 } do
		object:block("HourglassCap", createVector(1.5, 0.22, 1.25), new2(0, v, 0), Colors.Gold, true)

		for _, v2 in { -0.57, 0.57 } do
			object:block("PinkFinial", createVector(0.18, 0.3, 0.18), new2(v2, v * 1.13, 0), Colors.Pink, false, Neon)
		end
	end

	for _, v in { -0.61, 0.61 } do
		for _, v2 in { -0.48, 0.48 } do
			object:block("HourglassPillar", createVector(0.13, 2.1, 0.13), new2(v, 0, v2), Colors.Gold)
		end
	end

	for _, v in { -1, 1 } do
		for i = 1, 3 do
			local v2 = i * 0.22 + 0.22
			local block = object:block(
				"SteppedGlass",
				new(v2, 0.28, v2),
				new2(0, v * (i * 0.25 + 0.08), 0),
				Colors.Pink
			)
			block.Transparency = 0.65
		end
	end

	object:block("FallingStarlight", createVector(0.085, 1.6, 0.085), new2(), Colors.Cream, false, Neon)
	object:block("SandPile", createVector(0.75, 0.22, 0.7), new2(0, -0.8, 0), Colors.Pink, true, Neon)
end

function Wonders.InfinityKnot(object)
	for _, v in { -1, 1 } do
		local v2 = new2(v * 0.6, 0, v * 0.15) * Angles(0, v * 0.35, v * 0.55)
		local v3

		if v == 1 then
			v3 = Colors.Pink
		else
			v3 = Colors.Gold
		end

		object:ring("InfinityLoop", v2, 0.65, 0.23, 0.26, v3, 8)
	end

	object:block(
		"EternalSeal",
		createVector(0.5, 0.5, 0.34),
		new2(0, 0, 0.35) * Angles(0, 0, 0.7853981633974483),
		Colors.Cyan,
		true,
		Neon
	)
	object:block("RelicPlinth", createVector(1.8, 0.22, 0.8), new2(0, -0.96, 0), Colors.Dark, true)
end

function Wonders.SeraphRelic(object)
	object:gem("DivineHeart", new2(), 0.63, 1.1, Colors.Cream, true)
	object:ring("SacredHalo", new2(0, 1.12, 0), 0.44, 0.1, 0.12, Colors.Gold)

	for _, v in { -1, 1 } do
		object:beam("WingBone", new(v * 0.25, 0.1, 0), new(v * 1.38, 0.95, 0), 0.21, Colors.Gold)

		for i = 1, 4 do
			object:block(
				"WingFeather",
				new(0.29, 1.05 - i * 0.12, 0.26),
				new2(v * (i * 0.24 + 0.38), i * 0.14 + 0.07, 0) * Angles(0, 0, v * -0.45),
				Colors.Cream,
				true
			)
		end
	end

	object:block("PendantStem", createVector(0.15, 0.48, 0.15), new2(0, -0.95, 0), Colors.Gold)
	object:gem("PendantDrop", new2(0, -1.27, 0), 0.27, 0.4, Colors.Cyan, true)
end

function Wonders.WorldSeed(object)
	object:block("FloatingEarth", createVector(1.4, 0.42, 1.3), new2(0, -0.6, 0), Colors.Copper, true)
	object:block("EarthUnderside", createVector(0.9, 0.4, 0.8), new2(0, -1, 0), Colors.Dark)
	object:block("GoldenGrass", createVector(1.48, 0.13, 1.38), new2(0, -0.34, 0), Colors.Gold, true)
	object:beam("LivingTrunk", createVector(0, -0.3, 0), createVector(0.1, 0.62, 0), 0.2, Colors.Gold)

	for _, v in { -1, 1 } do
		local v2 = v * 0.57
		object:beam("Branch", createVector(0.04, 0.2, 0), new(v2, 0.66, 0), 0.12, Colors.Gold)
		object:block(
			"CrystalLeaf",
			createVector(0.76, 0.22, 0.5),
			new2(v * 0.55, 0.77, 0) * Angles(0, 0, v * 0.45),
			Colors.Jade,
			true
		)
	end

	object:gem("WorldBud", new2(0.1, 1.03, 0), 0.44, 0.73, Colors.Cream, true)
	object:ring("WorldHalo", new2(0, 0.2, -0.25), 1.32, 0.075, 0.1, Colors.Gold, 12)
end

return Wonders