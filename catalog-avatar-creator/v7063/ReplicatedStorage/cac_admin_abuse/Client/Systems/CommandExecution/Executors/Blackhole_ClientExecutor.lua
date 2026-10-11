local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@CameraShakeController")
local module3 = require("@Assets")
local module4 = require("@SFXManager")
local module5 = require("@Emit")
local numberRange = NumberRange.new(60, 220)
local numberRange2 = NumberRange.new(0.5, 2)
local numberRange3 = NumberRange.new(2, 6)
local numberRange4 = NumberRange.new(9, 13)
local numberRange5 = NumberRange.new(4, 8)
local numberRange6 = NumberRange.new(30, 80)
local numberRange7 = NumberRange.new(70, 160)
local numberRange8 = NumberRange.new(10, 40)
local numberRange9 = NumberRange.new(30, 90)
local numberRange10 = NumberRange.new(1, 4)

local function tryGetClientAsset(...)
	local v = module3

	for _, v2 in { ... } do
		if type(v) ~= "table" and typeof(v) ~= "Instance" then
			return nil
		end

		local v3 = v2
		local success, result = pcall(function()
			return v[v3]
		end)

		if not success or result == nil then
			return nil
		end

		v = result
	end

	return v
end

local function makePlaceholderExplosion()
	warn("Blackhole_ClientExecutor: Assets/Blackhole/ExplosionPart not found — using placeholder.")
	local part = Instance.new("Part")
	part.Name = "Explosion_Placeholder"
	part.Shape = Enum.PartType.Ball
	part.Size = createVector(2, 2, 2)
	part.Color = Color3.fromRGB(200, 80, 255)
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Rate = 0
	particleEmitter.Lifetime = NumberRange.new(1, 3)
	particleEmitter.Speed = NumberRange.new(20, 60)
	particleEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 100, 255), Color3.fromRGB(80, 0, 160))
	particleEmitter.LightEmission = 1
	particleEmitter.Parent = part
	return part
end

local v = tryGetClientAsset("Blackhole", "ExplosionPart") or makePlaceholderExplosion()
local BlackholeClientExecutor = {}
BlackholeClientExecutor.PayloadType = module.interface({})

