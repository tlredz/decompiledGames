game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ProximityPromptService")
game:GetService("RunService")
local TweenService = game:GetService("TweenService")
require(ReplicatedStorage.Utilities.Sound)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
require(ReplicatedStorage.Client.Controllers.NotificationController)
require(ReplicatedStorage.Utilities.PlayerLocation)
require(ReplicatedStorage.Utilities.TweenItemOnCurve)
require(ReplicatedStorage.Utilities.CinematicCameraFocus)
require(ReplicatedStorage.Client.Controllers.PlayerAnimationController)
local JumpUtil = require(ReplicatedStorage.Utilities.JumpUtil)
local ModelUtil = require(ReplicatedStorage.Utilities.ModelUtil)
local VFXUtil_Version2 = require(ReplicatedStorage.Utilities.VFXUtil_Version2)
local TransitionHelper = require(ReplicatedStorage.Utilities.TransitionHelper)
local LocalModules = ReplicatedStorage.LocalModules
local Janitor = require(ReplicatedStorage.Packages.Janitor)
require(LocalModules.Spring)
local PlayerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local hud = PlayerGui:WaitForChild("HUD")
local ScoreTracker = PlayerGui:WaitForChild("ScoreTracker")
local LocalPlayer = Players.LocalPlayer
local minigame = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("MiniQuest"):WaitForChild("Flappy").Minigame
local remoteEvent = GetRemoteEvent("GemInteraction")
local clone = nil
local triggeredConnection = nil
local FlappyRings = {}
local v = -1.5
local v2 = 0
local playbackSpeed = 0.5
local ding = minigame.Ding
local v3 = 0
local flag = false

local function LoadBirdAnim(clone2) -- 2 equivalent calls inferred from this helper
	local animator = clone2:WaitForChild("AnimationController"):WaitForChild("Animator")
	animator:LoadAnimation(animator:WaitForChild("Fly")):Play()
end

function FlappyRings:Flap()
	if not FlappyRings.Running or flag then
		return
	end

	flag = true
	task.delay(0.1, function()
		flag = false
	end)
	v3 = 1.25
	minigame.Flap.PlaybackSpeed = math.random(95, 105) / 100
	minigame.Flap:Play()
end

function FlappyRings:screenColorBurst(imageColor: Color3, imageTransparency: number, duration: number, duration2: number)
	local clone2 = minigame.ScreenColorBurst:Clone()
	clone2.Parent = PlayerGui
	clone2.Burst.ImageColor3 = imageColor
	clone2.Burst.ImageTransparency = 1
	local tween = TweenService:Create(
		clone2.Burst,
		TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ ImageTransparency = imageTransparency }
	)
	local tween2 = TweenService:Create(
		clone2.Burst,
		TweenInfo.new(duration2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ ImageTransparency = 1 }
	)
	tween:Play()
	VFXUtil_Version2:cleanTween(tween):bindTo(function()
		VFXUtil_Version2:cleanTween(tween2):bindTo(function()
			clone2:Destroy()
		end)
		tween2:Play()
	end)
end

function FlappyRings:playRingEffect(parent)
	local ringColor = parent:GetAttribute("ringColor")
	local vfx = parent.Vfx
	local bonus = parent:GetAttribute("Bonus")
	local tweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	local clone2 = minigame.Parent.Beam:Clone()
	clone2:PivotTo(vfx.CFrame)
	clone2:ScaleTo(bonus and 6.5 or 10.5)

	for _, effect in pairs(clone2:GetDescendants()) do
		if effect:IsA("ParticleEmitter") or effect:IsA("Beam") then
			effect.Color = ColorSequence.new(ringColor)
		end
	end

	VFXUtil_Version2:emitExisting(clone2)
	clone2.Parent = parent
	local width = bonus and 45 or 60
	local tween = TweenService:Create(clone2.Beam.Beam, tweenInfo, {
		Width0 = width,
		Width1 = width
	})
	local tween2 = TweenService:Create(clone2.Beam.Beam2, tweenInfo, {
		Width0 = width,
		Width1 = width
	})
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = 0
	numberValue:GetPropertyChangedSignal("Value"):Connect(function()
		clone2.Beam.Beam.Transparency = NumberSequence.new(numberValue.Value)
		clone2.Beam.Beam2.Transparency = NumberSequence.new(numberValue.Value)
	end)
	local tween3 = TweenService:Create(numberValue, tweenInfo, { Value = 1 })
	VFXUtil_Version2:cleanTween(tween3):bindTo(function()
		numberValue:Destroy()
	end)
	tween3:Play()
	VFXUtil_Version2:cleanTween(tween):Play()
	VFXUtil_Version2:cleanTween(tween2):Play()
	task.delay(3, function()
		clone2:Destroy()
	end)

	if not LocalPlayer:GetAttribute("ReduceMotion") then
		FlappyRings:screenColorBurst(ringColor, 0.8, 0.25, 0.5)
	end

	for _, part in parent:GetChildren() do
		if not (part:IsA("BasePart") and part.Transparency ~= 1) then
			continue
		end

		part:ClearAllChildren()
		TweenService:Create(part, tweenInfo, { Transparency = 1 }):Play()
	end
