local createVector = vector.create
local Builder = require(script.Parent.Builder)
local Colors = Builder.Colors
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
local Frontier = {}

function Frontier.ParadoxEngine(object)
	object:gem("ImpossibleCore", new2(), 0.5, 0.8, Colors.Purple, true)

	for _, v in { -0.7, 0.7 } do
		object:ring("BrokenReality", Angles(v, 0, v), 1.15, 0.14, 0.18, Colors.Cyan, 8)
	end

	for i = 0, 3 do
		object:block(
			"FloatingPillar",
			createVector(0.3, 1.6, 0.3),
			Angles(0, i * 3.141592653589793 / 2, 0) * new2(0, 0, 1.3),
			Colors.Dark,
			true
		)
	end
end

function Frontier.ZenithDiadem(object)
	object:ring("Crown", Angles(1.5707963267948966, 0, 0), 0.85, 0.15, 0.24, Colors.Gold, 12)

	for i = 0, 5 do
		local cframe = Angles(0, i * 3.141592653589793 / 3, 0)
		object:block(
			"CrownWing",
			createVector(0.2, 1.1, 0.18),
			cframe * new2(0, 0.5, 0.85) * Angles(-0.3, 0, 0),
			Colors.Cream,
			true
		)
		object:gem("CrownJewel", cframe * new2(0, 1.12, 1), 0.18, 0.3, Colors.Purple, true)
	end

	object:gem("ZenithHeart", new2(0, 0.6, 0), 0.4, 0.6, Colors.Cyan, true)
end

function Frontier.OriginAnvil(object)
	object:block("ObsidianFoot", createVector(1.3, 0.3, 0.9), new2(0, -0.6, 0), Colors.Dark, true)
	object:block("MoltenStem", createVector(0.6, 0.7, 0.65), new2(0, -0.15, 0), Colors.Red, false, Enum.Material.Neon)
	object:block("WorldForge", createVector(1.8, 0.4, 0.9), new2(0, 0.4, 0), Colors.Dark, true)
	object:block("ForgeHorn", createVector(0.8, 0.25, 0.5), new2(1.2, 0.5, 0) * Angles(0, 0, 0.12), Colors.Gold)
	object:gem("CreationSpark", new2(0, 1, 0), 0.4, 0.6, Colors.Gold, true)
end

function Frontier.FirstStar(object)
	object:gem("FirstLight", new2(), 0.65, 0.8, Colors.Gold, true)

	for i = 0, 7 do
		object:gem("SolarRay", Angles(0, 0, i * 3.141592653589793 / 4) * new2(0, 0.95, 0), 0.2, 0.65, Colors.Red, true)
	end

	object:ring("OriginOrbit", Angles(0.55, 0.3, 0), 1.45, 0.12, 0.18, Colors.Gold, 16)
end

return Frontier