local createVector = vector.create
local new = Vector3.new
local new2 = CFrame.new
local Angles = CFrame.Angles
return {
	add = function(callback, data)
		local function block(p, p2, cframe, p3, p4)
			local v = callback(p, p2, cframe.Position, p3)
			v.CFrame = cframe
			local material

			if p4 then
				material = Enum.Material.Neon
			else
				material = Enum.Material.Metal
			end

			v.Material = material
			return v
		end

		local function ring(p, p2, p3, p4, p5, p6)
			for i = 0, p6 - 1 do
				local vector = new(2 * p3 * math.tan(3.141592653589793 / p6), p5, p5)
				local cframe = p2 * Angles(0, i * 3.141592653589793 * 2 / p6, 0) * new2(0, 0, p3)
				local v = callback(p, vector, cframe.Position, p4)
				v.CFrame = cframe
				v.Material = Enum.Material.Metal
			end
		end

		local function gem(p, p2, p3, p4, p5)
			local vector = new(p3, p4, p3)
			local cframe = p2 * Angles(0, 0, 0.7853981633974483)
			local v = callback(p, vector, cframe.Position, p5)
			v.CFrame = cframe
			v.Material = Enum.Material.Neon
		end

		local frontier = data.Frontier

		for _, v in { -0.95, 0.95 } do
			ring("ShellCollar", new2(0, v, 0), 0.95, data.Trim, 0.13, 12)
		end

		for i = 0, 3 do
			local cframe = Angles(0, i * 3.141592653589793 / 2, 0)
			local cframe2 = cframe * new2(0, 0, 1.22) * Angles(0, 0, 0.7853981633974483)
			local trim = data.Trim
			local v = callback("HeartSetting", createVector(0.67, 0.67, 0.17), cframe2.Position, trim)
			v.CFrame = cframe2
			v.Material = Enum.Material.Metal
			local v2 = cframe * new2(0, 0, 1.33)
			local accent = data.Accent
			local cframe3 = v2 * Angles(0, 0, 0.7853981633974483)
			local v3 = callback("RealityHeart", createVector(0.38, 0.38, 0.38), cframe3.Position, accent)
			v3.CFrame = cframe3
			v3.Material = Enum.Material.Neon
		end

		if frontier == "Paradox" then
			for _, v in { -0.68, 0.68 } do
				local cframe = Angles(v, 0, v)

				for i = 0, 15 do
					if i % 4 == 0 then
						continue
					end

					local cframe2 = cframe * Angles(0, i * 3.141592653589793 / 8, 0) * new2(0, 0, 1.91)
					local trim = data.Trim
					local v2 = callback("FracturedPortal", createVector(0.6, 0.14, 0.19), cframe2.Position, trim)
					v2.CFrame = cframe2
					v2.Material = Enum.Material.Metal
					local accent = data.Accent
					local v3 = callback("PortalLight", createVector(0.42, 0.06, 0.21), cframe2.Position, accent)
					v3.CFrame = cframe2
					v3.Material = Enum.Material.Neon
				end
			end

			for i = 0, 3 do
				local cframe = Angles(0, i * 3.141592653589793 / 2 + 0.7853981633974483, 0)
				local cframe2 = cframe * new2(0, 0.15, 1.7) * Angles(0, 0, 0.2)
				local shell = data.Shell
				local v = callback("FloatingMonolith", createVector(0.28, 1.18, 0.32), cframe2.Position, shell)
				v.CFrame = cframe2
				v.Material = Enum.Material.Metal
				local v2 = cframe * new2(0, 0.5, 1.9)
				local accent = data.Accent
				local cframe3 = v2 * Angles(0, 0, 0.7853981633974483)
				local v3 = callback("MonolithGlyph", createVector(0.18, 0.18, 0.18), cframe3.Position, accent)
				v3.CFrame = cframe3
				v3.Material = Enum.Material.Neon
			end

			local cframe = new2(0, 2.1, 0)
			local accent = data.Accent
			local cframe2 = cframe * Angles(0, 0, 0.7853981633974483)
			local v = callback("ImpossibleCrown", createVector(0.37, 0.7, 0.37), cframe2.Position, accent)
			v.CFrame = cframe2
			v.Material = Enum.Material.Neon
		elseif frontier == "Zenith" then
			for i = 0, 5 do
				local cframe = Angles(0, i * 3.141592653589793 / 3, 0)

				for j = 1, 3 do
					local cframe2 = cframe * new2(0, j * 0.36 + 0.35, j * 0.3 + 0.78) * Angles(-0.3 - j * 0.12, 0, 0)
					local vector = new(0.28, 1.05 - j * 0.09, 0.2)
					local trim = data.Trim
					local v = callback("AscendantWing", vector, cframe2.Position, trim)
					v.CFrame = cframe2
					v.Material = Enum.Material.Metal
					local accent = data.Accent
					local v2 = callback("FeatherCore", createVector(0.075, 0.58, 0.23), cframe2.Position, accent)
					v2.CFrame = cframe2
					v2.Material = Enum.Material.Neon
				end
			end

			ring("OuterHalo", new2(0, 2.35, 0), 0.82, data.Trim, 0.11, 16)
			ring("InnerHalo", new2(0, 2.15, 0), 0.53, data.Accent, 0.09, 12)
			local cframe = new2(0, 2.32, 0)
			local accent = data.Accent
			local cframe2 = cframe * Angles(0, 0, 0.7853981633974483)
			local v = callback("ZenithStar", createVector(0.3, 0.3, 0.3), cframe2.Position, accent)
			v.CFrame = cframe2
			v.Material = Enum.Material.Neon
		elseif frontier == "Cataclysm" then
			for i = 0, 5 do
				local cframe = Angles(0, i * 3.141592653589793 / 3, 0)

				for j = 1, 3 do
					local cframe2 = cframe * new2(0, j * 0.44 + 0.6, 1.35 - j * 0.13) * Angles(j * 0.12 + 0.22, 0, 0)
					local vector = new(0.44 - j * 0.08, 0.68, 0.38 - j * 0.065)
					local trim = data.Trim
					local v = callback("CataclysmHorn", vector, cframe2.Position, trim)
					v.CFrame = cframe2
					v.Material = Enum.Material.Metal
					local cframe3 = cframe2 * new2(0, 0, -0.18)
					local accent = data.Accent
					local v2 = callback("MoltenVein", createVector(0.07, 0.48, 0.1), cframe3.Position, accent)
					v2.CFrame = cframe3
					v2.Material = Enum.Material.Neon
				end

				local cframe2 = cframe * new2(0, -0.72, 1.75) * Angles(-0.5, 0, 0)
				local shell = data.Shell
				local v = callback("ShatteredMantle", createVector(0.65, 0.55, 0.25), cframe2.Position, shell)
				v.CFrame = cframe2
				v.Material = Enum.Material.Metal
				local v2 = cframe * new2(0, -0.35, 2.05)
				local accent = data.Accent
				local cframe3 = v2 * Angles(0, 0, 0.7853981633974483)
				local v3 = callback("EmberFragment", createVector(0.17, 0.28, 0.17), cframe3.Position, accent)
				v3.CFrame = cframe3
				v3.Material = Enum.Material.Neon
			end

			ring("MagmaRift", new2(0, -0.45, 0) * Angles(0.13, 0, 0.13), 1.65, data.Accent, 0.12, 16)
		elseif frontier == "Worldheart" then
			for i = 0, 3 do
				local cframe = Angles(0, i * 3.141592653589793 / 2 + 0.7853981633974483, 0)

				for j = 0, 4 do
					local v = j / 4
					local v2 = math.sin(v * 3.141592653589793) * 0.55 + 1.3
					local cframe2 = cframe * new2(0, v * 2.55 + -0.7, v2) * Angles((v - 0.5) * -0.8, 0, 0)
					local trim = data.Trim
					local v3 = callback("WorldRib", createVector(0.19, 0.68, 0.24), cframe2.Position, trim)
					v3.CFrame = cframe2
					v3.Material = Enum.Material.Metal

					if j % 2 ~= 0 then
						continue
					end

					local v4 = cframe2 * new2(0, 0, -0.16)
					local accent = data.Accent
					local cframe3 = v4 * Angles(0, 0, 0.7853981633974483)
					local v5 = callback("OriginRune", createVector(0.16, 0.16, 0.16), cframe3.Position, accent)
					v5.CFrame = cframe3
					v5.Material = Enum.Material.Neon
				end
			end

			ring("EquatorialCrown", new2(0, -0.2, 0), 1.95, data.Trim, 0.12, 16)
			ring("CreationHalo", new2(0, 2.25, 0), 0.72, data.Trim, 0.12, 12)
			local cframe = new2(0, 2.25, 0)
			local accent = data.Accent
			local cframe2 = cframe * Angles(0, 0, 0.7853981633974483)
			local v = callback("FirstSun", createVector(0.43, 0.43, 0.43), cframe2.Position, accent)
			v.CFrame = cframe2
			v.Material = Enum.Material.Neon

			for i = 0, 7 do
				local v2 = Angles(0, i * 3.141592653589793 / 4, 0) * new2(0, 2.25, 0.68)
				local accent2 = data.Accent
				local cframe3 = v2 * Angles(0, 0, 0.7853981633974483)
				local v3 = callback("FirstSunRay", createVector(0.14, 0.25, 0.14), cframe3.Position, accent2)
				v3.CFrame = cframe3
				v3.Material = Enum.Material.Neon
			end
		end
	end
}