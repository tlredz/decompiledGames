local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/Component")
local module2 = require("@Packages/BaseComponent")
local module3 = require("@Packages/CameraShaker")
local module4 = require("@CameraShakeController")
local module5 = require("@SFXManager")
local color = Color3.fromRGB(255, 110, 40)
local v = module.new({
	Tag = "MeteorStrike",
	Ancestors = { workspace },
	Extensions = { module2 }
})

function v:Construct()
	self._primaryPart = self.Instance.PrimaryPart
	self._groundY = self.Instance:GetAttribute("GroundY") or 0
	self._effectRadius = self.Instance:GetAttribute("EffectRadius") or 1200
end

function v:Start()
	local primaryPart = self._primaryPart

	if not primaryPart then
		warn("[MeteorStrike Component] No PrimaryPart on", self.Instance)
		return
	end

	local sound = module5:CreateSound("MeteorStrikeApproaching")

	if sound then
		sound.Looped = true
		sound:Play()
		self:AddTask(sound, "Destroy")
	end

	local groundY = self._groundY
	local effectRadius = self._effectRadius
	local cameraShakeInstance = module3.CameraShakeInstance.new(2, 3.5, 0, 0)
	cameraShakeInstance.PositionInfluence = createVector(0.08, 0.12, 0.08)
	cameraShakeInstance.RotationInfluence = createVector(1.2, 0.4, 0.4)
	cameraShakeInstance.sustain = true
	cameraShakeInstance.currentFadeTime = 1
	cameraShakeInstance.magnMod = 0
	module4:ShakeSustain(cameraShakeInstance)
	self:AddTask(function()
		cameraShakeInstance.magnMod = 0
		cameraShakeInstance:StartFadeOut(0)
	end, true)
	local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
	colorCorrectionEffect.TintColor = Color3.new(1, 1, 1)
	colorCorrectionEffect.Brightness = 0
	colorCorrectionEffect.Enabled = true
	colorCorrectionEffect.Parent = Lighting
	self:AddTask(colorCorrectionEffect)
	local heartbeatConnection = nil
	self:AddTask(function()
		if heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end
	end, true)
	heartbeatConnection = RunService.Heartbeat:Connect(function()
		if self.Instance.Parent and primaryPart.Parent and not (primaryPart.Position.Y <= groundY) then
			local character = Players.LocalPlayer.Character
			local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

			if not humanoidRootPart then
				return
			end

			local magnMod = math.clamp(
				1 - (primaryPart.Position - humanoidRootPart.Position).Magnitude / effectRadius,
				0,
				1
			) ^ 2.5
			cameraShakeInstance.magnMod = magnMod
			colorCorrectionEffect.TintColor = Color3.new(1, 1, 1):Lerp(color, magnMod)
			colorCorrectionEffect.Brightness = magnMod * 0.08
		else
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end

			cameraShakeInstance:StartFadeOut(0.5)
			local tintColor = colorCorrectionEffect.TintColor
			local brightness = colorCorrectionEffect.Brightness
			local total = 0
			local heartbeatConnection2 = nil
			heartbeatConnection2 = RunService.Heartbeat:Connect(function(dt)
				if not colorCorrectionEffect.Parent then
					heartbeatConnection2:Disconnect()
					return
				end

				total += dt
				local v2 = math.clamp(total / 0.5, 0, 1)
				colorCorrectionEffect.TintColor = tintColor:Lerp(Color3.new(1, 1, 1), v2)
				colorCorrectionEffect.Brightness = brightness * (1 - v2)

				if v2 >= 1 then
					heartbeatConnection2:Disconnect()
				end
			end)
		end
	end)
end

function v.Stop(_) end

return v