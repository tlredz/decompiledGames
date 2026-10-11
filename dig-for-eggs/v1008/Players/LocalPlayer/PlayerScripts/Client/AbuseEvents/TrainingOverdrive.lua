local createVector = vector.create
local Players = game:GetService("Players")
game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local SmashConfig = require(script.Parent.SmashConfig)
local VisualConfig = require(script.Parent.VisualConfig)
local Giant = require(script.Parent.Parent.LiveAdmin.Giant)
local Effects = require(script.Parent.Parent.LiveAdmin.Effects)
local OverdriveTetherEffects = require(script.Parent.OverdriveTetherEffects)
local CaptureInput = require(script.Parent.CaptureInput)
local TrainingOverdrive = {}
local LocalPlayer = Players.LocalPlayer

local function getConfig() -- 2 equivalent calls inferred from this helper
	return VisualConfig.getEvent(VisualConfig.EventKinds.TrainingOverdrive)
end

local function now() -- 13 equivalent calls inferred from this helper
	return Workspace:GetServerTimeNow()
end

local function getLocalPlayerPosition() -- 1 equivalent call inferred from this helper
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
		return humanoidRootPart.Position
	end

	return nil
end

local function faceLocalPlayer(p) -- 2 equivalent calls inferred from this helper
	Giant.facePosition(p.Giant, getLocalPlayerPosition()) -- inferred equivalent call
end

local function createAnchorPart(parent, position)
	local part = Instance.new("Part")
	part.Name = "OverdriveSkySource"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = createVector(1, 1, 1)
	part.CFrame = CFrame.new(position)
	part.Parent = parent
	return part
end

local function createOverlay(p)
	local config = getConfig() -- inferred equivalent call
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "LiveOverdrivePressure"
	screenGui.DisplayOrder = 34
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

	local function edge(name, position, size, rotation)
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.BackgroundColor3 = config.VignetteColor
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Position = position
		frame.Size = size
		frame.Parent = screenGui
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = rotation
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.28),
			NumberSequenceKeypoint.new(1, 1)
		})
		uiGradient.Parent = frame
		return frame
	end

	p.Overlay = screenGui
	p.OverlayEdges = {
		edge("Left", UDim2.fromScale(0.055, 0.5), UDim2.fromScale(0.11, 1), 0),
		edge("Right", UDim2.fromScale(0.945, 0.5), UDim2.fromScale(0.11, 1), 180),
		edge("Top", UDim2.fromScale(0.5, 0.065), UDim2.fromScale(1, 0.13), 90),
		(edge("Bottom", UDim2.fromScale(0.5, 0.935), UDim2.fromScale(1, 0.13), 270))
	}
end

local function pulseOverlay(data, p)
	if not (data.Overlay and data.Overlay.Parent) then
		return
	end

	for _, overlayEdge in data.OverlayEdges do
		local backgroundColor

		if p then
			backgroundColor = data.Config.ApexColor
		else
			backgroundColor = data.Config.VignetteColor
		end

		overlayEdge.BackgroundColor3 = backgroundColor
		overlayEdge.BackgroundTransparency = p and 0.42 or 0.62
		TweenService:Create(
			overlayEdge,
			TweenInfo.new(p and 1.1 or 0.7, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ BackgroundTransparency = 0.88 }
		):Play()
	end
end

local function runThunder(data)
	local random = Random.new(data.State.seed + 7)

	while not data.Destroyed do
		task.wait(random:NextNumber(data.Config.ThunderMinSeconds, data.Config.ThunderMaxSeconds))

		if data.Destroyed or now() >= data.State.endTime then -- inferred equivalent call
			break
		end

		pulseOverlay(data, false)
		Effects.playSound(SmashConfig.ImpactSoundId, random:NextNumber(0.55, 0.9), random:NextNumber(0.82, 1.18))
		Effects.shake(0.45, 0.25)
	end
end

local function createSource(state)
	local parent = Giant.getHammerHandle(state.Giant) or Giant.getHead(state.Giant)

	if not parent then
		local folder = state.Folder
		local v = state.Baseplate.Position + createVector(0, 300, 0)
		parent = Instance.new("Part")
		parent.Name = "OverdriveSkySource"
		parent.Anchored = true
		parent.CanCollide = false
		parent.CanQuery = false
		parent.CanTouch = false
		parent.CastShadow = false
		parent.Transparency = 1
		parent.Size = createVector(1, 1, 1)
		parent.CFrame = CFrame.new(v)
		parent.Parent = folder
	end

	local attachment = Instance.new("Attachment")
	attachment.Name = "OverdriveSource"
	attachment.Parent = parent
	state.SourceAttachment = attachment
	return attachment
end

