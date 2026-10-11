local createVector = vector.create
local v = { 1.2, 1.95, 2.25, 2.05, 1.55, 0.9 }
return {
	add = function(callback, data)
		local accent = data.Accent
		local neon

		if data.Glow >= 2 then
			neon = Enum.Material.Neon
		else
			neon = Enum.Material.Plastic
		end

		local function block(p, data2, cframe, p2) -- 5 equivalent calls inferred from this helper
			local v2 = callback(p, data2, cframe.Position, accent)
			local material = p2 or Enum.Material.Plastic
			v2.CFrame = cframe
			v2.Material = material
			return v2
		end

		local detail = data.Detail

		for i = 0, 3 do
			local cframe = CFrame.Angles(0, i * 3.141592653589793 / 2, 0)

			if data.Inset then
				for _, v2 in { -1, 1 } do
					local inset = data.Inset
					local cframe2 = cframe * CFrame.new(v2 * 0.58, -0.2, 1.17) * CFrame.Angles(0, 0, v2 * 3.141592653589793 / 4)
					block(inset, createVector(0.18, 0.3, 0.04), cframe2, neon) -- inferred equivalent call
				end
			end

			local function front(p, data2, p2, p3, value, p4)
				local v2 = value or 0
				local midpoint = (data2.Y * math.abs((math.cos(v2))) + data2.X * math.abs((math.sin(v2)))) / 2
				local v3 = 0

				for j = math.clamp(math.floor((p3 - midpoint + 1.32) / 0.44) + 1, 1, #v), math.clamp(
					math.floor((p3 + midpoint + 1.32) / 0.44) + 1,
					1,
					#v
				) do
					v3 = math.max(v3, v[j])
				end

				return block( -- inferred equivalent call
					p,
					data2,
					cframe * CFrame.new(p2, p3, v3 / 2 + data2.Z * 0.4) * CFrame.Angles(0, 0, v2),
					p4
				)
			end

			if detail == "Speckles" then
				front("ClaySpot", createVector(0.28, 0.22, 0.09), 0.4, -0.35, 0.1)
				front("ClaySpot", createVector(0.28, 0.22, 0.09), -0.4, 0, 0.1)
				front("ClaySpot", createVector(0.28, 0.22, 0.09), 0.4, 0.35, 0.1)
			elseif detail == "Leaves" then
				front("Vine", createVector(0.12, 1.35, 0.12), 0, 0, 0.12)

				for _, v2 in { -1, 1 } do
					front("Leaf", createVector(0.52, 0.22, 0.16), v2 * 0.22, v2 * 0.25, v2 * 0.55)
				end
			elseif detail == "Bands" or detail == "Ribs" then
				front("Band", createVector(1.05, 0.12, 0.12), 0, -0.36)
				front("Band", createVector(1.05, 0.12, 0.12), 0, 0)
				front("Band", createVector(1.05, 0.12, 0.12), 0, 0.36)

				if detail == "Ribs" then
					front("Spine", createVector(0.17, 1.4, 0.14), 0, 0)
				end
			elseif detail == "Gems" or detail == "Crystals" then
				front("Gem", createVector(0.48, 0.48, 0.18), 0, -0.05, 0.7853981633974483, neon)

				if detail == "Crystals" then
					local cframe2 = cframe * CFrame.new(0, 1.24, 0.48) * CFrame.Angles(0.2, 0, 0)
					block("CrownCrystal", createVector(0.24, 0.65, 0.24), cframe2, neon) -- inferred equivalent call
				end
			elseif detail == "Cracks" then
				front("LavaFissure", createVector(0.12, 0.52, 0.1), 0, -0.34, 0.4, neon)
				front("LavaFissure", createVector(0.12, 0.52, 0.1), 0.12, 0, -0.4, neon)
				front("LavaFissure", createVector(0.12, 0.52, 0.1), 0, 0.34, 0.4, neon)
			elseif detail == "Runes" then
				for _, v2 in { -1, 1 } do
					front("Rune", createVector(0.13, 0.75, 0.1), v2 * 0.25, 0, v2 * 0.55, neon)
				end

				front("RuneCore", createVector(0.24, 0.24, 0.15), 0, 0.33, 0.7853981633974483, neon)
			elseif detail == "Stars" then
				front("Star", createVector(0.16, 0.64, 0.12), 0, 0, 0, neon)
				front("Star", createVector(0.64, 0.16, 0.12), 0, 0, 0, neon)
				front("Stardust", createVector(0.17, 0.17, 0.1), 0.3, 0.5, 0.7853981633974483, neon)
			elseif detail == "Crown" then
				front("GoldSeal", createVector(0.42, 0.42, 0.16), 0, 0, 0.7853981633974483, neon)
				local v2 = cframe * CFrame.new(0, 1.25, 0.48)
				block("Crown", createVector(0.65, 0.15, 0.14), v2) -- inferred equivalent call
				local cframe2 = cframe * CFrame.new(0, 1.45, 0.48)
				block("CrownPoint", createVector(0.18, 0.42, 0.18), cframe2, neon) -- inferred equivalent call
			end
		end
	end
}