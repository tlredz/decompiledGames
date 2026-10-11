local createVector = vector.create
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
local Neon = Enum.Material.Neon
return {
	add = function(callback, data)
		local function block(p, p2, cframe, p3, p4) -- 1 equivalent call inferred from this helper
			local v = callback(p, p2, cframe.Position, p3)
			v.CFrame = cframe
			local material

			if p4 then
				material = Neon
			else
				material = Enum.Material.Plastic
			end

			v.Material = material
			return v
		end

		local function ring(p, p2, p3, p4, p5, p6)
			for i = 0, p6 - 1 do
				local v = i * 3.141592653589793 * 2 / p6
				block( -- inferred equivalent call
					p,
					new(2 * p3 * math.tan(3.141592653589793 / p6), 0.085, 0.11),
					p2 * Angles(0, v, 0) * new2(0, 0, p3),
					p4,
					p5
				)
			end
		end

		ring("FloatingCrown", new2(0, 1.73, 0), 0.63, data.Trim, false, 8)

		for i = 0, 3 do
			local cframe = Angles(0, i * 3.141592653589793 / 2, 0)
			local cframe2 = cframe * new2(0, 2, 0.63)
			local accent = data.Accent
			local v = callback("CrownStar", createVector(0.17, 0.36, 0.17), cframe2.Position, accent)
			v.CFrame = cframe2
			v.Material = Neon
			local cframe3 = cframe * new2(0, -0.25, 1.95) * Angles(0, 0, 0.7853981633974483)
			local accent2 = data.Accent
			local v2 = callback("OrbitDiamond", createVector(0.24, 0.24, 0.24), cframe3.Position, accent2)
			v2.CFrame = cframe3
			v2.Material = Neon
			local cframe4 = cframe * new2(0, -0.02, 1.22) * Angles(0, 0, 0.7853981633974483)
			local trim = data.Trim
			local v3 = callback("ChestFrame", createVector(0.6, 0.6, 0.15), cframe4.Position, trim)
			v3.CFrame = cframe4
			v3.Material = Enum.Material.Plastic
			local cframe5 = cframe * new2(0, -0.02, 1.26) * Angles(0, 0, 0.7853981633974483)
			local accent3 = data.Accent
			local v4 = callback("Godheart", createVector(0.37, 0.37, 0.19), cframe5.Position, accent3)
			v4.CFrame = cframe5
			v4.Material = Neon

			if data.Godly == "Wings" then
				for _, v5 in { -1, 1 } do
					for j = 1, 3 do
						local cframe6 = cframe * new2(v5 * (j * 0.27 + 0.61), j * 0.22 + 0.1, 0.7) * Angles(0, 0, -v5 * (j * 0.1 + 0.28))
						local vector = new(0.2, 1.03 - j * 0.12, 0.2)
						local trim2 = data.Trim
						local v6 = callback("EmpyreanWing", vector, cframe6.Position, trim2)
						v6.CFrame = cframe6
						v6.Material = Enum.Material.Plastic
						local vector2 = new(0.065, 0.58 - j * 0.07, 0.22)
						local accent4 = data.Accent
						local v7 = callback("WingLight", vector2, cframe6.Position, accent4)
						v7.CFrame = cframe6
						v7.Material = Neon
					end
				end

				local cframe6 = cframe * new2(0, -0.7, 0.85)
				local accent4 = data.Accent
				local v5 = callback("RootRune", createVector(0.12, 0.55, 0.12), cframe6.Position, accent4)
				v5.CFrame = cframe6
				v5.Material = Neon
			else
				local cframe6 = cframe * new2(0, 0.95, 0.68) * Angles(0.22, 0, 0)
				local trim2 = data.Trim
				local v5 = callback("GenesisSpire", createVector(0.25, 0.74, 0.25), cframe6.Position, trim2)
				v5.CFrame = cframe6
				v5.Material = Enum.Material.Plastic
				local cframe7 = cframe * new2(0, 1.12, 0.75) * Angles(0.22, 0, 0)
				local accent4 = data.Accent
				local v6 = callback("SpireLight", createVector(0.11, 0.49, 0.11), cframe7.Position, accent4)
				v6.CFrame = cframe7
				v6.Material = Neon
			end
		end

		if data.Godly == "Wings" then
			ring("RoyalOrbit", new2(0, -0.3, 0), 1.68, data.Trim, false, 12)
			return
		end

		for _, v in { -0.62, 0.62 } do
			ring("GenesisOrbit", new2(0, -0.05, 0) * Angles(v, 0, v), 1.78, data.Trim, false, 16)
		end

		ring("LightOrbit", new2(0, -0.3, 0), 1.65, data.Accent, true, 12)
	end
}