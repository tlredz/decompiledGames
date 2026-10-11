local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local AssetService = game:GetService("AssetService")
local TweenService = game:GetService("TweenService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@Heatwave_Config")
local module3 = require("@ColorUtil")
local module4 = require("@Assets")
local clientVisual = module2.ClientVisual
local HeatUI = require(script.HeatUI)
local HeatmapRenderer = require(script.HeatmapRenderer)
local module5 = require("@SFXManager")
local heatwave = module4.CommandAnimations.Heatwave
local LocalPlayer = Players.LocalPlayer

local function setupAnimations(instance, janitor)
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")

	if not (humanoid and animator) then
		return
	end

	local r6 = humanoid.RigType == Enum.HumanoidRigType.R6 and heatwave.R6 or heatwave.R15
	local track = animator:LoadAnimation(r6.Idle)
	local track2 = animator:LoadAnimation(r6.Walk)
	track:Play()
	janitor:Add(humanoid.Running:Connect(function(p: number)
		if p > 0.1 then
			track:Stop()

			if not track2.IsPlaying then
				track2:Play()
			end
		else
			track2:Stop()

			if not track.IsPlaying then
				track:Play()
			end
		end
	end))
	janitor:Add(function()
		track:Stop()
		track2:Stop()
	end)
end

local _ = module2.TempRange.Min + 0
local _ = module2.TempRange.Max + 0

local function lerp(p, p2, p3) -- 2 equivalent calls inferred from this helper
	return module3.lerp(p, p2, p3)
end

local function getNoiseElapsed(p, p2) -- 1 equivalent call inferred from this helper
	if typeof(p) ~= "table" then
		return p2
	end

	local startServerTime = p.StartServerTime

	if typeof(startServerTime) ~= "number" then
		return p2
	end

	local serverTimeNow = workspace:GetServerTimeNow()

	if typeof(serverTimeNow) == "number" then
		return (math.max(0, serverTimeNow - startServerTime))
	end

	return p2
end

local function heatColor(p)
	return module3.sampleColorSequence(clientVisual.HeatColorSequence, p)
end

local function getGender(character) -- 1 equivalent call inferred from this helper
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if not humanoid or humanoid:GetAppliedDescription().BodyTypeScale >= 0.5 then
		return "Male"
	end

	return "Female"
end

local HeatwaveClientExecutor = {}
HeatwaveClientExecutor.PayloadType = module.interface({
	ExecutorId = module.optional(module.integer),
	Center = module.optional(module.Vector3)
})

