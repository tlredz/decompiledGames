local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@SFXManager")
local module3 = require("@CameraShakeController")
local TsunamiClientExecutor = {}
TsunamiClientExecutor.PayloadType = module.interface({
	Direction = module.optional(module.Vector3),
	Center = module.optional(module.Vector3),
	PillarCount = module.optional(module.integer)
})

function TsunamiClientExecutor.Start(p)
	local janitor = p.Janitor
	local localPlayer = Players.LocalPlayer
	local v = "Tsunami_" .. tostring(p.InstanceId or "Default")
	module3:BeginDynamic(v, {
		MaxMagnitude = 2.5,
		Roughness = 6,
		Intensity = 0,
		FadeIn = 0,
		FadeOut = 0.25,
		PositionInfluence = createVector(0.1, 0.1, 0.1),
		RotationInfluence = createVector(2, 0.5, 0.5),
		UpdateCallback = function()
			local character = localPlayer.Character

			if not character then
				return { Intensity = 0 }
			end

			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

			if not humanoidRootPart then
				return { Intensity = 0 }
			end

			local v2 = 1e999

			for _, part in workspace:GetChildren() do
				if not (part.Name == "TsunamiWaveWall" and part:IsA("BasePart")) then
					continue
				end

				local magnitude = (part.Position - humanoidRootPart.Position).Magnitude

				if magnitude < v2 then
					v2 = magnitude
				end
			end

			if v2 == 1e999 or v2 >= 250 then
				return { Intensity = 0 }
			end

			return {
				Intensity = 1 - v2 / 250
			}
		end
	})
	janitor:Add(function()
		module3:EndDynamic(v, 0.25)
	end)
	local sound = module2:CreateSound("TsunamiAmbientRumble")
	sound.Looped = true
	local volume = sound.Volume
	sound.Volume = 0
	sound:Play()
	TweenService:Create(sound, TweenInfo.new(8), { Volume = volume }):Play()
	janitor:Add(function()
		TweenService:Create(sound, TweenInfo.new(2), { Volume = 0 }):Play()
		task.delay(2, function()
			sound:Destroy()
		end)
	end)
end

function TsunamiClientExecutor.Stop(_) end

return TsunamiClientExecutor