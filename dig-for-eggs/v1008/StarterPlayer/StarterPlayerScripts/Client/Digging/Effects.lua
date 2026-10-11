local createVector = vector.create
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContinuousMiningConfig = require(ReplicatedStorage.Shared.ContinuousMiningConfig)
local random = Random.new()
local parts = {}
local v = {}
local count = 0
local v2 = 4
local v3 = 0
local v4 = false

local function release(i) -- 1 equivalent call inferred from this helper
	local v5 = v[i]
	v5.Part.Parent = nil
	table.insert(parts, v5.Part)
	v[i] = v[#v]
	v[#v] = nil
end

local function update()
	local now = os.clock()

	for i = #v, 1, -1 do
		local v5 = v[i]
		local v6 = now - v5.Start

		if v5.Life <= v6 then
			release(i) -- inferred equivalent call
		else
			local v7 = v6 / v5.Life
			v5.Part.CFrame = CFrame.new(v5.Origin + v5.Velocity * v6 + Vector3.new(0, -20 * v6 * v6, 0)) * CFrame.Angles(
				v6 * v5.Spin.X,
				v6 * v5.Spin.Y,
				v6 * v5.Spin.Z
			)
			v5.Part.Transparency = v7 * v7
			v5.Part.Size = createVector(1, 1, 1) * v5.Size * (1 - v7 * 0.85)
		end
	end
end

local function acquire()
	local v5 = table.remove(parts)

	if v5 then
		return v5
	end

	if count >= ContinuousMiningConfig.MaxDebris then
		return nil
	end

	count += 1
	local part = Instance.new("Part")
	part.Name = "DirtChip"
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.Plastic
	return part
end

return {
	burst = function(parent, p, p2, p3, p4)
		local currentCamera = workspace.CurrentCamera

		if not currentCamera or (currentCamera.CFrame.Position - p).Magnitude > 100 then
			return
		end

		local now = os.clock()
		v2 = math.min(4, v2 + math.max(0, now - v3) * ContinuousMiningConfig.DebrisBurstsPerSecond)
		v3 = now

		if v2 < 1 then
			return
		end

		v2 -= 1

		if not v4 then
			v4 = true
			RunService.RenderStepped:Connect(update)
		end

		for i = 1, p4 and 8 or 4 do
			local part = table.remove(parts)

			if not part then
				if count >= ContinuousMiningConfig.MaxDebris then
					part = nil
				else
					count += 1
					part = Instance.new("Part")
					part.Name = "DirtChip"
					part.Anchored = true
					part.CanCollide = false
					part.CanTouch = false
					part.CanQuery = false
					part.CastShadow = false
					part.Material = Enum.Material.Plastic
				end
			end

			if not part then
				break
			end

			local number = random:NextNumber(0.2, 0.55)
			local origin = p + p2 * 0.3
			local size = createVector(1, 1, 1) * number
			local cframe = CFrame.new(origin)
			part.Size = size
			part.CFrame = cframe
			part.Transparency = 0
			local color

			if i <= 3 then
				color = p3
			else
				color = p3:Lerp(Color3.new(0, 0, 0), random:NextNumber(0, 0.18))
			end

			part.Color = color
			part.Parent = parent
			table.insert(v, {
				Part = part,
				Start = now,
				Life = 0.35,
				Size = number,
				Origin = origin,
				Velocity = Vector3.new(random:NextNumber(-7, 7), random:NextNumber(5, 10), random:NextNumber(-7, 7)),
				Spin = Vector3.new(random:NextNumber(-7, 7), random:NextNumber(-7, 7), random:NextNumber(-7, 7))
			})
		end
	end
}