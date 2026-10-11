local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@Assets")
local LocalPlayer = Players.LocalPlayer
local children = module2.EmoteAnimations:GetChildren()
local v = {
	SpotLightPositions = {
		Vector2.new(-120, -120),
		Vector2.new(120, -120),
		Vector2.new(-120, 120),
		Vector2.new(120, 120),
		Vector2.new(0, -160),
		Vector2.new(0, 160),
		Vector2.new(-160, 0),
		Vector2.new(160, 0)
	},
	TintColors = {
		Color3.fromRGB(255, 180, 200),
		Color3.fromRGB(180, 200, 255),
		Color3.fromRGB(180, 255, 200),
		Color3.fromRGB(220, 180, 255),
		Color3.fromRGB(255, 220, 180)
	},
	TintTweenInfo = TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
	SpotLightColors = {
		Color3.fromRGB(255, 60, 120),
		Color3.fromRGB(60, 120, 255),
		Color3.fromRGB(60, 255, 120),
		Color3.fromRGB(160, 60, 255),
		Color3.fromRGB(255, 200, 40),
		Color3.fromRGB(255, 100, 40)
	},
	SpotLightRotationTweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
	SpotLightMaxRotation = 45
}
local DancePartyClientExecutor = { PayloadType = module.interface({}) }

local function animateSpotLight(primaryPart, maid)
	local position = primaryPart.CFrame.Position
	local thread = task.spawn(function()
		while true do
			local v2 = math.rad((math.random(-v.SpotLightMaxRotation, v.SpotLightMaxRotation)))
			local v3 = math.rad((math.random(-v.SpotLightMaxRotation, v.SpotLightMaxRotation)))
			local cframe = CFrame.new(position) * CFrame.Angles(v2, 0, v3)
			local tween = TweenService:Create(primaryPart, v.SpotLightRotationTweenInfo, {
				CFrame = cframe
			})
			tween:Play()
			tween.Completed:Wait()
		end
	end)
	maid:Add(function()
		task.cancel(thread)
	end)
end

local function spawnSpotLights(janitor)
	for _, spotLightPosition in v.SpotLightPositions do
		local clone = module2.DanceParty.SpotLight:Clone()
		local pivot = clone:GetPivot()
		local position = pivot.Position
		clone:PivotTo(pivot + Vector3.new(spotLightPosition.X - position.X, 0, spotLightPosition.Y - position.Z))
		clone.Parent = workspace
		janitor:Add(clone, "Destroy")
		local spotLightColor = v.SpotLightColors[math.random(1, #v.SpotLightColors)]
		local light = clone.Light
		local spot = clone.Spot
		light.Color = spotLightColor
		spot.Color = spotLightColor
		animateSpotLight(clone.PrimaryPart, janitor)
	end
end

local function startColorCycling(janitor)
	local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
	colorCorrectionEffect.TintColor = Color3.new(1, 1, 1)
	colorCorrectionEffect.Parent = Lighting
	janitor:Add(colorCorrectionEffect, "Destroy")
	local v2 = 1
	local thread = task.spawn(function()
		while true do
			local tween = TweenService:Create(colorCorrectionEffect, v.TintTweenInfo, {
				TintColor = v.TintColors[v2]
			})
			tween:Play()
			tween.Completed:Wait()
			v2 = v2 % #v.TintColors + 1
		end
	end)
	janitor:Add(function()
		task.cancel(thread)
	end)
end

local function setupDanceAnimations(janitor)
	local function playRandomDance(character)
		local humanoid = character:WaitForChild("Humanoid", 15)

		if not humanoid then
			return
		end

		local animator = humanoid:WaitForChild("Animator", 15)

		if not animator then
			return
		end

		task.wait()
		local track = animator:LoadAnimation(children[math.random(1, #children)])
		track:Play()
		janitor:Add(function()
			track:Stop()
		end, nil, "StopAnimation")
	end

	if LocalPlayer.Character then
		playRandomDance(LocalPlayer.Character)
	end

	janitor:Add(LocalPlayer.CharacterAdded:Connect(playRandomDance), "Disconnect")
	janitor:Add(LocalPlayer.CharacterRemoving:Connect(function()
		janitor:RemoveNoClean("StopAnimation")
	end), "Disconnect")
end

function DancePartyClientExecutor.Start(p)
	setupDanceAnimations(p.Janitor)
	spawnSpotLights(p.Janitor)
	startColorCycling(p.Janitor)
end

function DancePartyClientExecutor:Stop() end

return DancePartyClientExecutor