end

function FlappyRings:_updateScore()
	ScoreTracker.BirdScore.Visible = true
	ScoreTracker.BirdScore.Title.Text = FlappyRings.Score
	ScoreTracker.BirdScore.Title2.Text = FlappyRings.Score
end

function FlappyRings:_playRingSound()
	ding.PlaybackSpeed = playbackSpeed
	ding:Play()
	playbackSpeed *= 1.0594630943592953

	if playbackSpeed >= 2.5 then
		playbackSpeed /= 5
	end
end

function FlappyRings:_incrementScore(p)
	FlappyRings.Score += p and 3 or 1
	warn("SCORE: ", FlappyRings.Score)
	FlappyRings:_playRingSound()

	if FlappyRings.Winner then
		return
	end

	FlappyRings:_updateScore()

	if FlappyRings.Score >= 35 then
		FlappyRings:_Win()
	end
end

local function typewriterEffect(p, value, value2)
	p.Text = ""
	local v4 = value2 or 0.05

	for i = 1, #value do
		p.Text = string.sub(value, 1, i)
		task.wait(v4)
	end
end

function FlappyRings:_Win()
	FlappyRings.Winner = true
	task.delay(2, function()
		remoteEvent:FireServer("Flappy", true)
	end)

	if triggeredConnection then
		triggeredConnection:Disconnect()
		triggeredConnection = nil

		if clone then
			clone:Destroy()
		end
	end

	ScoreTracker.BirdScore.Title.Text = ""
	ScoreTracker.BirdScore.Title2.Text = ""

	for i = 1, 6 do
		local text = string.sub("GOOD!!", 1, i)
		ScoreTracker.BirdScore.Title.Text = text
		ScoreTracker.BirdScore.Title2.Text = text
		task.wait(0.3)
	end

	task.wait(3)
	FlappyRings:End()
end

