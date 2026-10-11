local createVector = vector.create
local Builder = require(script.Parent.Builder)
local Colors = Builder.Colors
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
local Neon = Enum.Material.Neon
local Relics = {}

function Relics.SunIdol(object)
	object:block("TempleFoot", createVector(1.75, 0.24, 1), new2(0, -1, 0), Colors.Copper, true)
	object:block("IdolPillar", createVector(0.6, 0.9, 0.6), new2(0, -0.5, 0), Colors.Gold, true)
	object:ring("SunDisk", new2(0, 0.45, 0), 0.67, 0.24, 0.34, Colors.Gold)
	object:block("SunFace", createVector(0.93, 0.93, 0.32), new2(0, 0.45, 0), Colors.Gold, true)

	for i = 1, 8 do
		local v = i * 3.141592653589793 / 4
		object:block(
			"SunRay",
			createVector(0.18, 0.4, 0.26),
			new2(math.sin(v) * 1.03, math.cos(v) * 1.03 + 0.45, 0) * Angles(0, 0, -v),
			Colors.Cream,
			false,
			Neon
		)
	end

	for _, v in { -1, 1 } do
		object:block("IdolEye", createVector(0.17, 0.12, 0.06), new2(v * 0.22, 0.52, 0.2), Colors.Dark)
	end

	object:block("IdolMouth", createVector(0.28, 0.09, 0.06), new2(0, 0.22, 0.2), Colors.Copper)
end

function Relics.PhoenixFeather(object)
	object:beam("GoldQuill", createVector(-0.42, -1.1, 0), createVector(0.35, 1.12, 0), 0.15, Colors.Gold)

	for i = 1, 6 do
		local v = i * 0.26 + -0.6
		local v2 = i * 0.09 + -0.28
		local v3 = math.sin(i / 7 * 3.141592653589793) * 0.55 + 0.18

		for _, v4 in { -1, 1 } do
			local vector = new(v3, 0.27, 0.23)
			local v5 = new2(v2 + v4 * v3 * 0.45, v, 0) * Angles(0, 0, v4 * -0.55)
			local v6

			if i < 4 then
				v6 = Colors.Red
			else
				v6 = Colors.Gold
			end

			object:block("FeatherBarb", vector, v5, v6, true)
		end
	end

	object:gem("BurningTip", new2(0.37, 1.18, 0), 0.3, 0.6, Colors.Cream, true)
end

function Relics.EmberHeart(object)
	for _, v in { -1, 1 } do
		object:block("MoltenLobe", createVector(0.95, 0.85, 0.7), new2(v * 0.43, 0.45, 0), Colors.Red, true, Neon)
		object:block(
			"ObsidianPlate",
			createVector(0.3, 0.8, 0.88),
			new2(v * 0.94, 0.3, 0) * Angles(0, 0, v * -0.25),
			Colors.Dark,
			true
		)
		object:block("HeartCasing", createVector(0.8, 0.21, 0.84), new2(v * 0.47, 0.96, 0), Colors.Dark, true)
	end

	object:block(
		"HeartBody",
		createVector(1.4, 0.6, 0.74),
		new2(0, -0.15, 0),
		Color3.fromRGB(255, 119, 35),
		false,
		Neon
	)
	object:block(
		"HeartPoint",
		createVector(0.73, 0.73, 0.65),
		new2(0, -0.59, 0) * Angles(0, 0, 0.7853981633974483),
		Colors.Red,
		false,
		Neon
	)
	object:block(
		"CoreCrack",
		createVector(0.11, 1.35, 0.08),
		new2(0.04, 0.12, 0.43) * Angles(0, 0, -0.16),
		Colors.Cream,
		false,
		Neon
	)
end

function Relics.DragonSkull(object)
	object:block("SkullCranium", createVector(1.55, 0.95, 1.4), new2(0, 0.1, 0), Colors.Bone, true)
	object:block("LongSnout", createVector(1.06, 0.52, 1.25), new2(0, -0.13, 1), Colors.Bone, true)
	object:block("LowerJaw", createVector(1.18, 0.18, 1.6), new2(0, -0.72, 0.82), Colors.Copper)

	for _, v in { -1, 1 } do
		object:block("DarkEyeSocket", createVector(0.1, 0.4, 0.53), new2(v * 0.8, 0.05, 0.3), Colors.Dark)
		object:block("DragonEye", createVector(0.12, 0.13, 0.23), new2(v * 0.86, 0.04, 0.3), Colors.Jade, false, Neon)
		object:gem("SweptHorn", new2(v * 0.75, 0.72, -0.42) * Angles(-0.65, 0, v * -0.45), 0.34, 1, Colors.Cream)

		for i = 1, 3 do
			object:block("Fang", createVector(0.16, 0.38, 0.17), new2(v * 0.47, -0.5, i * 0.32 + 0.48), Colors.Cream)
		end

		object:block("Nostril", createVector(0.19, 0.12, 0.06), new2(v * 0.28, -0.13, 1.65), Colors.Dark)
	end
end

function Relics.AstralOrrery(object)
	object:block("ObservatoryBase", createVector(1.45, 0.22, 1.45), new2(0, -1.1, 0), Colors.Dark, true)
	object:block("BrassSpindle", createVector(0.23, 1.2, 0.23), new2(0, -0.46, 0), Colors.Gold)
	object:ring("Equator", new2(0, 0.35, 0) * Angles(1.5707963267948966, 0, 0), 1.03, 0.1, 0.1, Colors.Gold, 12)
	object:ring("Meridian", new2(0, 0.35, 0) * Angles(0, 0, 0.5), 1.08, 0.1, 0.1, Colors.Gold, 12)
	object:gem("CentralStar", new2(0, 0.35, 0), 0.55, 0.8, Colors.Cyan, true)
	object:gem("Moon", new2(0.85, 0.4, 0.55), 0.25, 0.35, Colors.Pink)
end

function Relics.CometShard(object)
	object:block("MeteorCrust", createVector(1.25, 0.5, 1), new2(0, -0.56, 0), Colors.Dark, true)
	object:gem("CometCrystal", new2(0, 0.15, 0) * Angles(0, 0, -0.3), 0.84, 2, Colors.Blue)
	object:gem("FrozenCore", new2(0.1, 0.2, 0.5) * Angles(0, 0, -0.3), 0.28, 1.7, Colors.Cyan, true)

	for i = 1, 3 do
		object:block(
			"FrozenStreak",
			new(0.12, i * 0.2 + 0.9, 0.14),
			new2(i * 0.35 + -0.45, i * 0.08 + 1.06, -0.24) * Angles(0, 0, -0.5),
			Colors.Cyan,
			false,
			Neon
		)
	end
end

return Relics