function HeatwaveClientExecutor.Start(p)
	local janitor = p.Janitor
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")

	local function setupCharacter(character) -- 2 equivalent calls inferred from this helper
		setupAnimations(character, janitor)
	end

	local character = LocalPlayer.Character

	if character then
		setupCharacter(character) -- inferred equivalent call
	end

	janitor:Add(LocalPlayer.CharacterAdded:Connect(function(character2)
		setupCharacter(character2) -- inferred equivalent call
	end))
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "HeatwaveUI"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
	screenGui.ClipToDeviceSafeArea = false
	screenGui.ScreenInsets = Enum.ScreenInsets.None
	screenGui.DisplayOrder = 25
	screenGui.Parent = playerGui
	janitor:Add(screenGui, "Destroy")
	local v = HeatUI.create(screenGui, clientVisual, module2, module3)
	local sound = module5:CreateSound("HeatwaveAmbientBurn")
	sound.Looped = true
	local volume = sound.Volume
	sound.Volume = 0
	sound:Play()
	TweenService:Create(sound, TweenInfo.new(1), { Volume = volume }):Play()
	janitor:Add(sound)
	module5:Play("HeatwaveMusicStartTension")
	local gender = getGender(LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()) -- inferred equivalent call
	local sound2 = module5:CreateSound("Heatwave" .. gender .. "Breath")
	local sound3 = module5:CreateSound("Heatwave" .. gender .. "BreathOnFire")
	sound2.Looped = true
	sound3.Looped = true
	sound2:Play()
	janitor:Add(sound2)
	janitor:Add(sound3)
	local v2 = false

	local function updateBreath(flag: boolean) -- 1 equivalent call inferred from this helper
		if flag == v2 then
			return
		end

		v2 = flag

		if flag then
			sound2:Stop()
			sound3:Play()
		else
			sound3:Stop()
			sound2:Play()
		end
	end

	janitor:Add(p.Server.HeatTier:Observe(function(p2: number)
		updateBreath(math.floor(p2) >= 1) -- inferred equivalent call
	end))
	local v3 = 0
	local v4 = 0
	local v5 = 0
	local v6 = 0
	local v7 = 0
	local v8 = false
	local v9 = p.Server.NoiseState:Get()
	local lastTime = os.clock()
	local v10 = {}
	local total = 0
	local v11 = typeof(v9) ~= "table" and {} or v9
	local state = HeatmapRenderer.createState(
		v11.Center or createVector(0, 0, 0),
		v11,
		clientVisual,
		janitor,
		module2,
		AssetService
	)
	janitor:Add(p.Server.Temperature:Observe(function(value)
		v3 = math.clamp(value, 0, 1)
	end))
	janitor:Add(p.Server.ZoneHeat:Observe(function(value)
		v5 = math.clamp(value, 0, 1)
	end))
	janitor:Add(p.Server.HeatTier:Observe(function(p2)
		v7 = math.floor((math.max(0, p2)))
	end))
	janitor:Add(p.Server.IsCooling:Observe(function(p2)
		v8 = p2
	end))
	janitor:Add(p.Server.CoolingZones:Observe(function(p2)
		if typeof(p2) == "table" then
			v10 = p2
		else
			v10 = {}
		end
	end))
	janitor:Add(p.Server.NoiseState:Observe(function(p2)
		if typeof(p2) ~= "table" then
			return
		end

		v11 = p2
		HeatmapRenderer.ensureOverlay(state, v11, clientVisual, janitor, module2, AssetService)
	end))
	HeatmapRenderer.ensureOverlay(state, v11, clientVisual, janitor, module2, AssetService)
	janitor:Add(RunService.RenderStepped:Connect(function(dt)
		v4 = lerp(v4, v3, math.clamp(dt * clientVisual.TempSmoothRate, 0, 1)) -- inferred equivalent call
		v6 = lerp(v6, v5, math.clamp(dt * clientVisual.ZoneSmoothRate, 0, 1)) -- inferred equivalent call
		HeatUI.updateGauge(v, v4, module2)
		local v12 = math.clamp(v4 * clientVisual.HeatBlendTempWeight + v6 * clientVisual.HeatBlendZoneWeight, 0, 1)
		HeatUI.updateVignette(v, v12, v8, v7, heatColor)
		HeatUI.updateGaugeStroke(v, v7, v8)
	end))
	janitor:Add(RunService.Heartbeat:Connect(function(dt)
		if not state.EditableOverlay and #state.Cells == 0 then
			return
		end

		total += dt

		if
			state.EditableOverlay and total < clientVisual.EditableUpdateInterval
			or not state.EditableOverlay and total < clientVisual.UpdateInterval
		then
			return
		end

		local v12 = os.clock() - lastTime
		local noiseElapsed = getNoiseElapsed(v11, v12) -- inferred equivalent call

		if state.EditableOverlay then
			if not HeatmapRenderer.renderEditable(state, v11, noiseElapsed, v10, module2, module3, heatColor) then
				HeatmapRenderer.fallbackToGrid(state, v11, clientVisual, janitor, module2, AssetService)
			end
		else
			state.Config = clientVisual
			HeatmapRenderer.renderGridCells(state, v11, noiseElapsed, v10, module2, module3, heatColor, v12)
		end

		total = 0
	end))
end

function HeatwaveClientExecutor:Stop() end

return HeatwaveClientExecutor