function FlappyRings:Start()
	if FlappyRings.Running then
		return
	end

	FlappyRings.Running = true
	FlappyRings.Winner = nil
	FlappyRings.Janitor = Janitor.new()
	local clone2 = minigame.Rig:Clone()
	clone2.Parent = workspace.Debris
	FlappyRings.Janitor:Add(clone2)
	local v4 = clone2:GetPivot().Position.Y + 50
	local v5 = clone2:GetPivot().Position.Y - 45
	TransitionHelper:PlayTransition(function()
		hud.Enabled = false
		ScoreTracker.Enabled = true
		LocalPlayer:SetAttribute("BUSY", true)
		FlappyRings.Janitor:Add(function()
			workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
			hud.Enabled = true
			ScoreTracker.Enabled = false
			ScoreTracker.BirdScore.Visible = false
			LocalPlayer:SetAttribute("BUSY", nil)
		end)
		LoadBirdAnim(clone2) -- inferred equivalent call
		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
		workspace.CurrentCamera.CFrame = minigame.Camera.CFrame
		workspace.CurrentCamera.FieldOfView = 70
		FlappyRings.Score = 0
		FlappyRings:_updateScore()
	end)
	local v6 = {}

	local function checkRingCollisions()
		local overlapParams = OverlapParams.new()
		overlapParams.FilterType = Enum.RaycastFilterType.Include
		overlapParams.FilterDescendantsInstances = { workspace.Debris }
		local partsInPart = workspace:GetPartsInPart(clone2.BirdHitbox, overlapParams)

		for _, v7 in ipairs(partsInPart) do
			if v7.Name ~= "Hitbox" or v6[v7] then
				continue
			end

			v6[v7] = true
			local v8 = v7
			task.spawn(function()
				FlappyRings:_incrementScore(v8.Parent:GetAttribute("Bonus"))
			end)
			FlappyRings:playRingEffect(v7.Parent)
		end
	end

	v3 = 0
	local janitor = FlappyRings.Janitor
	local RunService = game:GetService("RunService")
	janitor:Add(RunService.Heartbeat:Connect(function(dt)
		if not FlappyRings.Running then
			return
		end

		local position = clone2:GetPivot().Position
		v3 = math.max(v3 + -0.05 * dt * 60, v)
		local v7 = position.Y + v3 * dt * 60

		if v4 <= v7 then
			warn("HIT CEILING")
			v7 = v4
			v3 = 0
		end

		if v7 <= v5 then
			warn("FELL TOO FAR")
			v7 = v5
			v3 = 0
		end

		if v3 <= 0 then
			v2 = math.min(v2 + 165 * dt, 25)
		else
			v2 = -35
		end

		if v7 then
			position = Vector3.new(position.X, v7, position.Z) or position
		end

		clone2:PivotTo(CFrame.new(position) * CFrame.Angles(1.5707963267948966, math.rad(v2), 1.5707963267948966))
		checkRingCollisions()
	end))
	local pinkRing = minigame.Parent.Rings.PinkRing
	local goldRing = minigame.Parent.Rings.GoldRing
	local v7 = math.round(minigame.Start.Size.Y / 2 * 100)
	local v8 = nil

	local function getNextY()
		local v9

		repeat
			v9 = math.random(-v7, v7)
		until v8 == nil or math.abs(v9 - v8) >= 700

		v8 = v9
		return v9 / 100
	end

	local flag2 = false
	v = 0
	ScoreTracker.Tip.Visible = true
	FlappyRings.Jumped = nil
	FlappyRings.Janitor:Add(JumpUtil.OnPress:Connect(function()
		FlappyRings.Jumped = true
		FlappyRings:Flap()
	end))

	repeat
		task.wait(0.1)
	until FlappyRings.Jumped

	ScoreTracker.Tip.Visible = false
	v = -1.5
	local count = 0

	while not FlappyRings.Winner and FlappyRings.Running do
		local clone3

		if flag2 then
			clone3 = goldRing:Clone()
		else
			clone3 = pinkRing:Clone()
		end

		local cframe = CFrame.new(0, getNextY(), 0)
		clone3:PivotTo(minigame.Start.CFrame * cframe * CFrame.Angles(1.5707963267948966, 0, 0))
		clone3.Parent = workspace.Debris
		ModelUtil:TweenModel(
			clone3,
			clone3:GetPivot() * CFrame.new(0, 170, 0),
			TweenInfo.new(4.5, Enum.EasingStyle.Linear),
			function()
				clone3:Destroy()
			end
		)
		count += 1

		if count < 5 then
			task.wait(2)
		elseif count % 5 == 0 then
			task.wait(0.45)
			flag2 = true
		elseif flag2 then
			task.wait(0.45)
			flag2 = false
		else
			task.wait(math.random(95, 140) / 100)
		end
	end
end

function FlappyRings:End()
	warn("END")

	if not FlappyRings.Running then
		return
	end

	FlappyRings.Running = false
	TransitionHelper:PlayTransition(function()
		if FlappyRings.Janitor then
			FlappyRings.Janitor:Destroy()
			FlappyRings.Janitor = nil
		end
	end)
end

function FlappyRings.Init(_)
	clone = minigame.Parent:WaitForChild("Trigger"):Clone()
	clone.Parent = workspace.Debris
	triggeredConnection = clone:WaitForChild("Hitbox"):WaitForChild("ProximityPrompt").Triggered:Connect(function(player)
		if player ~= LocalPlayer then
			return
		end

		FlappyRings:Start()
	end)
	LoadBirdAnim(clone) -- inferred equivalent call
end

return FlappyRings