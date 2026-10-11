local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
require(ReplicatedStorage.Utilities.Sound)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
require(ReplicatedStorage.Client.Controllers.NotificationController)
local PlayerLocation = require(ReplicatedStorage.Utilities.PlayerLocation)
local TweenItemOnCurve = require(ReplicatedStorage.Utilities.TweenItemOnCurve)
local CinematicCameraFocus = require(ReplicatedStorage.Utilities.CinematicCameraFocus)
local PlayerAnimationController = require(ReplicatedStorage.Client.Controllers.PlayerAnimationController)
local QuickAnimator = require(ReplicatedStorage.Utilities.QuickAnimator)
local VFXUtil = require(ReplicatedStorage.Utilities.VFXUtil)
local LocalModules = ReplicatedStorage.LocalModules
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Spring = require(LocalModules.Spring)
local scoreTracker = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ScoreTracker")
local LocalPlayer = Players.LocalPlayer
local miniQuest = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("MiniQuest")
local remoteEvent = GetRemoteEvent("GemInteraction")
local remoteEvent2 = GetRemoteEvent("GetStunned")
local volleyball = miniQuest:WaitForChild("Volleyball")
local Volleyball = {}
local v = 1
local flag = false
local v2 = {}

local function getRandomPointInPart(instance) -- 1 equivalent call inferred from this helper
	local size = instance.Size
	local cframe = instance.CFrame
	local v3 = (math.random() - 0.5) * size.X
	local v4 = (math.random() - 0.5) * size.Z
	return (cframe:PointToWorldSpace((Vector3.new(v3, size.Y / 2, v4))))
end

local function SpawnVFX(_) end

local function raycastDownToTerrain(p)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { workspace.Terrain }
	local raycastResult = workspace:Raycast(p, createVector(0, -100, 0), raycastParams)

	if raycastResult then
		return raycastResult.Position, raycastResult.Material, raycastResult.Normal
	end

	return nil
end

function Volleyball:_IncrementScore()
	Volleyball.Score += 1
	warn("SCORE: ", Volleyball.Score)

	if Volleyball.Winner then
		return
	end

	Volleyball:_updateScore()

	if Volleyball.Score >= 20 then
		Volleyball:_Win()
	end
end

function Volleyball:_updateScore()
	scoreTracker.VolleyScore.Visible = true
	scoreTracker.VolleyScore.Title.Text = Volleyball.Score .. "/" .. 20
end

function Volleyball:_Win()
	Volleyball.Winner = true
	warn("WINNER")
	task.delay(2, function()
		remoteEvent:FireServer("Beachball", true)
	end)
	scoreTracker.VolleyScore.Title.Text = ""

	for i = 1, 11 do
		local text = string.sub("GREAT JOB!!", 1, i)
		scoreTracker.VolleyScore.Title.Text = text
		task.wait(0.15)
	end

	task.wait(3)
	Volleyball:End()
end

function Volleyball:ReturnBallToServer(clone, position)
	if not clone and position then
		clone = volleyball.BeachBall:Clone()
		clone.Position = position
		warn("debug making new one")
	end

	TweenItemOnCurve({
		Object = clone,
		Target = volleyball.ServerSpot.CFrame,
		MiddleHeight = 25,
		ShouldSpin = true,
		Speed = 8,
		ShouldRemove = true
	})
end

function Volleyball:_CleanUpBall(instance)
	for k, v3 in v2 do
		if v3.Ball == instance then
			table.remove(v2, k)
		end
	end

	task.spawn(function()
		local clone = volleyball.Emitter:Clone()
		clone.Position = instance.Position + createVector(0, 3, 0)
		clone.Parent = workspace.Debris
		VFXUtil:EmitAll(clone)
		task.wait(0.5)
		TweenService:Create(instance, TweenInfo.new(1), { Size = createVector(0, 0, 0) }):Play()
		task.wait(1)
		clone:Destroy()
		instance:Destroy()
	end)
end

function Volleyball:LaunchBallToZone(position: Vector3, p)
	local clone

	if p then
		clone = volleyball.Coconut:Clone()
	else
		clone = volleyball.BeachBall:Clone()
	end

	clone.Position = volleyball.ServerSpot.Position
	clone.Parent = workspace.Debris
	local cframe = CFrame.new(position)
	local magnitude = (clone.Position - position).Magnitude
	local speed = math.clamp(v, 1, 3) * 8

	if magnitude > 0 and not p then
		speed = math.min(speed, magnitude / 1.5)
	end

	local v3 = magnitude / speed
	local now = os.clock()
	table.insert(v2, {
		Ball = clone,
		ActiveTime = now + v3 * 0.9,
		Visual = Volleyball:CreateVisual(position, v3, p)
	})
	local tweenItemOnCurve = TweenItemOnCurve({
		Object = clone,
		Target = cframe,
		MiddleHeight = 25,
		Speed = speed,
		ShouldSpin = true,
		Callback = function()
			clone:SetAttribute("Active", nil)

			if clone:GetAttribute("WasHit") and not p then
				return
			end

			Volleyball:_CleanUpBall(clone)
		end,
		SkipYield = true
	})
	clone.Touched:Connect(function(otherPart)
		if not clone:GetAttribute("Active") or clone:GetAttribute("WasHit") then
			return
		end

		local playerFromCharacter = Players:GetPlayerFromCharacter(otherPart.Parent)

		if
			not playerFromCharacter
			or playerFromCharacter ~= LocalPlayer
			or otherPart.Parent.Humanoid:GetAttribute("STUNNED")
		then
			return
		end

		clone:SetAttribute("WasHit", true)

		if p then
			remoteEvent2:FireServer(3)
			return
		end

		PlayerAnimationController:Play("Throw")
		task.wait(0.05)
		tweenItemOnCurve:Cancel()

		for k, v4 in v2 do
			if v4.Ball ~= clone then
				continue
			end

			table.remove(v2, k)
			v4.Visual:Destroy()
		end

		task.spawn(function()
			Volleyball:_IncrementScore()
		end)
		Volleyball:ReturnBallToServer(clone)
	end)
