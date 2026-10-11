local createVector = vector.create
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local VisualConfig = require(script.Parent.VisualConfig)
local EggRainPresentation = require(script.Parent.EggRainPresentation)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AbuseEggTiming = require(ReplicatedStorage.Shared.AbuseEggTiming)
local Effects = require(script.Parent.Parent.LiveAdmin.Effects)
local EggRain = {}
local LocalPlayer = Players.LocalPlayer

local function getConfig() -- 2 equivalent calls inferred from this helper
	return VisualConfig.getEvent(VisualConfig.EventKinds.EggRain)
end

local function now() -- 4 equivalent calls inferred from this helper
	return Workspace:GetServerTimeNow()
end

local EggComet = require(script.Parent.EggComet)
local EggPickup = require(script.Parent.EggPickup)
local Smash = require(script.Parent.Smash)

local function runLoop(data)
	local config = getConfig() -- inferred equivalent call
	local v = 0
	local v2 = 0
	local v3 = 0
	local v4 = 0
	local v5 = 0
	local v6 = 0

	while not data.Destroyed do
		local v7 = now() -- inferred equivalent call
		local now2 = os.clock()

		if data.CleanupTime <= v7 then
			break
		end

		EggRainPresentation.step(data.Presentation, v7)
		local character = LocalPlayer.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		local currentCamera = Workspace.CurrentCamera
		local position

		if currentCamera then
			position = currentCamera.CFrame.Position
		elseif humanoidRootPart then
			position = humanoidRootPart.Position
		end

		local v8 = v <= now2

		if v8 then
			v = now2 + 0.1
		end

		local v9 = v2 <= now2
		local v10 = v3 <= now2

		if v9 then
			v2 = now2 + 1 / 30

			if v10 then
				v3 = now2 + 0.1
			end
		end

		local count = 0
		local v11 = nil
		local v12 = nil
		local v13 = nil

		for _, drop in data.Drops do
			local landTime = drop.LandTime
			local v14 = landTime - config.FallSeconds

			if drop.Claimed or drop.Expired or v7 < v14 then
				continue
			end

			if v7 < landTime then
				if not data.SkipPresentation then
					if not drop.Comet then
						drop.Comet = EggComet(data, drop)
					end

					local v15 = (v7 - v14) / config.FallSeconds
					local v16 = drop.Origin:Lerp(drop.Position, v15 * v15) + drop.Curve * math.sin(v15 * 3.141592653589793)
					drop.Comet.CFrame = CFrame.new(v16)
				end
			else
				if drop.Comet then
					drop.Comet:Destroy()
					drop.Comet = nil
				end

				if not drop.Beacon then
					if count >= 4 then
						continue
					end

					count += 1
					EggPickup.create(data, drop)

					if v7 - landTime < 0.5 and data.Presentation and not data.Presentation.Destroyed then
						local isSurge = drop.Index % config.SurgeEvery == 0
						EggRainPresentation.impact(data.Presentation, drop.Position, isSurge)
						local closeness = math.clamp(
							1 - (not position and 1e999 or (position - drop.Position).Magnitude) / config.ImpactHearingRadius,
							0,
							1
						)
						local v15 = v4 <= now2 or isSurge and v5 <= now2
						local strength = closeness + (isSurge and 0.65 or 0)

						if closeness > 0 and v15 and (not v12 or v12.Strength < strength) then
							v12 = { Closeness = closeness, IsSurge = isSurge, Strength = strength }
						end
					end
				end

				if v9 then
					EggPickup.update(drop, v7, v10)
				end

				if v8 and humanoidRootPart and not (drop.Expired or drop.Claiming) then
					local vector = humanoidRootPart.Position - drop.Position
					local dot = vector:Dot(vector)

					if dot <= config.CollectRadius ^ 2 and (not v11 or dot < v11) then
						v13 = drop
						v11 = dot
					end
				end
			end
		end

		if v13 then
			EggPickup.claim(data, v13)
		end

		if v6 <= now2 then
			v6 = now2 + 0.25
			EggPickup.refreshDetail(data, position)
		end

		if v12 then
			v4 = now2 + 0.35
			v5 = now2 + 0.2
			Effects.shake((v12.IsSurge and 0.24 or 0.08) * v12.Closeness, v12.IsSurge and 0.45 or 0.22)
			Effects.playSound(
				config.ImpactSoundIds[data.SoundRandom:NextInteger(1, #config.ImpactSoundIds)],
				0.15 + 0.85 * v12.Closeness,
				data.SoundRandom:NextNumber(0.9, 1.25)
			)
		end

		RunService.RenderStepped:Wait()
	end
end

function EggRain.create(state, data)
	local config = getConfig() -- inferred equivalent call
	local folder = Instance.new("Folder")
	folder.Name = "LiveEggRain"
	folder.Parent = data.Folder
	local v = {
		Baseplate = data.Baseplate,
		ClaimEgg = data.ClaimEgg,
		Destroyed = false,
		SkipPresentation = data.SkipPresentation == true,
		Drops = {},
		Folder = folder,
		SoundRandom = Random.new(),
		State = state,
		CleanupTime = AbuseEggTiming.cleanupTime(state)
	}
	task.spawn(function()
		while not v.Destroyed and now() < v.CleanupTime do -- inferred equivalent call
			local success, eggPlan = pcall(data.GetEggPlan, state.id)

			if v.Destroyed or now() >= v.CleanupTime then -- inferred equivalent call
				break
			end

			if success and type(eggPlan) == "table" and type(eggPlan.Drops) == "table" then
				local random = Random.new(state.seed + 11)
				local v2 = data.Baseplate.Position + Vector3.new(0, config.RiftHeight, 0)

				for _, drop in eggPlan.Drops do
					local clone = table.clone(drop)
					clone.Claimed = eggPlan.Claimed and eggPlan.Claimed[clone.Index] == true
					local number = random:NextNumber(0, 6.283185307179586)
					local number2 = random:NextNumber(8, config.RiftRadius * 0.62)
					clone.Origin = v2 + Vector3.new(
						math.cos(number) * number2,
						random:NextNumber(-9, 9),
						math.sin(number) * number2
					)
					local v3 = clone.Position - clone.Origin
					local vector = Vector3.new(-v3.Z, 0, v3.X)
					clone.Curve = (not (vector.Magnitude > 0.01) and createVector(1, 0, 0) or vector.Unit) * random:NextNumber(-55, 55)
					table.insert(v.Drops, clone)
				end

				break
			else
				task.wait(1)
			end
		end
	end)

	if not data.SkipPresentation and now() < state.endTime then -- inferred equivalent call
		Smash.play(v, data.Giant, state.startTime)
		v.Presentation = EggRainPresentation.create(folder, state, data.Baseplate)
	end

	task.spawn(function()
		runLoop(v)

		if not v.Destroyed then
			EggRain.destroy(v)
		end
	end)
	return v
end

function EggRain.stopPresentation(p, p2)
	if p then
		EggRainPresentation.destroy(p.Presentation, p2)
	end
end

function EggRain:destroy(p)
	if not self then
		return
	end

	EggRain.stopPresentation(self, p)

	if self.Destroyed then
		return
	end

	self.Destroyed = true

	for _, drop in self.Drops do
		if drop.Comet then
			drop.Comet:Destroy()
			drop.Comet = nil
		end

		EggPickup.fade(drop)
	end

	if p then
		self.Folder:Destroy()
	else
		task.delay(2.7, function()
			if self.Folder.Parent then
				self.Folder:Destroy()
			end
		end)
	end
end

return EggRain