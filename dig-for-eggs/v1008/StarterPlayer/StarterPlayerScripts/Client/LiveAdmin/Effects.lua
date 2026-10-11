local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AdminAbuseEligibility = require(ReplicatedStorage.Shared.AdminAbuseEligibility)
local LocalPlayer = Players.LocalPlayer
local random = Random.new()
local count = 0
local v = nil
local v2 = nil
local v3 = {}
local v4 = {}
local v5 = nil

local function getAliveHumanoid() -- 1 equivalent call inferred from this helper
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid and humanoid.Health > 0 then
		return humanoid
	end

	return nil
end

local Effects = {}

function Effects.shake(magnitude2, p)
	if not AdminAbuseEligibility.allowed(LocalPlayer) then
		return
	end

	local aliveHumanoid = getAliveHumanoid() -- inferred equivalent call

	if not aliveHumanoid or magnitude2 <= 0 or p <= 0 then
		return
	end

	if v5 and v5.humanoid == aliveHumanoid then
		v5.magnitude = math.max(v5.magnitude, magnitude2)
		v5.fadePerSecond = math.max(v5.fadePerSecond, magnitude2 / p)
	else
		local v6 = {
			baseOffset = aliveHumanoid.CameraOffset,
			fadePerSecond = magnitude2 / p,
			humanoid = aliveHumanoid,
			magnitude = magnitude2
		}
		v5 = v6
		task.spawn(function()
			local now = os.clock()

			while v5 == v6 do
				local now2 = os.clock()
				v6.magnitude -= v6.fadePerSecond * (now2 - now)

				if v6.magnitude <= 0 or not aliveHumanoid.Parent or aliveHumanoid.Health <= 0 then
					break
				end

				local magnitude = v6.magnitude
				aliveHumanoid.CameraOffset = v6.baseOffset + Vector3.new(
					random:NextNumber(-magnitude, magnitude),
					random:NextNumber(-magnitude, magnitude),
					random:NextNumber(-magnitude * 0.45, magnitude * 0.45)
				)
				RunService.RenderStepped:Wait()
				now = now2
			end

			if v5 == v6 then
				v5 = nil

				if aliveHumanoid.Parent then
					aliveHumanoid.CameraOffset = v6.baseOffset
				end
			end
		end)
	end
end

function Effects.flash(duration, p, value)
	if not AdminAbuseEligibility.allowed(LocalPlayer) then
		return nil
	end

	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if not playerGui then
		return
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "LiveAdminFlash"
	screenGui.DisplayOrder = 220
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui
	v4[screenGui] = true
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = p or Color3.new(1, 1, 1)
	frame.BackgroundTransparency = value or 0.04
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromScale(1, 1)
	frame.Parent = screenGui
	local tween = TweenService:Create(frame, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1
	})
	tween:Play()
	tween.Completed:Once(function()
		v4[screenGui] = nil
		screenGui:Destroy()
	end)
	return screenGui
end

function Effects.playSound(soundId, value, value2, p)
	if not AdminAbuseEligibility.allowed(LocalPlayer) then
		return nil
	end

	local sound = Instance.new("Sound")
	sound.Name = "LiveAdminSound"
	sound.SoundId = soundId
	sound.Volume = value or 1
	sound.PlaybackSpeed = value2 or 1
	sound.Parent = p or SoundService
	v3[sound] = true
	sound:Play()

	local function release() -- 1 equivalent call inferred from this helper
		v3[sound] = nil

		if sound.Parent then
			sound:Destroy()
		end
	end

	sound.Ended:Once(release)
	task.delay(12, function()
		if not sound.Looped then
			release() -- inferred equivalent call
		end
	end)
	return sound
end

function Effects.fadeOutSound(instance, duration)
	if not (instance and instance.Parent) then
		return
	end

	local tween = TweenService:Create(instance, TweenInfo.new(duration), { Volume = 0 })
	tween:Play()
	tween.Completed:Once(function()
		v3[instance] = nil

		if instance.Parent then
			instance:Destroy()
		end
	end)
end

function Effects.ownsSky()
	return v ~= nil
end

function Effects.setSky(p, duration)
	if not AdminAbuseEligibility.allowed(LocalPlayer) then
		return
	end

	if not v then
		v = {
			ClockTime = Lighting.ClockTime,
			Ambient = Lighting.Ambient,
			OutdoorAmbient = Lighting.OutdoorAmbient,
			ColorShift_Top = Lighting.ColorShift_Top,
			FogColor = Lighting.FogColor,
			FogEnd = Lighting.FogEnd,
			Brightness = Lighting.Brightness
		}
	end

	count += 1

	if v2 then
		v2:Cancel()
	end

	v2 = TweenService:Create(Lighting, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), p)
	v2:Play()
end

function Effects.restoreSky(duration)
	if not v then
		return
	end

	count += 1
	local v6 = count

	if v2 then
		v2:Cancel()
	end

	local tween = TweenService:Create(
		Lighting,
		TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		v
	)
	v2 = tween
	tween:Play()
	tween.Completed:Once(function()
		if v6 == count then
			v = nil
		end
	end)
end

function Effects.clear()
	count += 1

	if v2 then
		v2:Cancel()
		v2 = nil
	end

	if v then
		for k, v6 in v do
			Lighting[k] = v6
		end

		v = nil
	end

	local v6 = v5
	v5 = nil

	if v6 and v6.humanoid.Parent then
		v6.humanoid.CameraOffset = v6.baseOffset
	end

	for k in v3 do
		k:Destroy()
	end

	for k in v4 do
		k:Destroy()
	end

	table.clear(v3)
	table.clear(v4)
end

return Effects