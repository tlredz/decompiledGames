local createVector = vector.create
local color = Color3.fromRGB(255, 199, 62)
local color2 = Color3.fromRGB(255, 244, 186)

local function part(parent, name, color3, material) -- 3 equivalent calls inferred from this helper
	local part2 = Instance.new("Part")
	part2.Name = name
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanTouch = false
	part2.CanQuery = false
	part2.CastShadow = false
	part2.Color = color3
	part2.Material = material
	part2.Parent = parent
	return part2
end

local DigFrenzyEffects = {}

function DigFrenzyEffects.create(parent, position, value, p)
	local v = {
		Position = position,
		Radius = math.clamp(value or 180, 80, 450),
		Rings = {},
		Rocks = {}
	}

	for i = 1, 2 do
		local v2 = {}

		for j = 1, 32 do
			local v3

			if i == 1 then
				v3 = color
			else
				v3 = color2
			end

			v2[j] = part(parent, "FrenzyShockwave", v3, Enum.Material.Neon) -- inferred equivalent call
		end

		v.Rings[i] = v2
	end

	local random = Random.new(p)

	for i = 1, 28 do
		local v2 = i * 3.141592653589793 * 2 / 28
		local number = random:NextNumber(18, 43)
		local part2 = part(parent, "FrenzySoil", Color3.fromRGB(117, 77, 42), Enum.Material.Ground) -- inferred equivalent call
		part2.Size = createVector(1, 1, 1) * random:NextNumber(1.8, 4.2)
		table.insert(v.Rocks, {
			Part = part2,
			Velocity = Vector3.new(math.cos(v2) * number, random:NextNumber(35, 62), math.sin(v2) * number),
			Rotation = Vector3.new(random:NextNumber(-2, 2), random:NextNumber(-2, 2), random:NextNumber(-2, 2))
		})
	end

	local parent2 = part(parent, "FrenzyDust", color, Enum.Material.Neon) -- inferred equivalent call
	parent2.Size = createVector(1, 1, 1)
	parent2.Transparency = 1
	parent2.Position = position
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	particleEmitter.Color = ColorSequence.new(Color3.fromRGB(184, 128, 60), color2)
	particleEmitter.Size = NumberSequence.new(5, 14)
	particleEmitter.Transparency = NumberSequence.new(0.5, 1)
	local numberRange = NumberRange.new(16, 40)
	local numberRange2 = NumberRange.new(0.7, 1.5)
	particleEmitter.Speed = numberRange
	particleEmitter.Lifetime = numberRange2
	particleEmitter.SpreadAngle = Vector2.new(160, 160)
	particleEmitter.Rate = 0
	particleEmitter.Parent = parent2
	particleEmitter:Emit(45)
	return v
end

function DigFrenzyEffects.step(data, p)
	if p >= 4 then
		return false
	end

	for k, ring in data.Rings do
		local v = math.clamp((p - (k - 1) * 0.22) / 2.1, 0, 1)
		local v2 = 5 + data.Radius * (1 - (1 - v) ^ 2)

		for k2, v3 in ring do
			local v4 = k2 * 3.141592653589793 * 2 / 32
			v3.Size = Vector3.new(6.283185307179586 * v2 / 32 * 1.03, 0.35, (1 - v) * 1.8 + 0.2)
			v3.CFrame = CFrame.new(data.Position + Vector3.new(math.cos(v4) * v2, 0.35, math.sin(v4) * v2)) * CFrame.Angles(0, -v4 - 1.5707963267948966, 0)
			v3.Transparency = v <= 0 and 1 or v * 0.85 + 0.15
		end
	end

	for _, rock in data.Rocks do
		local v = rock.Velocity * p - Vector3.new(0, 24 * p * p, 0)
		local v2 = rock.Rotation * p
		rock.Part.CFrame = CFrame.new(data.Position + v) * CFrame.Angles(v2.X, v2.Y, v2.Z)
		rock.Part.Transparency = math.clamp((p - 1.1) / 0.9, 0, 1)
	end

	return true
end

return DigFrenzyEffects