end

function Volleyball:CreateVisual(worldPosition, time, p)
	local attachment = Instance.new("Attachment")
	attachment:AddTag("CircleProjection")

	if not p then
		attachment:SetAttribute("Color", BrickColor.Blue().Color)
	end

	attachment:SetAttribute("Theme", "Summer")
	attachment:SetAttribute("Diameter", p and 8.5 or 4.5)
	attachment:SetAttribute("Time", time)
	attachment.WorldPosition = worldPosition
	attachment.Parent = workspace.Terrain
	return attachment
end

function Volleyball:SetupNPC()
	local clone = volleyball.VolleyNPC:Clone()
	clone.Parent = workspace.Debris
	Volleyball.Animator = QuickAnimator.new(clone, {
		Throw = 135577978700165,
		Wave = 89910391076638,
		Idle = 97957403393572
	})
	Volleyball.Animator:Play("Idle")
	local track = Volleyball.Animator:GetTrack("Wave")
	track.Looped = false
	clone.PrimaryPart.ProximityPrompt.Triggered:Connect(function(player)
		if player ~= LocalPlayer then
			return
		end

		remoteEvent:FireServer("Beachball")
	end)
end

function Volleyball:SetCamera()
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	CinematicCameraFocus:SaveCameraInfo()
	Spring.target(workspace.CurrentCamera, 0.7, 2, { CFrame = volleyball.Camera.CFrame })
end

function Volleyball.Start(_)
	if flag then
		return
	end

	flag = true
	LocalPlayer:SetAttribute("BUSY", true)
	warn("START")
	local hud = game.Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("HUD")

	if hud then
		hud.Enabled = false
	end

	scoreTracker.Enabled = true
	Volleyball.Janitor = Janitor.new()
	local clone = volleyball.Walls:Clone()
	clone.Parent = workspace.Debris
	Volleyball.Janitor:Add(clone)
	local character = LocalPlayer.Character

	if character then
		character:PivotTo(CFrame.new(volleyball.StartPoint.Position))
	end

	ReplicatedStorage:SetAttribute("ForcedWalkSpeed", 18)
	Volleyball.Animator:Play("Wave")
	Volleyball.Score = 0
	Volleyball:_updateScore()
	Volleyball:SetCamera()
	task.wait(1)
	local zone = volleyball.Zone
	Volleyball.Janitor:Add(RunService.Heartbeat:Connect(function(_)
		local character2 = LocalPlayer.Character

		if not (character2 and character2:FindFirstChild("HumanoidRootPart")) then
			return
		end

		local now = os.clock()

		for _, v3 in v2 do
			if not (v3.Ball:GetAttribute("WasHit") or now < v3.ActiveTime) then
				v3.Ball:SetAttribute("Active", true)
			end
		end
	end))
	local character2 = LocalPlayer.Character
	local count = 0

	while not Volleyball.Winner and flag do
		if not (character2 and character2.Parent) then
			break
		end

		count += 1
		task.spawn(function()
			local v3 = count % 3 == 0
			local v4

			if v3 then
				local v5 = math.random(-5, 5)
				local v6 = math.random(-5, 5)
				v4 = character2.PrimaryPart.Position + Vector3.new(v5, 0, v6)
			else
				v4 = getRandomPointInPart(zone) -- inferred equivalent call
			end

			local v5, _, _ = raycastDownToTerrain(v4 + createVector(0, 5, 0))
			Volleyball:LaunchBallToZone(v5, v3)
		end)
		Volleyball.Animator:Play("Throw")
		task.wait(2 / v)
		v = math.clamp(v + 0.1, 1, 2.5)
	end
end

function Volleyball:End()
	if not flag then
		return
	end

	warn("END")
	LocalPlayer:SetAttribute("BUSY", nil)
	flag = false
	ReplicatedStorage:SetAttribute("ForcedWalkSpeed", nil)

	if Volleyball.Janitor then
		Volleyball.Janitor:Destroy()
		Volleyball.Janitor = nil
	end

	Volleyball.Animator:Play("Wave")
	CinematicCameraFocus:ReturnToPlayer(0.5)
	local hud = game.Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("HUD")

	if hud then
		hud.Enabled = true
	end

	scoreTracker.VolleyScore.Visible = false
	scoreTracker.Enabled = false

	for _, v3 in ipairs(v2) do
		if v3.Ball then
			v3.Ball:Destroy()
		end
	end

	table.clear(v2)
end

function Volleyball.Init(_)
	PlayerLocation:CreateTracker()
	remoteEvent2.OnClientEvent:Connect(function(duration: number)
		PlayerAnimationController:Play("Stunned")
		task.wait(duration)
		PlayerAnimationController:Stop("Stunned")
	end)
	Volleyball:SetupNPC()
end

return Volleyball