local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
require("@Packages/Janitor")
local module = require("@CameraShakeController")
local module2 = require("@SFXManager")
local LocalPlayer = Players.LocalPlayer
return {
	ToolAdded = function(instance, maid)
		local fireStarted = instance:WaitForChild("FireStarted")
		local fireStopped = instance:WaitForChild("FireStopped")
		local flag = false
		local v = nil

		local function startShake() -- 1 equivalent call inferred from this helper
			module:BeginDynamic("HyperlaserGun_Fire", {
				MaxMagnitude = 0.4,
				Roughness = 20,
				Intensity = 1,
				FadeIn = 0.1,
				FadeOut = 0.3,
				PositionInfluence = createVector(0, 0.15, 0),
				RotationInfluence = createVector(1.25, 0, 4)
			})
		end

		local function stopShake() -- 3 equivalent calls inferred from this helper
			module:EndDynamic("HyperlaserGun_Fire", 0.3)
		end

		local function onFireStarted()
			if flag or LocalPlayer:GetAttribute("Possessed") then
				return
			end

			flag = true
			fireStarted:FireServer()
			startShake() -- inferred equivalent call
			local sound = module2:CreateSound("LaserFire")

			if sound then
				sound.Looped = true
				sound:Play()
				v = sound
			end
		end

		local function onFireStopped()
			if not flag then
				return
			end

			flag = false
			fireStopped:FireServer()
			stopShake() -- inferred equivalent call

			if v then
				v:Destroy()
				v = nil
			end
		end

		maid:Add(instance.Activated:Connect(onFireStarted))
		maid:Add(instance.Deactivated:Connect(onFireStopped))
		maid:Add(instance.Unequipped:Connect(function()
			if not flag then
				return
			end

			flag = false
			fireStopped:FireServer()
			stopShake() -- inferred equivalent call

			if v then
				v:Destroy()
				v = nil
			end
		end))
		maid:Add(function()
			stopShake() -- inferred equivalent call
		end)
	end
}