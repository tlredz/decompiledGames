local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@Packages/Fusion")
local module3 = require("@CameraShakeController")
local module4 = require("@SFXManager")
local color = Color3.fromRGB(255, 0, 0)
local v = {
	MaxMagnitude = 1,
	Roughness = 4,
	Intensity = 0,
	FadeIn = 0,
	FadeOut = 0.4,
	PositionInfluence = createVector(0.05, 0.05, 0.05),
	RotationInfluence = createVector(1.2, 0.4, 0.4)
}
local v2 = {
	{ transparency = 0.15, holdTime = 0.55, shakeIntensity = 0.8 },
	{ transparency = 0.85, holdTime = 0.45, shakeIntensity = 0 },
	{ transparency = 0.15, holdTime = 0.55, shakeIntensity = 0.8 },
	{ transparency = 0.85, holdTime = 0.45, shakeIntensity = 0 },
	{ transparency = 0.15, holdTime = 0.55, shakeIntensity = 0.8 },
	{ transparency = 0.8, holdTime = 0.6, shakeIntensity = 0 }
}
local v3 = {}

local function buildNukeUI(scope, spring, imageColor, playerGui)
	scope:New("ScreenGui")({
		Name = "NukeUI",
		Parent = playerGui,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		[module2.Children] = { scope:New("ImageLabel")({
				Name = "Vignette",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Image = "rbxassetid://113400192149901",
				ImageColor3 = imageColor,
				ImageTransparency = spring,
				ScaleType = Enum.ScaleType.Stretch
			}) }
	})
end

local NukeClientExecutor = {}
NukeClientExecutor.PayloadType = module.interface({ ExecutorId = module.number })

function NukeClientExecutor.Start(data)
	local v4 = "Nuke_Siren_" .. tostring(data.InstanceId or "Default")
	local scope = module2.scoped(module2)
	local imageValue = scope:Value(1)
	local spring = scope:Spring(imageValue, 3, 1)
	local colorValue = scope:Value(color)
	buildNukeUI(scope, spring, colorValue, Players.LocalPlayer:WaitForChild("PlayerGui"))
	local sounds = {}

	for _, v5 in { "NukeAlarmEpic", "NukeAlarmHigh" } do
		local sound = module4:CreateSound(v5, { Parent = workspace })

		if not sound then
			continue
		end

		sound.Looped = true
		sound:Play()
		table.insert(sounds, sound)
		data.Janitor:Add(sound, "Destroy")
	end

	module3:BeginDynamic(v4, v)
	local v5 = false
	local function playSequence(p: number)
		if v5 or #v2 < p then
			return
		end

		local v6 = v2[p]
		imageValue:set(v6.transparency)
		module3:UpdateDynamic(v4, v6.shakeIntensity)
		task.delay(v6.holdTime, function()
			playSequence(p + 1)
		end)
	end

	playSequence(1)
	v3[data] = {
		scope = scope,
		imageValue = imageValue,
		colorValue = colorValue,
		stopSiren = function()
			v5 = true
		end
	}
	data.Janitor:Add(data.Server.Impact:Connect(function()
		for _, v6 in sounds do
			if v6.Parent then
				v6:Destroy()
			end
		end

		table.clear(sounds)
		local v6 = v3[data]

		if not v6 then
			return
		end

		v6.stopSiren()
		v6.colorValue:set(Color3.fromRGB(255, 255, 255))
		v6.imageValue:set(0)
		task.delay(1, function()
			if not v3[data] then
				return
			end

			v6.colorValue:set(color)
			v6.imageValue:set(0.8)
		end)
		local blurEffect = Instance.new("BlurEffect")
		blurEffect.Size = 40
		blurEffect.Parent = Lighting
		local total = 0
		local heartbeatConnection = nil
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			total += dt
			local v7 = math.clamp(total / 2.5, 0, 1)
			blurEffect.Size = (1 - v7) * 40

			if v7 >= 1 then
				heartbeatConnection:Disconnect()
				blurEffect:Destroy()
			end
		end)
		data.Janitor:Add(heartbeatConnection)
		data.Janitor:Add(blurEffect)
	end))
	data.Janitor:Add(function()
		module3:EndDynamic(v4, v.FadeOut)
		local v6 = v3[data]

		if v6 then
			v6.scope:doCleanup()
			v3[data] = nil
		end
	end, true)
end

function NukeClientExecutor.Stop(p)
	local v4 = v3[p]

	if not v4 then
		return
	end

	v4.stopSiren()
	v4.imageValue:set(1)
	v3[p] = nil
	task.delay(1.6666666666666665, function()
		v4.scope:doCleanup()
	end)
end

return NukeClientExecutor