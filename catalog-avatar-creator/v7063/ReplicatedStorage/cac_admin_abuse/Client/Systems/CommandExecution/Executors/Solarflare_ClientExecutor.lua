local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
local module2 = require("@CameraShakeController")
local module3 = require("@SFXManager")
local SolarflareClientExecutor = {}
SolarflareClientExecutor.PayloadType = module.interface({})

function SolarflareClientExecutor.Start(p)
	local sound = module3:CreateSound("SolarFlareMusic")

	if sound then
		sound.Looped = true
		sound:Play()
		p.Janitor:Add(sound, "Destroy")
	end

	local sound2 = module3:CreateSound("SolarFlareAmbient")

	if sound2 then
		sound2.Looped = true
		sound2:Play()
		p.Janitor:Add(sound2, "Destroy")
	end

	p.Janitor:Add(p.Server.MeteorLand:Connect(function(vector: Vector3)
		local character = Players.LocalPlayer.Character

		if not character then
			return
		end

		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

		if not humanoidRootPart then
			return
		end

		local magnitude = (humanoidRootPart.Position - vector).Magnitude

		if magnitude < 100 then
			module2:FireOneShot("Explosion")
		elseif magnitude < 300 then
			module2:FireOneShot("ShortShake")
		elseif magnitude < 800 then
			module2:FireOneShot("RumbleLow1")
		end
	end))
end

function SolarflareClientExecutor.Stop(_) end

return SolarflareClientExecutor