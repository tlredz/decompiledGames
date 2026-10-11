local createVector = vector.create
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local SmashConfig = require(script.Parent.SmashConfig)
local _ = { CollectSoundId = "rbxassetid://124084485304084" }
local VisualConfig = require(script.Parent.VisualConfig)
local IncomePopup = require(script.Parent.IncomePopup)
local CashTsunamiScreenEffects = require(script.Parent.CashTsunamiScreenEffects)
local CashTsunamiWorldExtras = require(script.Parent.CashTsunamiWorldExtras)
local Giant = require(script.Parent.Parent.LiveAdmin.Giant)
local Effects = require(script.Parent.Parent.LiveAdmin.Effects)
local CashTsunami = {}
local LocalPlayer = Players.LocalPlayer

local function getConfig() -- 3 equivalent calls inferred from this helper
	return VisualConfig.getEvent("CashTsunami")
end

local function now() -- 5 equivalent calls inferred from this helper
	return Workspace:GetServerTimeNow()
end

local function flat(p) -- 2 equivalent calls inferred from this helper
	return (Vector3.new(p.X, 0, p.Z))
end

local CashWave = require(script.Parent.CashWave)

local function launchLocalPlayer(data, p)
	local config = getConfig() -- inferred equivalent call
	local profile = p.Profile
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if not humanoidRootPart or not humanoid or humanoid.Health <= 0 then
		return
	end

	if data.Screen then
		CashTsunamiScreenEffects.hit(data.Screen, p.Index, profile)
	end

	if profile.PhysicallyLaunch == true then
		local v = flat(humanoidRootPart.Position - data.Centre) -- inferred equivalent call
		local v2 = not (v.Magnitude > 0.1) and createVector(0, 0, 0) or v.Unit
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		local launchScale = profile.LaunchScale or 1
		local assemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity
		local v3 = v2 * config.LaunchOutwardSpeed * launchScale
		humanoidRootPart.AssemblyLinearVelocity = Vector3.new(
			assemblyLinearVelocity.X + v3.X,
			math.max(assemblyLinearVelocity.Y, config.LaunchVelocity.Y * launchScale),
			assemblyLinearVelocity.Z + v3.Z
		)
	end

	Effects.shake(2.1 * (profile.SlamScale or 1), config.HitShakeSeconds)
	Effects.playSound("rbxassetid://124084485304084", 1 + 0.35 * (profile.ScreenScale or 1), 0.82 + p.Index * 0.06)
	local particleScale = profile.ParticleScale or 1
	local bills = CashWave.bills(
		humanoidRootPart,
		0,
		2.2 * particleScale,
		NumberRange.new(18 * particleScale, 40 * particleScale)
	)
	bills.SpreadAngle = Vector2.new(180, 180)
	bills:Emit((math.floor(80 * particleScale)))
	local droplets = CashWave.droplets(
		humanoidRootPart,
		0,
		2 * particleScale,
		NumberRange.new(20 * particleScale, 45 * particleScale)
	)
	droplets.Color = ColorSequence.new(profile.CrestColor)
	droplets.SpreadAngle = Vector2.new(180, 180)
	droplets:Emit((math.floor(50 * particleScale)))
	task.delay(3, function()
		bills:Destroy()
		droplets:Destroy()
	end)
end

local function claimWaveHit(data, p) -- 1 equivalent call inferred from this helper
	if not data.ClaimWave then
		return
	end

	task.spawn(function()
		local v = nil

		for i = 1, 5 do
			if data.Destroyed then
				return
			end

			local success, result = pcall(data.ClaimWave, data.State.id, p.Index)

			if success and type(result) == "table" then
				if result.success then
					v = result
					break
				end

				if
					result.reason == "already_claimed"
					or result.reason == "no_event"
					or result.reason == "invalid_wave"
				then
					return
				else
					v = result
				end
			end

			if i < 5 then
				task.wait(0.4)
			end
		end

		local v2 = type(v) ~= "table" and 0 or math.floor(tonumber(v.amount) or 0)

		if data.Destroyed or v2 <= 0 then
			return
		end

		local character = LocalPlayer.Character
		local head = character and character:FindFirstChild("Head")

		if not (head and head:IsA("BasePart")) then
			head = character and character:FindFirstChild("HumanoidRootPart")
		end

		if head then
			IncomePopup.show(head, v2)
		end
	end)
end

local function runSlam(data, p)
	local profile = p.Profile
	local slamScale = profile.SlamScale or 1
	Effects.flash(0.32 + 0.08 * slamScale, profile.CrestColor, (math.clamp(0.78 - 0.08 * slamScale, 0.6, 0.74)))
	Effects.playSound(
		SmashConfig.HammerHitSoundId,
		SmashConfig.HammerHitSoundVolume * math.min(1.35, slamScale),
		SmashConfig.HammerHitSoundPlaybackSpeed * (0.94 + p.Index * 0.03)
	)
	Effects.playSound(
		SmashConfig.ImpactSoundId,
		SmashConfig.ImpactSoundVolume * math.min(1.3, slamScale),
		SmashConfig.ImpactSoundPlaybackSpeed * (0.92 + p.Index * 0.04)
	)
	Effects.shake(2.8 * slamScale, 0.75 + 0.12 * slamScale)
	CashTsunamiWorldExtras.pulseVortex(data, profile)
