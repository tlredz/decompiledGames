local createVector = vector.create
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
local fromRGB = Color3.fromRGB
local color = fromRGB(150, 96, 48)
local color2 = fromRGB(88, 56, 32)
local color3 = fromRGB(30, 43, 48)
local color4 = fromRGB(157, 176, 184)
local color5 = fromRGB(229, 232, 212)
local color6 = fromRGB(224, 149, 66)
local color7 = fromRGB(134, 226, 107)
local color8 = fromRGB(83, 236, 228)

local function scope(data, cframe, p, color9)
	data.part("ScopeGlass", new(p, p, 0.06), cframe, color3, Enum.PartType.Ball)
	data.ring("ScopeRim", cframe * new2(0, 0, -0.045), p * 0.48, 0.045, color4, 12)
	data.ring("ScopeGrid", cframe * new2(0, 0, -0.065), p * 0.3, 0.018, color9, 12)
	local pointToWorldSpace = cframe:PointToWorldSpace(createVector(0, 0, -0.09))
	data.beam(
		"RadarSweep",
		pointToWorldSpace,
		cframe:PointToWorldSpace((new(p * 0.26, p * 0.25, -0.09))),
		0.035,
		color9,
		Enum.Material.Neon
	)
	data.part(
		"RadarBlip",
		createVector(0.055, 0.055, 0.035),
		cframe * new2(-p * 0.21, p * 0.1, -0.09),
		color9,
		nil,
		Enum.Material.Neon
	)
end

local function dish(data, cframe, p, p2)
	local v

	if p2 == 1 then
		v = color6
	elseif p2 == 2 then
		v = color5
	else
		v = color8
	end

	if p2 == 1 then
		for i = -2, 2 do
			local v2 = i * p * 0.36
			local v3 = math.sqrt(p * p - v2 * v2) * 2
			local part = data.part
			local vector = new(p * 0.3, v3, 0.12)
			local v4 = cframe * new2(v2, 0, 0.06)
			local v5

			if i % 2 == 0 then
				v5 = color
			else
				v5 = color2
			end

			part("WoodDishSlat", vector, v4, v5, nil, Enum.Material.Wood)
		end
	else
		local part = data.part
		local vector = new(p * 2, p * 2, 0.32)
		local v2 = cframe * new2(0, 0, 0.05)
		local v3

		if p2 == 2 then
			v3 = color5
		else
			v3 = color4
		end

		part("DishShell", vector, v2, v3, Enum.PartType.Ball)
		data.part("DishBowl", new(p * 1.82, p * 1.82, 0.12), cframe * new2(0, 0, -0.13), color3, Enum.PartType.Ball)
		data.ring("InnerReflector", cframe * new2(0, 0, -0.21), p * 0.57, 0.04, color4, 12)
	end

	data.ring("DishRim", cframe * new2(0, 0, -0.11), p, p2 == 1 and 0.055 or 0.085, v, 16)
	local pointToWorldSpace = cframe:PointToWorldSpace((new(0, 0, -p * 0.7)))

	for i = 0, 2 do
		local v2 = i * 2 * 3.141592653589793 / 3 + 1.5707963267948966
		local beam = data.beam
		local pointToWorldSpace2 = cframe:PointToWorldSpace((new(math.cos(v2) * p * 0.83, math.sin(v2) * p * 0.83, -0.13)))
		local v3

		if p2 == 1 then
			v3 = color6
		else
			v3 = color4
		end

		beam("ReceiverStrut", pointToWorldSpace2, pointToWorldSpace, 0.055, v3)
	end

	data.part("Receiver", createVector(0.18, 0.18, 0.29), cframe * new2(0, 0, -p * 0.7), v)

	if p2 == 3 then
		data.part(
			"ReceiverBeacon",
			createVector(0.11, 0.11, 0.05),
			cframe * new2(0, 0, -p * 0.7 - 0.16),
			color8,
			nil,
			Enum.Material.Neon
		)
	end
end

local function starter(data)
	data.part("WoodenConsole", createVector(1.35, 0.74, 0.9), new2(0, -0.39, 0), color, nil, Enum.Material.Wood)

	for _, v in { -0.6, 0.6 } do
		data.part("WoodEdge", createVector(0.13, 0.79, 0.95), new2(v, -0.39, 0), color2, nil, Enum.Material.Wood)
		data.part("WoodFoot", createVector(0.2, 0.16, 1.12), new2(v, -0.84, 0.03), color2, nil, Enum.Material.Wood)
	end

	scope(data, new2(-0.16, -0.35, -0.48), 0.59, color7)

	for _, v in { -0.2, -0.48 } do
		data.cylinder("BrassKnob", new2(0.43, v, -0.5) * Angles(1.5707963267948966, 0, 0), 0.07, 0.12, color6)
	end

	data.part("WoodMast", createVector(0.2, 0.76, 0.2), new2(0, 0.24, 0.15), color2, nil, Enum.Material.Wood)
	dish(data, new2(0, 0.83, 0.14) * Angles(-0.2792526803190927, 0, 0), 0.67, 1)
	data.beam("BentAerial", createVector(0.56, 0, 0.3), createVector(0.7, 0.77, 0.3), 0.05, color6)
