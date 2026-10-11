local createVector = vector.create
local Parts = require(script.Parent.Parts)
return {
	build = function(p, p2, data)
		local v = 1.08 + p2 * 0.06
		local primaryPart = Parts.new(p, "Handle", createVector(0.3, 0.72, 0.32), CFrame.new(), data.Dark)
		p.PrimaryPart = primaryPart
		Parts.attachment(primaryPart, "GripSocket", createVector(0, 0, 0))
		Parts.attachment(primaryPart, "DrillSupportGrip", createVector(-0.8, -0.65, 0))
		Parts.new(p, "TopSocket", createVector(0.51, 0.26, 0.48), CFrame.new(0, 0.26, 0), data.Trim)
		Parts.new(p, "TopGrip", createVector(1.4, 0.3, 0.32), CFrame.new(0, 0.49, 0), data.Body)

		for _, v2 in { -0.73, 0.73 } do
			Parts.new(p, "GripCap", createVector(0.16, 0.42, 0.43), CFrame.new(v2, 0.49, 0), data.Edge)
		end

		Parts.new(p, "CrossHandle", createVector(1.85, 0.17, 0.24), CFrame.new(0, -0.65, 0), data.Trim)

		for _, v2 in { -0.8, 0.8 } do
			Parts.new(p, "SupportGrip", createVector(0.4, 0.3, 0.37), CFrame.new(v2, -0.65, 0), data.Dark)
		end

		Parts.new(p, "MotorHousing", Vector3.new(v, 1.17, 0.82), CFrame.new(0, -1.23, 0), data.Body)
		Parts.new(p, "BackPlate", Vector3.new(v - 0.15, 0.93, 0.08), CFrame.new(0, -1.23, 0.44), data.Trim)
		Parts.new(p, "FaceRecess", Vector3.new(v - 0.17, 0.91, 0.075), CFrame.new(0, -1.23, -0.445), data.Dark)
		Parts.new(p, "StuddedFace", Vector3.new(v - 0.27, 0.8, 0.09), CFrame.new(0, -1.23, -0.51), data.Body)

		for _, v2 in { -0.23, 0.23 } do
			for _, v3 in { -0.99, -1.46 } do
				Parts.new(p, "SquareStud", createVector(0.23, 0.23, 0.13), CFrame.new(v2, v3, -0.615), data.Edge)
			end
		end

		for _, v2 in { -0.66, -1.81 } do
			Parts.new(p, "HousingBand", Vector3.new(v + 0.09, 0.14, 0.92), CFrame.new(0, v2, 0), data.Trim)
		end

		for _, v2 in { -1, 1 } do
			Parts.new(
				p,
				"Shoulder",
				createVector(0.21, 0.31, 0.82),
				CFrame.new(v2 * (v / 2 + 0.095), -0.76, 0) * CFrame.Angles(0, 0, v2 < 0 and 3.141592653589793 or 0),
				data.Body,
				nil,
				"Wedge"
			)

			for i = 0, 2 do
				Parts.new(
					p,
					"CoolingVent",
					createVector(0.025, 0.055, 0.39),
					CFrame.new(v2 * (v / 2 + 0.012), -1.1 - i * 0.18, 0),
					data.Dark
				)
			end
		end

		return primaryPart
	end
}