end

local function runLoop(data)
	local config = getConfig() -- inferred equivalent call
	local waveLaunchOffsets = VisualConfig.getWaveLaunchOffsets()
	local v = now() -- inferred equivalent call
	local v2 = {}
	local v3 = 1

	while not data.Destroyed do
		local v4 = now() -- inferred equivalent call

		if data.State.endTime <= v4 and #v2 == 0 and #waveLaunchOffsets < v3 then
			break
		end

		while v3 <= #waveLaunchOffsets and data.State.startTime + waveLaunchOffsets[v3] <= v4 do
			local v5 = data.State.startTime + waveLaunchOffsets[v3]
			local v6 = v3 + 1

			if (v4 - v5) * config.WaveSpeed < data.MaxRadius then
				local v7 = CashWave.create(data, v5, v3)
				v7.PreviousRadius = not (v5 < v) and -1e999 or (v4 - v5) * config.WaveSpeed
				table.insert(v2, v7)

				if v4 - v5 < 0.5 then
					runSlam(data, v7)
					CashTsunamiWorldExtras.eruptCentre(data, v7.Profile)

					for i = 1, v3 do
						task.delay((i - 1) * 0.12, function()
							if not data.Destroyed then
								CashTsunamiWorldExtras.launchShockwaveRing(data, v7.Profile)
							end
						end)
					end
				end
			end

			v3 = v6
		end

		CashTsunamiWorldExtras.updateVortex(data, v4)
		local character = LocalPlayer.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		local magnitude

		if humanoidRootPart then
			magnitude = flat(humanoidRootPart.Position - data.Centre).Magnitude -- inferred equivalent call
		else
			magnitude = 1e999
		end

		local v5 = 1e999
		local v6 = nil

		for i = #v2, 1, -1 do
			local v7 = v2[i]
			local previousRadius = (v4 - v7.LaunchTime) * config.WaveSpeed

			if data.MaxRadius <= previousRadius then
				CashWave.destroy(v7)
				table.remove(v2, i)
			else
				CashWave.place(data, v7, math.max(1, previousRadius), v4)

				if magnitude < 1e999 then
					local v8 = math.abs(previousRadius - magnitude)

					if v8 < v5 then
						v6 = v7
						v5 = v8
					end
				end

				if not v7.HitPlayer and magnitude <= previousRadius then
					v7.HitPlayer = true

					if v7.PreviousRadius < magnitude then
						launchLocalPlayer(data, v7)
						claimWaveHit(data, v7) -- inferred equivalent call
					end
				end

				v7.PreviousRadius = previousRadius
			end
		end

		if data.Screen then
			local update = CashTsunamiScreenEffects.update
			local screen = data.Screen
			local v7

			if v6 then
				v7 = v6.Index or nil
			end

			update(screen, v5, v7, v6 and v6.Profile or nil)
		end

		RunService.RenderStepped:Wait()
	end

	for _, v4 in v2 do
		CashWave.destroy(v4)
	end
end

function CashTsunami.create(state, data)
	local config = getConfig() -- inferred equivalent call
	local folder = Instance.new("Folder")
	folder.Name = "LiveTsunami"
	folder.Parent = data.Folder
	local baseplate = data.Baseplate
	local y = baseplate.CFrame:PointToWorldSpace((Vector3.new(0, baseplate.Size.Y * 0.5, 0))).Y
	local v = {
		Centre = Vector3.new(baseplate.Position.X, y, baseplate.Position.Z),
		ClaimWave = data.ClaimWave,
		Destroyed = false,
		Folder = folder,
		Giant = data.Giant,
		Screen = nil,
		MaxRadius = data.MaxRadius or Vector2.new(baseplate.Size.X, baseplate.Size.Z).Magnitude * 0.5 + 40,
		State = state
	}
	v.Screen = CashTsunamiScreenEffects.create(state)
	Effects.setSky({
		Ambient = config.AmbientColor,
		OutdoorAmbient = config.AmbientColor,
		ColorShift_Top = config.SkyColor,
		FogColor = config.FogColor,
		FogEnd = config.FogEnd,
		Brightness = 1.05
	}, 1.35)
	CashTsunamiWorldExtras.createVortex(v)
	task.spawn(function()
		for i = 1, config.WaveCount do
			local v2 = state.startTime + (i - 1) * config.WaveGapSeconds

			if not (now() < v2 + 0.25) then -- inferred equivalent call
				continue
			end

			task.wait((math.max(0, v2 - now()))) -- inferred equivalent call

			if v.Destroyed then
				break
			end

			if now() < v2 + 0.25 then -- inferred equivalent call
				Giant.swingHammer(v.Giant)
			end
		end
	end)
	task.spawn(function()
		runLoop(v)

		if not v.Destroyed then
			CashTsunami.destroy(v)
		end
	end)
	return v
end

function CashTsunami:destroy()
	if not self or self.Destroyed then
		return
	end

	self.Destroyed = true
	Effects.restoreSky(2.2)

	if self.Screen then
		CashTsunamiScreenEffects.destroy(self.Screen)
	end

	task.delay(3.5, function()
		if self.Folder.Parent then
			self.Folder:Destroy()
		end
	end)
end

return CashTsunami