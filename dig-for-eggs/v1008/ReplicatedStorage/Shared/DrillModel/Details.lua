local createVector = vector.create
local Parts = require(script.Parent.Parts)
local Neon = Enum.Material.Neon
return {
	build = function(p, p2, data)
		if p2 == 1 then
			for i = -1, 1 do
				Parts.new(
					p,
					"HazardStripe",
					createVector(0.14, 0.28, 0.025),
					CFrame.new(i * 0.23, -1.23, 0.49) * CFrame.Angles(0, 0, -0.35),
					data.Dark
				)
			end
		elseif p2 == 2 then
			for _, v in { -0.73, 0.73 } do
				Parts.new(p, "TitaniumArmor", createVector(0.22, 0.95, 0.91), CFrame.new(v, -1.2, 0), data.Edge)
				Parts.new(p, "ArmorInset", createVector(0.235, 0.62, 0.52), CFrame.new(v, -1.2, 0), data.Trim)
				Parts.new(p, "PowerIndicator", createVector(0.25, 0.32, 0.13), CFrame.new(v, -1.2, -0.33), data.Glow)
			end
		elseif p2 == 3 then
			for _, v in { -0.78, 0.78 } do
				Parts.new(p, "PlasmaCell", createVector(0.23, 0.77, 0.26), CFrame.new(v, -1.2, 0), data.Glow, Neon)

				for _, v2 in { -0.75, -1.65 } do
					Parts.new(p, "CellCap", createVector(0.42, 0.18, 0.48), CFrame.new(v, v2, 0), data.Edge)
				end

				Parts.new(p, "CellGuard", createVector(0.14, 1.15, 0.56), CFrame.new(v * 1.24, -1.2, 0.04), data.Trim)
			end

			Parts.new(
				p,
				"PlasmaCrest",
				createVector(0.33, 0.27, 0.1),
				CFrame.new(0, -1.22, -0.65) * CFrame.Angles(0, 0, 0.7853981633974483),
				data.Glow,
				Neon
			)
		end
	end
}