end

local function survey(data)
	for i = 0, 2 do
		local v = i * 2 * 3.141592653589793 / 3
		local vector = new(math.sin(v) * 0.9, -1.04, math.cos(v) * 0.84)
		data.beam("TripodLeg", createVector(0, -0.42, 0), vector, 0.18, color4, Enum.Material.Metal)
		data.part("TripodFoot", createVector(0.37, 0.15, 0.37), new2(vector), color3)
	end

	data.part("SurveyConsole", createVector(1.5, 0.76, 0.94), new2(0, -0.25, 0), color6)
	data.part("FacePlate", createVector(1.31, 0.63, 0.07), new2(0, -0.24, -0.5), color5)
	scope(data, new2(-0.2, -0.21, -0.56), 0.54, color7)

	for i = 1, 3 do
		data.part("Readout", createVector(0.26, 0.045, 0.04), new2(0.41, -0.04 - i * 0.12, -0.57), color3)
	end

	data.part("MastFork", createVector(0.92, 0.15, 0.23), new2(0, 0.32, 0.19), color3)

	for _, v in { -0.42, 0.42 } do
		data.part("DishYoke", createVector(0.14, 0.53, 0.23), new2(v, 0.56, 0.19), color4)
	end

	dish(data, new2(0, 1.15, 0.1) * Angles(-0.29670597283903605, 0, 0), 0.91, 2)
	data.cylinder("AntennaSocket", new2(0.66, 0.21, 0.27), 0.1, 0.18, color3)
	data.beam("TelescopicAerial", createVector(0.66, 0.26, 0.27), createVector(0.66, 1.15, 0.27), 0.045, color4)
end

local function advanced(data)
	for _, v in { -1, 1 } do
		for _, v2 in { -1, 1 } do
			local vector = new(v * 0.92, -1.04, v2 * 0.63)
			data.beam("ArmoredOutrigger", new(v * 0.51, -0.47, v2 * 0.26), vector, 0.17, color4)
			data.part("OutriggerBoot", createVector(0.45, 0.16, 0.42), new2(vector), color3)
		end
	end

	data.part("ScannerChassis", createVector(1.72, 0.65, 1.12), new2(0, -0.37, 0), color3)
	data.part("IvoryArmor", createVector(1.8, 0.18, 1.15), new2(0, -0.02, 0), color5)
	scope(data, new2(-0.29, -0.35, -0.59), 0.56, color8)

	for i = 1, 3 do
		data.part(
			"ScanReadout",
			new(0.36 - i * 0.055, 0.055, 0.06),
			new2(0.41, -0.14 - i * 0.12, -0.6),
			color8,
			nil,
			Enum.Material.Neon
		)
	end

	data.cylinder("RotatingGimbal", new2(0, 0.24, 0.18), 0.39, 0.3, color6, Enum.Material.Metal)

	for _, v in { -0.49, 0.49 } do
		data.part("GimbalArm", createVector(0.15, 0.8, 0.24), new2(v, 0.56, 0.17), color5)
	end

	dish(data, new2(0, 1.25, 0.1) * Angles(-0.2792526803190927, 0, 0), 1.04, 3)

	for _, v in { -1, 1 } do
		local v2 = new2(v * 1.16, 0.68, 0.12) * Angles(0, v * 0.3839724354387525, v * -0.20943951023931956)
		data.part("SideArrayMount", createVector(0.76, 0.12, 0.16), new2(v * 0.9, 0.64, 0.2), color6)
		data.part("SideArray", createVector(0.54, 0.92, 0.14), v2, color5)
		data.part("ArrayInset", createVector(0.43, 0.78, 0.06), v2 * new2(0, 0, -0.1), color3)

		for i = 1, 3 do
			data.part("ArrayReceiver", createVector(0.32, 0.12, 0.035), v2 * new2(0, i * 0.2 + -0.41, -0.15), color4)
		end

		data.beam("TwinAerial", new(v * 0.66, 0.11, 0.43), new(v * 0.86, 1.69, 0.43), 0.055, color4)
		data.part(
			"AerialBeacon",
			createVector(0.09, 0.12, 0.09),
			new2(v * 0.86, 1.73, 0.43),
			color8,
			nil,
			Enum.Material.Neon
		)
	end
end

return {
	build = function(p, p2)
		({ starter, survey, advanced })[p2](p)
	end
}