local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/NetWire")
local client = module.Client
local module2 = require("@Packages/CameraShaker")
local CameraShakePresets = require(script.Parent.CameraShakePresets)
local CurrentCamera = workspace.CurrentCamera

local function clamp01(intensity: number) -- 2 equivalent calls inferred from this helper
	if intensity < 0 then
		return 0
	end

	if intensity > 1 then
		return 1
	end

	return intensity
end

local function normalizeSourceId(object, p) -- 2 equivalent calls inferred from this helper
	if p ~= nil then
		return (tostring(p))
	end

	object._hookCounter += 1
	return "HookShake_" .. tostring(object._hookCounter)
end

local function normalizeExistingSourceId(p) -- 2 equivalent calls inferred from this helper
	if p == nil then
		return nil
	end

	return (tostring(p))
end

local function applyDynamicPatch(dynamicSource, data)
	if data.MaxMagnitude ~= nil then
		dynamicSource.config.MaxMagnitude = data.MaxMagnitude
		dynamicSource.instance.Magnitude = data.MaxMagnitude
	end

	if data.Roughness ~= nil then
		dynamicSource.config.Roughness = data.Roughness
		dynamicSource.instance.Roughness = data.Roughness
	end

	if data.Intensity ~= nil then
		dynamicSource.config.Intensity = clamp01(data.Intensity) -- inferred equivalent call
		dynamicSource.instance.magnMod = dynamicSource.config.Intensity
	end

	if data.PositionInfluence ~= nil then
		dynamicSource.config.PositionInfluence = data.PositionInfluence
		dynamicSource.instance.PositionInfluence = data.PositionInfluence
	end

	if data.RotationInfluence ~= nil then
		dynamicSource.config.RotationInfluence = data.RotationInfluence
		dynamicSource.instance.RotationInfluence = data.RotationInfluence
	end

	if data.FadeOut ~= nil then
		dynamicSource.config.FadeOut = data.FadeOut
		dynamicSource.defaultFadeOut = data.FadeOut
	end

	if data.UpdateCallback ~= nil then
		dynamicSource.config.UpdateCallback = data.UpdateCallback
		dynamicSource.updateCallback = data.UpdateCallback
	end
end

local CameraShakeController = {}
CameraShakeController._dynamicSources = {}
CameraShakeController._hookCounter = 0

function CameraShakeController:Enable()
	self._camShake:Start()
end

function CameraShakeController:Disable()
	self._camShake:Stop()
end

function CameraShakeController:Init()
	self._camShake = module2.new(Enum.RenderPriority.Camera.Value + 1, function(cframe: CFrame)
		CurrentCamera.CFrame *= cframe
	end)
	self._camShake:Start()

	if self._dynamicUpdateConn then
		self._dynamicUpdateConn:Disconnect()
		self._dynamicUpdateConn = nil
	end

	self._dynamicUpdateConn = RunService.Heartbeat:Connect(function(dt)
		for k, dynamicSource in pairs(self._dynamicSources) do
			local updateCallback = dynamicSource.updateCallback

			if not updateCallback then
				continue
			end

			local success, result = pcall(updateCallback, dynamicSource.config, dt, k)

			if success and type(result) == "table" then
				applyDynamicPatch(dynamicSource, result)
			elseif not success then
				warn("CameraShakeController dynamic updater failed for source: " .. tostring(k), result)
			end
		end
	end)
end

function CameraShakeController:ShakeSustain(p)
	self._camShake:Shake(p)
	return p
end

function CameraShakeController:BeginDynamic(p, options, callback)
	local sourceId = normalizeSourceId(self, p) -- inferred equivalent call
	local v = options or {}
	local dynamicSource = self._dynamicSources[sourceId]

	if dynamicSource then
		dynamicSource.instance:StartFadeOut(0)
		self._dynamicSources[sourceId] = nil
	end

	local config = {
		MaxMagnitude = v.MaxMagnitude or 1,
		Roughness = v.Roughness or 4,
		Intensity = clamp01(v.Intensity or 0), -- inferred equivalent call
		FadeIn = v.FadeIn or 0,
		FadeOut = v.FadeOut or 0.25,
		PositionInfluence = v.PositionInfluence or createVector(0.1, 0.1, 0.1),
		RotationInfluence = v.RotationInfluence or createVector(1, 1, 1),
		UpdateCallback = callback or v.UpdateCallback
	}
	local cameraShakeInstance = module2.CameraShakeInstance.new(config.MaxMagnitude, config.Roughness, config.FadeIn, 0)
	cameraShakeInstance.PositionInfluence = config.PositionInfluence
	cameraShakeInstance.RotationInfluence = config.RotationInfluence
	cameraShakeInstance.sustain = true
	cameraShakeInstance.currentFadeTime = 1
	cameraShakeInstance.magnMod = config.Intensity
	self:ShakeSustain(cameraShakeInstance)
	self._dynamicSources[sourceId] = {
		instance = cameraShakeInstance,
		defaultFadeOut = config.FadeOut,
		config = config,
		updateCallback = config.UpdateCallback
	}
	return cameraShakeInstance
end

function CameraShakeController:UpdateDynamic(p, intensity: number)
	local existingSourceId = normalizeExistingSourceId(p) -- inferred equivalent call

	if not existingSourceId then
		return
	end

	local dynamicSource = self._dynamicSources[existingSourceId]

	if not dynamicSource then
		return
	end

	applyDynamicPatch(dynamicSource, { Intensity = intensity })
end

function CameraShakeController:EndDynamic(p, p2: number?)
	local existingSourceId = normalizeExistingSourceId(p) -- inferred equivalent call

	if not existingSourceId then
		return
	end

	local dynamicSource = self._dynamicSources[existingSourceId]

	if not dynamicSource then
		return
	end

	dynamicSource.instance.magnMod = 0
	dynamicSource.instance:StartFadeOut(p2 or dynamicSource.defaultFadeOut)
	self._dynamicSources[existingSourceId] = nil
end

function CameraShakeController:HookShake(updateCallback, p, options)
	local sourceId = normalizeSourceId(self, p) -- inferred equivalent call
	local v = options or {}
	v.UpdateCallback = updateCallback
	self:BeginDynamic(sourceId, v, updateCallback)
	local v2 = {
		SourceId = sourceId,
		Destroy = function(_, p2)
			self:EndDynamic(sourceId, p2)
		end,
		Unhook = function(_, p2)
			self:EndDynamic(sourceId, p2)
		end,
		Update = function(_, p2)
			self:UpdateDynamic(sourceId, p2)
		end
	}
	v2.Unhook = v2.Destroy
	return (setmetatable(v2, {
		__call = function(instance, p2)
			instance:Destroy(p2)
		end
	}))
end

function CameraShakeController:FireOneShot(value)
	if typeof(value) ~= "string" then
		self._camShake:Shake(value)
		return
	end

	local cameraShakePreset = CameraShakePresets[value]

	if cameraShakePreset then
		self._camShake:Shake(cameraShakePreset)
	else
		warn("Failed to find camera shake preset function for preset: " .. value)
	end
end

function CameraShakeController:Start()
	client("CameraShake").ClientShakeEvent:Connect(function(p: string)
		self:FireOneShot(p)
	end)
end

return CameraShakeController