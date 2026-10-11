local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
local fromRGB = Color3.fromRGB
return {
	face = function(p, p2, p3, data)
		local v = Angles(0, p2 * 3.141592653589793 / 2, 0) * new2(0, 0, -1)

		local function surface(p4, p5, p6, p7, p8, p9, value, value2, value3)
			local v2 = value2 or 0.02
			return p.part(p4, new(p7, p8, v2), v * new2(p5, p6, (value or 0) + v2 / 2) * Angles(0, 0, value3 or 0), p9)
		end

		for i = 0, 5 do
			if p3 == 1 then
				local top

				if i % 2 == 0 then
					top = data.Top
				else
					top = data.Bottom
				end

				local v2 = 0.06 or 0.02
				p.part(
					"RedStripe",
					new(0.33, 1.96, v2),
					v * new2((i + 0.5) * 0.33 + -0.99, 0, 0.015 + v2 / 2) * Angles(0, 0, 0),
					top
				)
			else
				local lerped = data.Bottom:Lerp(data.Top, (i + 0.5) / 6)
				local v2 = 0.06 or 0.02
				p.part(
					"GradientBand",
					new(1.98, 49 / 150, v2),
					v * new2(0, (i + 0.5) * 1.96 / 6 + -0.98, 0.015 + v2 / 2) * Angles(0, 0, 0),
					lerped
				)
			end
		end

		if data.Armor then
			for _, v2 in { -0.92, 0.92 } do
				local armor = data.Armor
				local v3 = nil or 0.02
				p.part("CornerArmor", new(0.12, 1.96, v3), v * new2(v2, 0, 0.004 + v3 / 2) * Angles(0, 0, 0), armor)

				for _, v4 in { -0.77, 0.77 } do
					local ember = data.Ember
					local v5 = 0.004 or 0.02
					p.part("Bolt", new(0.065, 0.065, v5), v * new2(v2, v4, 0 + v5 / 2) * Angles(0, 0, 0), ember)
				end
			end
		end

		local color = fromRGB(248, 244, 231)
		local v2 = 0.025 or 0.02
		p.part("WhiteLabel", new(1.98, 0.52, v2), v * new2(0, 0, 0.008 + v2 / 2) * Angles(0, 0, 0), color)

		for _, v3 in { -0.275, 0.275 } do
			local trim = data.Trim
			local v4 = nil or 0.02
			p.part("LabelTrim", new(1.98, 0.035, v4), v * new2(0, v3, 0.006 + v4 / 2) * Angles(0, 0, 0), trim)
		end

		local function ink(p4, p5, p6, p7, value)
			local color2 = fromRGB(24, 24, 30)
			local v3 = 0.004 or 0.02
			p.part(
				"TNTLetter",
				new(p6, p7, v3),
				v * new2(p4, p5, (value and 0.001 or 0 or 0) + v3 / 2) * Angles(0, 0, value or 0),
				color2
			)
		end

		for _, v3 in { -0.49, 0, 0.49 } do
			if v3 == 0 then
				local color2 = fromRGB(24, 24, 30)
				local v4 = 0.004 or 0.02
				p.part("TNTLetter", new(0.075, 0.36, v4), v * new2(-0.13, 0, 0 + v4 / 2) * Angles(0, 0, 0), color2)
				local color3 = fromRGB(24, 24, 30)
				local v5 = 0.004 or 0.02
				p.part("TNTLetter", new(0.075, 0.36, v5), v * new2(0.13, 0, 0 + v5 / 2) * Angles(0, 0, 0), color3)
				local color4 = fromRGB(24, 24, 30)
				local v6 = 0.004 or 0.02
				p.part("TNTLetter", new(0.075, 0.41, v6), v * new2(0, 0, 0.001 + v6 / 2) * Angles(0, 0, -0.62), color4)
			else
				local color2 = fromRGB(24, 24, 30)
				local v4 = 0.004 or 0.02
				p.part("TNTLetter", new(0.34, 0.08, v4), v * new2(v3, 0.14, 0 + v4 / 2) * Angles(0, 0, 0), color2)
				local color3 = fromRGB(24, 24, 30)
				local v5 = 0.004 or 0.02
				p.part("TNTLetter", new(0.085, 0.28, v5), v * new2(v3, -0.04, 0 + v5 / 2) * Angles(0, 0, 0), color3)
			end
		end
	end
}