local function runSlam(state)
	if state.Tethers then
		return
	end

	local config = state.Config
	local source = createSource(state)
	state.Tethers = OverdriveTetherEffects.create(state.Folder, source, state.State.id, state.State.seed)
	faceLocalPlayer(state) -- inferred equivalent call
	Giant.holdHammerRaised(state.Giant)

	if not state.LiftRumble and now() < state.State.endTime then -- inferred equivalent call
		state.LiftRumble = Effects.playSound(
			SmashConfig.RumbleSoundId,
			SmashConfig.RumbleSoundVolume,
			SmashConfig.RumbleSoundPlaybackSpeed
		)

		if state.LiftRumble then
			state.LiftRumble.Looped = true
		end
	end

	if now() - (state.State.startTime + config.SlamSeconds) < 1 then -- inferred equivalent call
		Effects.flash(0.55, config.BoltColor, 0.7)
		Effects.playSound(
			SmashConfig.HammerHitSoundId,
			SmashConfig.HammerHitSoundVolume,
			SmashConfig.HammerHitSoundPlaybackSpeed
		)
		Effects.playSound(
			SmashConfig.ImpactSoundId,
			SmashConfig.ImpactSoundVolume,
			SmashConfig.ImpactSoundPlaybackSpeed
		)
		Effects.shake(3, 0.85)
	end

	Effects.setSky({
		Ambient = config.AmbientColor,
		OutdoorAmbient = config.OutdoorAmbientColor,
		ColorShift_Top = config.SkyColor,
		FogColor = config.FogColor,
		FogEnd = config.FogEnd
	}, 1.2)
	pulseOverlay(state, false)
	task.spawn(runThunder, state)
end

local function runApex(p) -- 1 equivalent call inferred from this helper
	if p.Destroyed then
		return
	end

	pulseOverlay(p, true)
end

function TrainingOverdrive.create(state, data)
	local config = getConfig() -- inferred equivalent call
	local folder = Instance.new("Folder")
	folder.Name = "LiveOverdrive"
	folder.Parent = data.Folder
	local v = {
		ApexPlayed = false,
		Baseplate = data.Baseplate,
		Config = config,
		Destroyed = false,
		Folder = folder,
		Giant = data.Giant,
		LiftRumble = nil,
		PlotsFolder = data.PlotsFolder,
		State = state,
		ThrowReleasePlayed = false
	}
	createOverlay(v)
	v.Input = CaptureInput.create(state.id, config.CaptureAttribute)
	task.spawn(function()
		local v2 = state.startTime + config.SlamSeconds
		local v3 = v2 + config.LiftSeconds
		local v4 = v3 + config.LowerSeconds

		if now() < v2 - 0.2 then -- inferred equivalent call
			task.wait((math.max(0, state.startTime - now()))) -- inferred equivalent call

			if v.Destroyed then
				return
			end

			if now() < v2 - 0.2 then -- inferred equivalent call
				faceLocalPlayer(v) -- inferred equivalent call
				Giant.swingHammer(v.Giant, {
					HoldAfterImpact = true,
					Elapsed = math.max(0, now() - state.startTime) -- inferred equivalent call
				})
			end
		end

		task.wait((math.max(0, v2 - now()))) -- inferred equivalent call

		if v.Destroyed then
			return
		end

		if now() < v4 then -- inferred equivalent call
			runSlam(v)
		end

		task.wait((math.max(0, v3 - now()))) -- inferred equivalent call

		if v.Destroyed then
			return
		end

		if now() - v3 < 0.5 then -- inferred equivalent call
			runApex(v) -- inferred equivalent call
		end

		task.wait((math.max(0, v4 - now()))) -- inferred equivalent call

		if v.Destroyed then
			return
		end

		OverdriveTetherEffects.destroy(v.Tethers)
		v.Tethers = nil
		Giant.restHammer(v.Giant)
		task.wait((math.max(0, state.endTime - now()))) -- inferred equivalent call

		if not v.Destroyed then
			TrainingOverdrive.destroy(v)
		end
	end)
	return v
end

function TrainingOverdrive:destroy()
	if not self or self.Destroyed then
		return
	end

	self.Destroyed = true
	CaptureInput.destroy(self.Input)
	Giant.restHammer(self.Giant)
	Effects.restoreSky(1.8)

	if self.LiftRumble then
		Effects.fadeOutSound(self.LiftRumble, SmashConfig.RumbleFadeSeconds)
		self.LiftRumble = nil
	end

	OverdriveTetherEffects.destroy(self.Tethers)

	if self.SourceAttachment and self.SourceAttachment.Parent then
		self.SourceAttachment:Destroy()
	end

	if self.Overlay and self.Overlay.Parent then
		local overlay = self.Overlay

		for _, overlayEdge in self.OverlayEdges do
			TweenService:Create(overlayEdge, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
		end

		task.delay(0.65, function()
			if overlay.Parent then
				overlay:Destroy()
			end
		end)
	end

	if self.Folder.Parent then
		self.Folder:Destroy()
	end
end

return TrainingOverdrive