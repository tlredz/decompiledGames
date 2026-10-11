local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/NetWire")

if RunService:IsServer() then
	SoundService = workspace or SoundService
end

local InverseTapered = Enum.RollOffMode.InverseTapered
local module2 = require("@SFX")
local v = {}

for k, v2 in module2 do
	for k2, v3 in v2 do
		if v[k2] then
			warn(`Duplicate sound name '{k2}' found in category '{k}'. Sound names must be unique across all categories. This may cause unexpected behavior when playing sounds.`)
		end

		v[k2] = v3
	end
end

local SFXManager = {
	GetConfig = function(_, p: string)
		local v2 = v[p]

		if v2 then
			return v2
		end

		warn(`SFXManager:GetConfig - Sound '{p}' not found in SoundConfig`)
		return nil
	end,
	CreateSound = function(self, p: string, data)
		local v2 = v[p]

		if not v2 then
			warn(`SFXManager: Sound '{p}' not found in SoundConfig`)
			return nil
		end

		local soundId = nil

		if typeof(v2.SoundId) == "number" then
			soundId = `rbxassetid://{tonumber(v2.SoundId)}`
		elseif typeof(v2.SoundId) == "string" then
			soundId = `rbxasset://{v2.SoundId}`
		end

		local sound = Instance.new("Sound")
		sound.SoundId = soundId
		sound.Volume = data and data.Volume or v2.Volume or 1
		sound.PlaybackSpeed = data and data.PlaybackSpeed or v2.PlaybackSpeed or 1
		sound.RollOffMode = data and data.RollOffMode or v2.RollOffMode or InverseTapered
		sound.RollOffMaxDistance = data and data.RollOffMaxDistance or v2.RollOffMaxDistance or 10000
		sound.RollOffMinDistance = data and data.RollOffMinDistance or v2.RollOffMinDistance or 10

		if v2.PlaybackRegionMin or v2.PlaybackRegionMax then
			sound.PlaybackRegionsEnabled = true
			sound.PlaybackRegion = NumberRange.new(v2.PlaybackRegionMin or 0, v2.PlaybackRegionMax or 1e999)
		end

		sound.Parent = data and data.Parent or SoundService
		return sound
	end
}

function SFXManager:Play(p: string, p2)
	local sound = SFXManager:CreateSound(p, p2)

	if not sound then
		return
	end

	sound:Play()
	sound.Ended:Once(function()
		sound:Destroy()
	end)
end

function SFXManager.PlayVolumetric(_, p: string, instance, p2)
	local sound = SFXManager:CreateSound(p, p2)

	if not sound then
		return nil
	end

	local part = Instance.new("Part")
	part.Size = instance.Size or createVector(1, 1, 1)
	part.CFrame = instance.CFrame
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.Anchored = true
	part.Transparency = 1
	part.Parent = workspace
	sound.Parent = part
	sound:Play()
	sound.Ended:Once(function()
		part:Destroy()
		sound:Destroy()
	end)
	return part, sound
end

local v2

if RunService:IsServer() then
	v2 = module.Server("SFXManager")
	v2.Play = module.Server.createEvent()
else
	v2 = module.Client("SFXManager")
	v2.Play:Connect(function(data)
		if data.forceParent and not (data.options and data.options.Parent) then
			return
		end

		SFXManager:Play(data.soundName, data.options)
	end)
end

function SFXManager.PlayExcept(_, p, soundName: string, options)
	local forceParent = options and options.Parent ~= nil
	v2.Play:FireExcept(p, { soundName = soundName, options = options, forceParent = forceParent })
end

return SFXManager