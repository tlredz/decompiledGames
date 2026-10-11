local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@SFXManager")
local LocalPlayer = Players.LocalPlayer
local tweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(2.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local v = {
	IceSizeScale = 1.1,
	IceColor = Color3.fromRGB(149, 203, 250),
	IceTransparency = 0.25,
	FreezeTransitionWidth = 0.2,
	CampfireRadiusMin = 15,
	CampfireRadiusMax = 30,
	CampfireFireSizeMin = 15,
	CampfireFireSizeMax = 30,
	CampfireFireHeat = 9,
	CampfireFireColor = Color3.fromRGB(255, 100, 20),
	CampfireFireSecondaryColor = Color3.fromRGB(255, 210, 80),
	CampfireLightBrightness = 2,
	CampfireLightColor = Color3.fromRGB(255, 160, 60)
}

local function createIceOverlay(folder)
	local parts = {}
	local result = {}

	for _, part in folder:GetDescendants() do
		if not (part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Name ~= "FreezeVFX" and part.Name ~= "IceOverlay") then
			continue
		end

		table.insert(parts, part)
	end

	if #parts == 0 then
		return result
	end

	local v2 = 1e999
	local v3 = -1e999

	for _, v4 in parts do
		v2 = math.min(v2, v4.Position.Y)
		v3 = math.max(v3, v4.Position.Y)
	end

	local v4 = math.max(v3 - v2, 0.001)

	for _, part in parts do
		local clone = part:Clone()

		for _, child in clone:GetChildren() do
			child:Destroy()
		end

		if clone:IsA("MeshPart") then
			clone.TextureID = ""
		end

		clone.Name = "IceOverlay"
		clone.Size = part.Size * v.IceSizeScale
		clone.Material = Enum.Material.Ice
		clone.Color = v.IceColor
		clone.Transparency = 1
		clone.CanCollide = false
		clone.CanQuery = false
		clone.CanTouch = false
		clone.Massless = true
		clone.CastShadow = false
		clone.Anchored = false
		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = clone
		weldConstraint.Part1 = part
		weldConstraint.Parent = clone
		clone.CFrame = part.CFrame
		clone.Parent = folder
		table.insert(result, {
			clone = clone,
			relativeY = (part.Position.Y - v2) / v4
		})
	end

	return result
end

local function updateFreezeVisuals(overlay, freezeLevel: number)
	local freezeTransitionWidth = v.FreezeTransitionWidth

	for _, item in overlay do
		if not item.clone.Parent then
			continue
		end

		local v2 = math.clamp(
			(freezeLevel - item.relativeY * (1 - freezeTransitionWidth)) / freezeTransitionWidth,
			0,
			1
		)
		item.clone.Transparency = 1 - v2 * (1 - v.IceTransparency)
	end
end

local function destroyOverlay(items)
	for _, item in items do
		if item.clone.Parent then
			item.clone:Destroy()
		end
	end
end

local function fadeOutSound(instance)
	local tween = TweenService:Create(instance, tweenInfo2, { Volume = 0 })
	tween.Completed:Once(function()
		if instance.Parent then
			instance:Destroy()
		end
	end)
	tween:Play()
end

local function fadeOutOverlay(overlay)
	for _, item in overlay do
		if not item.clone.Parent then
			continue
		end

		local tween = TweenService:Create(item.clone, tweenInfo, { Transparency = 1 })
		local v2 = item
		tween.Completed:Once(function()
			if v2.clone.Parent then
				v2.clone:Destroy()
			end
		end)
		tween:Play()
	end
end

local function attachCampfireVFX(part)
	if part:FindFirstChildOfClass("Fire") then
		return
	end

	local radius = part:GetAttribute("Radius") or v.CampfireRadiusMin
	local v2 = math.clamp((radius - v.CampfireRadiusMin) / (v.CampfireRadiusMax - v.CampfireRadiusMin), 0, 1)
	local fire = Instance.new("Fire")
	fire.Size = v.CampfireFireSizeMin + (v.CampfireFireSizeMax - v.CampfireFireSizeMin) * v2
	fire.Heat = v.CampfireFireHeat
	fire.Color = v.CampfireFireColor
	fire.SecondaryColor = v.CampfireFireSecondaryColor
	fire.Parent = part
	local pointLight = Instance.new("PointLight")
	pointLight.Brightness = v.CampfireLightBrightness
	pointLight.Range = radius
	pointLight.Color = v.CampfireLightColor
	pointLight.Parent = part
end

local IceAgeClientExecutor = {}
IceAgeClientExecutor.PayloadType = module.strictInterface({ ExecutorId = module.number })

function IceAgeClientExecutor.Start(p)
	local janitor = p.Janitor
	module2:Play("IceAgeFireEnter")
	local sound = module2:CreateSound("IceAgeBGM")

	if sound then
		sound.Looped = true
		sound:Play()
	end

	local sound2 = module2:CreateSound("IceAgeAmbient")

	if sound2 then
		sound2.Looped = true
		sound2:Play()
	end

	local v2 = {}
	local v3 = true
	janitor:Add(function()
		v3 = false

		if sound then
			fadeOutSound(sound)
		end

		if sound2 then
			fadeOutSound(sound2)
		end

		for _, v4 in v2 do
			fadeOutOverlay(v4.overlay)

			for _, ghostPart in v4.ghostParts do
				if not ghostPart.Parent then
					continue
				end

				local tween = TweenService:Create(ghostPart, tweenInfo, { Transparency = 1 })
				local v5 = ghostPart
				tween.Completed:Once(function()
					if v5.Parent then
						v5:Destroy()
					end
				end)
				tween:Play()
			end
		end
	end)

	for _, part in CollectionService:GetTagged("IceAgeCampfire") do
		if part:IsA("BasePart") then
			attachCampfireVFX(part)
		end
	end

	janitor:Add(CollectionService:GetInstanceAddedSignal("IceAgeCampfire"):Connect(function(part)
		if part:IsA("BasePart") then
			attachCampfireVFX(part)
		end
	end))
	local v4 = 0
	local v5 = nil

	local function stopFreezingSound()
		if v5 then
			local v6 = v5
			v5 = nil
			fadeOutSound(v6)
		end
	end

	janitor:Add(stopFreezingSound)
	janitor:Add(p.Server.FreezeLevel:Connect(function(p2)
		if not v3 then
			return
		end

		local player = p2.player
		local freezeLevel = p2.freezeLevel

		if player == LocalPlayer then
			local v6

			if v4 < freezeLevel then
				v6 = freezeLevel < 1
			else
				v6 = false
			end

			v4 = freezeLevel

			if v6 and not v5 then
				local sound3 = module2:CreateSound(`IceAgeFreezing{math.random(1, 2)}`)

				if sound3 then
					sound3.Looped = true
					sound3:Play()
					v5 = sound3
				end
			elseif not v6 and v5 then
				local v7 = v5
				v5 = nil
				fadeOutSound(v7)
			end
		end

		local character = player.Character

		if not character then
			return
		end

		local v6 = v2[player]

		if not v6 or v6.character ~= character then
			if v6 then
				for _, ghostPart in v6.ghostParts do
					if ghostPart.Parent then
						ghostPart:Destroy()
					end
				end
			end

			v2[player] = {
				character = character,
				overlay = createIceOverlay(character),
				ghostParts = {}
			}
			local humanoid = character:FindFirstChildOfClass("Humanoid")

			if humanoid then
				janitor:Add(humanoid.Died:Connect(function()
					local v7 = v2[player]

					if not v7 or v7.character ~= character then
						return
					end

					for _, v8 in v7.overlay do
						if not v8.clone.Parent then
							continue
						end

						local weldConstraint = v8.clone:FindFirstChildOfClass("WeldConstraint")
						local part1

						if weldConstraint then
							part1 = weldConstraint.Part1
						end

						if weldConstraint then
							weldConstraint:Destroy()
						end

						v8.clone.CanCollide = true
						v8.clone.Massless = false
						v8.clone.Parent = workspace

						if part1 then
							v8.clone.AssemblyLinearVelocity = part1.AssemblyLinearVelocity
							v8.clone.AssemblyAngularVelocity = part1.AssemblyAngularVelocity
						end

						table.insert(v7.ghostParts, v8.clone)
					end
				end))
			end
		end

		updateFreezeVisuals(v2[player].overlay, freezeLevel)
	end), "Disconnect")
end

function IceAgeClientExecutor.Stop(_) end

return IceAgeClientExecutor