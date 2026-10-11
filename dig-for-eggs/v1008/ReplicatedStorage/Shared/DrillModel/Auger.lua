local createVector = vector.create
local Parts = require(script.Parent.Parts)
return {
	build = function(p, p2, data)
		local v = 1.6 + p2 * 0.065
		local v2 = 0.46 + p2 * 0.026
		Parts.ring(p, "ChuckCollar", -1.93, v2 + 0.065, 0.18, data.Edge)
		Parts.ring(p, "Chuck", -2.065, v2, 0.13, data.Trim)
		Parts.ring(p, "Rotor", -2.16, v2 * 0.67, 0.11, data.Dark, nil, true)

		for i = 0, 11 do
			local v3 = i / 12
			Parts.ring(
				p,
				"AugerCore",
				-2.23 - v3 * v,
				v2 * 0.61 * (1 - v3) + 0.025,
				v / 12 + 0.025,
				data.Trim,
				nil,
				true
			)
		end

		for i = 0, 1 do
			for j = 0, 19 do
				local v3 = j / 20
				local v4 = v3 * 3.141592653589793 * 3.4 + i * 3.141592653589793
				local v5 = v2 * (1 - v3) + 0.055
				local v6 = v5 * 0.65
				local v7 = v5 - v6 / 2
				local v8 = v7 * 3.141592653589793 * 3.4 / 20
				local v9 = math.atan(v / 20 / v8)
				Parts.new(
					p,
					"CuttingFlute",
					Vector3.new(v6, 0.075, math.sqrt(v8 ^ 2 + (v / 20) ^ 2) * 1.17),
					CFrame.new(math.cos(v4) * v7, -2.23 - v3 * v, math.sin(v4) * v7) * CFrame.Angles(0, -v4, 0) * CFrame.Angles(v9, 0, 0),
					data.Edge,
					nil,
					nil,
					true
				)
			end
		end

		for i = 0, 3 do
			Parts.new(
				p,
				"CuttingTip",
				createVector(0.1, 0.3, 0.1),
				CFrame.new(0, -2.23 - v, 0) * CFrame.Angles(0, i * 3.141592653589793 / 2, 3.141592653589793),
				data.Edge,
				nil,
				"Wedge",
				true
			)
		end
	end
}