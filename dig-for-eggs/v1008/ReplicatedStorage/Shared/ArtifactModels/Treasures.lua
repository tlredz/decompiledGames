local createVector = vector.create
local Builder = require(script.Parent.Builder)
local Colors = Builder.Colors
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
local Treasures = {}

function Treasures.AmethystCluster(object)
	object:block("RockBed", createVector(2, 0.35, 1.6), new2(0, -0.68, 0), Colors.Iron, true)
	object:gem("TallAmethyst", new2(0, 0.1, 0), 0.65, 1.85, Colors.Purple)
	object:gem("LeaningAmethyst", new2(-0.65, -0.05, 0.14) * Angles(0, 0, 0.45), 0.48, 1.15, Colors.Pink)
	object:gem("SideAmethyst", new2(0.62, -0.12, 0.1) * Angles(0, 0, -0.4), 0.5, 1.25, Colors.Purple)
	object:gem("FrontCrystal", new2(0.15, -0.4, 0.65) * Angles(0.3, 0, 0), 0.38, 0.65, Colors.Pink)
end

function Treasures.SapphireGeode(object)
	object:block("RockBack", createVector(1.7, 1.85, 0.55), new2(0, 0, -0.2), Colors.Iron, true)
	object:ring("BrokenRockRim", new2(0, 0, 0.1), 0.95, 0.38, 0.65, Colors.Dark, 8)
	object:block("BlueCavity", createVector(1.2, 1.25, 0.15), new2(0, 0, 0.17), Color3.fromRGB(19, 60, 143))

	for i = 1, 5 do
		local v = i * 1.3
		local v2 = new2(math.sin(v) * 0.48, math.cos(v) * 0.5, 0.46) * Angles(1.5707963267948966, 0, v)
		local v3

		if i % 2 == 0 then
			v3 = Colors.Cyan
		else
			v3 = Colors.Blue
		end

		object:gem("GeodeCrystal", v2, 0.28, 0.6, v3)
	end
end

function Treasures.FossilShell(object)
	object:block("FossilStone", createVector(2, 1.85, 0.45), new2(0, 0, -0.18), Colors.Copper, true)
	local v = createVector(0, 0, 0.2)

	for i = 1, 18 do
		local v2 = i * 0.5
		local v3 = i * 0.045 + 0.07
		local vector = new(math.cos(v2) * v3, math.sin(v2) * v3, 0.22)
		object:beam("ShellSpiral", v, vector, 0.19, Colors.Bone)
		v = vector
	end

	object:block("ShellLip", createVector(0.35, 0.44, 0.21), new2(v) * Angles(0, 0, 0.8), Colors.Cream)
end

function Treasures.RubyChalice(object)
	object:block("ChaliceFoot", createVector(1.3, 0.2, 1.3), new2(0, -0.94, 0), Colors.Gold, true)
	object:block("ChaliceStem", createVector(0.3, 0.95, 0.3), new2(0, -0.42, 0), Colors.Gold)
	object:block("CupBowl", createVector(1, 0.35, 1), new2(0, 0.15, 0), Colors.Gold)

	for _, v in { -1, 1 } do
		object:block("CupWall", createVector(1.45, 0.72, 0.17), new2(0, 0.59, v * 0.64), Colors.Gold, true)
		object:block("CupWall", createVector(0.17, 0.72, 1.12), new2(v * 0.64, 0.59, 0), Colors.Gold)
		object:block(
			"RubySeal",
			createVector(0.4, 0.4, 0.17),
			new2(0, 0.6, v * 0.79) * Angles(0, 0, 0.7853981633974483),
			Colors.Red
		)
	end

	object:block("WineDarkInterior", createVector(1.08, 0.06, 1.08), new2(0, 0.36, 0), Colors.Dark)
end

function Treasures.RoyalCrown(object)
	for i = 0, 3 do
		local v = Angles(0, i * 3.141592653589793 / 2, 0) * new2(0, 0, 0.85)
		object:block("CrownBand", createVector(1.8, 0.45, 0.2), v, Colors.Gold, true)

		for _, v2 in { -0.62, 0, 0.62 } do
			object:block(
				"CrownPoint",
				new(0.22, v2 == 0 and 0.85 or 0.55, 0.22),
				v * new2(v2, 0.52, 0),
				Colors.Gold,
				true
			)
		end

		local v2 = v * new2(0, 0.02, 0.18) * Angles(0, 0, 0.7853981633974483)
		local v3

		if i % 2 == 0 then
			v3 = Colors.Red
		else
			v3 = Colors.Blue
		end

		object:block("RoyalJewel", createVector(0.32, 0.32, 0.12), v2, v3)
	end
end

function Treasures.PrismKey(object)
	object:ring("KeyBow", new2(0, 0.73, 0), 0.57, 0.22, 0.27, Colors.Gold, 8)
	object:block("KeyShaft", createVector(0.24, 1.8, 0.27), new2(0, -0.48, 0), Colors.Gold, true)
	object:block("KeyTooth", createVector(0.6, 0.2, 0.27), new2(0.26, -1.04, 0), Colors.Gold)
	object:block("KeyTooth", createVector(0.6, 0.2, 0.27), new2(0.26, -1.33, 0), Colors.Gold)
	object:gem("Prism", new2(0, 0.73, 0), 0.47, 0.66, Colors.Cyan, true)

	for _, v in { -1, 1 } do
		object:block(
			"PrismInset",
			createVector(0.1, 0.6, 0.3),
			new2(v * 0.2, 0.73, 0),
			Colors.Pink,
			false,
			Enum.Material.Neon
		)
	end
end

return Treasures