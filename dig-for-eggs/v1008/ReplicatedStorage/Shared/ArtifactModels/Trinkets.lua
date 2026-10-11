local createVector = vector.create
local Builder = require(script.Parent.Builder)
local Colors = Builder.Colors
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
local Trinkets = {}
Trinkets.Button = require(script.Parent.Padlock)

function Trinkets.CopperCoin(object)
	local cframe = Angles(1.5707963267948966, 0, 0)
	object:block("CoinCenter", createVector(1.25, 0.24, 1.25), new2(), Colors.Copper, true)
	object:ring("CoinRim", cframe, 0.85, 0.2, 0.3, Colors.Copper)
	object:block(
		"MintDiamond",
		createVector(0.42, 0.06, 0.42),
		new2(0, 0.2, 0) * Angles(0, 0.7853981633974483, 0),
		Colors.Gold
	)
end

function Trinkets.ToyCar(object)
	object:block("RedChassis", createVector(1.32, 0.4, 2.25), new2(0, -0.12, 0), Colors.Red, true)
	object:block("Cabin", createVector(1.1, 0.58, 1), new2(0, 0.37, 0.1), Colors.Blue)
	object:block("StuddedRoof", createVector(1.22, 0.2, 1.15), new2(0, 0.75, 0.1), Colors.Red, true)

	for _, v in { -0.78, 0.78 } do
		for _, v2 in { -0.7, 0.7 } do
			object:block("ToyWheel", createVector(0.28, 0.6, 0.6), new2(v, -0.27, v2), Colors.Dark)
			object:block("Hubcap", createVector(0.31, 0.22, 0.22), new2(v, -0.27, v2), Colors.Cream)
		end
	end

	for _, v in { -0.4, 0.4 } do
		object:block("Headlight", createVector(0.27, 0.18, 0.08), new2(v, -0.06, -1.16), Colors.Cream)
	end

	object:block("Bumper", createVector(1.36, 0.12, 0.12), new2(0, -0.28, -1.19), Colors.Iron)
end

function Trinkets.Horseshoe(object)
	for _, v in { -1, 1 } do
		object:block("IronArm", createVector(0.42, 0.22, 1.5), new2(v * 0.7, 0, -0.1), Colors.Iron, true)
		object:block(
			"RoundedHeel",
			createVector(0.55, 0.24, 0.5),
			new2(v * 0.5, 0, 0.73) * Angles(0, v * 0.5, 0),
			Colors.Iron
		)

		for i = -1, 1 do
			object:block("GoldenNail", createVector(0.16, 0.04, 0.16), new2(v * 0.7, 0.16, i * 0.45), Colors.Gold)
		end
	end

	object:block("HorseshoeToe", createVector(0.8, 0.24, 0.42), new2(0, 0, 0.92), Colors.Iron, true)
end

function Trinkets.PocketWatch(object)
	object:block("WatchCase", createVector(1.5, 1.6, 0.35), new2(), Colors.Gold, true)
	object:block("IvoryDial", createVector(1.22, 1.3, 0.08), new2(0, 0, 0.22), Colors.Cream)

	for i = 0, 11 do
		local v = i * 3.141592653589793 / 6
		object:block(
			"HourMark",
			createVector(0.07, 0.15, 0.05),
			new2(math.sin(v) * 0.49, math.cos(v) * 0.53, 0.28) * Angles(0, 0, -v),
			Colors.Copper
		)
	end

	object:beam("MinuteHand", createVector(0, 0, 0.33), createVector(0.28, 0.35, 0.33), 0.075, Colors.Dark)
	object:beam("HourHand", createVector(0, 0, 0.34), createVector(-0.23, 0.08, 0.34), 0.09, Colors.Dark)
	object:ring("WatchLoop", new2(0, 1.15, 0), 0.25, 0.1, 0.15, Colors.Gold, 8)
	object:block("Winder", createVector(0.25, 0.18, 0.25), new2(0, 0.86, 0), Colors.Copper, true)
end

function Trinkets.JadeScarab(object)
	object:block("GoldSetting", createVector(1.65, 0.24, 1.9), new2(0, -0.18, 0), Colors.Gold)

	for _, v in { -1, 1 } do
		object:block(
			"CarvedWing",
			createVector(0.67, 0.46, 1.4),
			new2(v * 0.38, 0.1, 0.16) * Angles(0, 0, v * -0.12),
			Colors.Jade,
			true
		)

		for i = 1, 3 do
			object:beam(
				"ScarabLeg",
				new(v * 0.5, -0.06, (i - 2) * 0.55),
				new(v * 1.03, -0.15, (i - 2) * 0.72),
				0.14,
				Colors.Gold
			)
		end
	end

	object:block("BeetleHead", createVector(0.8, 0.38, 0.5), new2(0, 0.08, -0.82), Colors.Jade, true)
	object:block("WingSeam", createVector(0.08, 0.1, 1.45), new2(0, 0.37, 0.15), Colors.Gold)
end

return Trinkets