function BlackholeClientExecutor.Start(data)
	local janitor = data.Janitor
	local localPlayer = Players.LocalPlayer
	local v2 = "Blackhole_" .. tostring(data.InstanceId or "0")
	local instanceId = tostring(data.InstanceId or "")
	local duration = data.Duration or 60
	local parent = nil

	for _, part in CollectionService:GetTagged("BlackholeVFX") do
		if not (part:IsA("BasePart") and part:GetAttribute("CommandInstanceId") == instanceId) then
			continue
		end

		parent = part
		break
	end

	janitor:Add(CollectionService:GetInstanceAddedSignal("BlackholeVFX"):Connect(function(part)
		if part:IsA("BasePart") and part:GetAttribute("CommandInstanceId") == instanceId then
			parent = part
		end
	end))
	janitor:Add(CollectionService:GetInstanceRemovedSignal("BlackholeVFX"):Connect(function(p)
		if p == parent then
			parent = nil
		end
	end))

	local function getBhPos() -- 2 equivalent calls inferred from this helper
		if parent then
			return parent.Position
		end

		return nil
	end

	local sound = module4:CreateSound("BlackholeAmbientWhoosh")
	sound.Looped = true
	local volume = sound.Volume
	sound.Volume = 0
	sound.Parent = parent
	sound:Play()
	local sound2 = module4:CreateSound("BlackholeOngoing1")
	sound2.Looped = true
	sound2.Parent = parent
	local volume2 = sound2.Volume
	sound2.Volume = 0
	sound2:Play()
	local sound3 = module4:CreateSound("BlackholeOngoing2")
	sound3.Looped = true
	sound3.Parent = parent
	local volume3 = sound3.Volume
	sound3.Volume = 0
	sound3:Play()
	local sound4 = module4:CreateSound("BlackholeOngoing3")
	sound4.Looped = true
	sound4.Parent = parent
	local volume4 = sound4.Volume
	sound4.Volume = 0
	sound4:Play()
	local sound5 = module4:CreateSound("BlackholeSwallow")
	sound5.Looped = true
	sound5.Parent = parent
	sound5:Play()
	TweenService:Create(sound, TweenInfo.new(1), { Volume = volume }):Play()
	TweenService:Create(sound2, TweenInfo.new(1), { Volume = volume2 }):Play()
	TweenService:Create(sound3, TweenInfo.new(1), { Volume = volume3 }):Play()
	TweenService:Create(sound4, TweenInfo.new(1), { Volume = volume4 }):Play()
	janitor:Add(sound)
	janitor:Add(sound2)
	janitor:Add(sound3)
	janitor:Add(sound4)
	janitor:Add(sound5)
	local hookShake = module2:HookShake(function(_, _: number, _: string)
		local character = localPlayer.Character

		if not character then
			return { Intensity = 0 }
		end

		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

		if not humanoidRootPart then
			return { Intensity = 0 }
		end

		local bhPos = getBhPos() -- inferred equivalent call

		if not bhPos then
			return { Intensity = 0 }
		end

		local magnitude = (bhPos - humanoidRootPart.Position).Magnitude

		if magnitude < 0.5 then
			return { Intensity = 1 }
		end

		return {
			Intensity = math.clamp((50 / magnitude) ^ 2, 0, 1)
		}
	end, v2, {
		MaxMagnitude = 3,
		Roughness = 5,
		Intensity = 0,
		FadeIn = 0.5,
		FadeOut = 0.5,
		PositionInfluence = createVector(0.15, 0.15, 0.15),
		RotationInfluence = createVector(2.5, 1, 1)
	})
	janitor:Add(function()
		hookShake:Unhook(0.5)
	end)
	local v3 = {}
	local parts = {}
	local v4 = {}
	janitor:Add(function()
		for _, v5 in v3 do
			if v5.part.Parent then
				v5.part:Destroy()
			end
		end

		table.clear(v3)
	end)

	local function spawnRock(vector: Vector3, vector2: Vector3, vector3: Vector3, p: number)
		local part = Instance.new("Part")
		local v5 = numberRange2.Min + p * (numberRange3.Min - numberRange2.Min)
		local v6 = numberRange2.Max + p * (numberRange3.Max - numberRange2.Max)
		local v7 = v5 + math.random() * (v6 - v5)
		part.Size = Vector3.new(
			v7 * (0.6 + math.random() * 1),
			v7 * (0.4 + math.random() * 0.8),
			v7 * (0.6 + math.random() * 0.8)
		)
		part.Material = Enum.Material.Rock
		part.Color = Color3.fromRGB(80 + math.random(0, 35), 68 + math.random(0, 25), 52 + math.random(0, 20))
		part.Anchored = true
		part.CanCollide = false
		part.CastShadow = false
		part.CFrame = CFrame.new(vector)
		part.Parent = workspace
		local vector4 = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
		local tumbleAxis = not (vector4.Magnitude > 0) and createVector(0, 1, 0) or vector4.Unit
		local tumbleSpeed = numberRange10.Min + math.random() * (numberRange10.Max - numberRange10.Min)
		local v8 = numberRange4.Min + p * (numberRange5.Min - numberRange4.Min)
		local v9 = numberRange4.Max + p * (numberRange5.Max - numberRange4.Max)
		local flightTime = v8 + math.random() * (v9 - v8)
		v3[#v3 + 1] = {
			part = part,
			P0 = vector,
			P1 = vector2,
			P2 = vector3,
			rawT = 0,
			lifeTimer = 0,
			flightTime = flightTime,
			tumbleAxis = tumbleAxis,
			tumbleSpeed = tumbleSpeed
		}
	end

	local total = 0
	local v5 = 4
	janitor:Add(RunService.Heartbeat:Connect(function(dt: number)
		total += dt
		v5 += dt
		local v6 = math.clamp(total / duration, 0, 1)
		local bhPos = getBhPos() -- inferred equivalent call
		table.clear(parts)
		table.clear(v4)
		local v7 = 1

		while v7 <= #v3 do
			local v8 = v3[v7]
			v8.rawT = math.min(v8.rawT + dt / v8.flightTime, 1)
			v8.lifeTimer += dt

			if v8.rawT >= 1 or v8.lifeTimer >= 30 then
				v8.part:Destroy()
				v3[v7] = v3[#v3]
				v3[#v3] = nil
			else
				if bhPos then
					local v9 = v8.rawT ^ 2.5
					local v10 = 1 - v9
					local v11 = v10 * v10 * v10 * v8.P0 + v10 * 3 * v10 * v9 * v8.P1 + v10 * 3 * v9 * v9 * v8.P2 + v9 * v9 * v9 * bhPos
					table.insert(parts, v8.part)
					table.insert(
						v4,
						CFrame.new(v11) * CFrame.fromAxisAngle(v8.tumbleAxis, v8.lifeTimer * v8.tumbleSpeed)
					)
				end

				v7 += 1
			end
		end

		if #parts > 0 then
			workspace:BulkMoveTo(parts, v4, Enum.BulkMoveMode.FireCFrameChanged)
		end

		local v8 = v6 * -2.5 + 4

		if v5 < v8 then
			return
		end

		v5 -= v8

		if not bhPos then
			return
		end

		for _ = 1, math.max(1, (math.round(v6 * 6 + 2))) do
			local v9 = math.random() * 3.141592653589793 * 2
			local v10 = numberRange.Min + math.random() * (numberRange.Max - numberRange.Min)
			local vector = Vector3.new(bhPos.X + math.cos(v9) * v10, -8, bhPos.Z + math.sin(v9) * v10)
			local v11 = bhPos.X - vector.X
			local v12 = bhPos.Z - vector.Z

			if math.abs(v11) >= math.abs(v12) then
				v12 = -v12
			else
				v11 = -v11
			end

			local v13 = math.sqrt(v12 * v12 + v11 * v11)

			if v13 > 0 then
				v12 /= v13
				v11 /= v13
			end

			local v14 = math.random() < 0.5 and 1 or -1
			local v15 = numberRange6.Min + v6 * (numberRange7.Min - numberRange6.Min)
			local v16 = numberRange6.Max + v6 * (numberRange7.Max - numberRange6.Max)
			local v17 = numberRange8.Min + v6 * (numberRange9.Min - numberRange8.Min)
			local v18 = numberRange8.Max + v6 * (numberRange9.Max - numberRange8.Max)
			local v19 = v15 + math.random() * (v16 - v15)
			local v20 = v17 + math.random() * (v18 - v17)
			local v21 = bhPos.Y - vector.Y
			spawnRock(
				vector,
				Vector3.new(vector.X + v12 * v19 * v14, vector.Y + v21 * 0.3, vector.Z + v11 * v19 * v14),
				Vector3.new(bhPos.X + v12 * v20 * v14, vector.Y + v21 * 0.8, bhPos.Z + v11 * v20 * v14),
				v6
			)
		end
	end))
end

function BlackholeClientExecutor.Stop(p)
	local instanceId = tostring(p.InstanceId or "")
	local v2 = nil

	for _, part in CollectionService:GetTagged("BlackholeVFX") do
		if not (part:IsA("BasePart") and part:GetAttribute("CommandInstanceId") == instanceId) then
			continue
		end

		v2 = part
		break
	end

	if v2 then
		local clone = v:Clone()
		clone:PivotTo(CFrame.new(v2.Position))
		clone.Parent = workspace
		module5(clone)
		module4:PlayVolumetric("BlackholePoof", {
			CFrame = clone:GetPivot(),
			Size = createVector(50, 50, 50)
		})
		task.delay(6, function()
			if clone.Parent then
				clone:Destroy()
			end
		end)
	end
end

return BlackholeClientExecutor