local createVector = vector.create
game:GetService("CollectionService")
game:GetService("ContentProvider")
game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local eventEffects = require(ReplicatedStorage.eventEffects)
local VFXUtil_Version2 = require(ReplicatedStorage.Utilities.VFXUtil_Version2)
local Ball = {
	currentBall = nil,
	connections = {},
	spawnBallDebounce = 0,
	events = {
		spawnRollBall = GetRemoteEvent("spawnRollBall")
	}
}
local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Include

local function checkBall(instance) -- 3 equivalent calls inferred from this helper
	if not Ball.currentBall then
		return
	end

	overlapParams.FilterDescendantsInstances = { Ball.currentBall }
	return #workspace:GetPartBoundsInBox(instance.CFrame, instance.Size, overlapParams) > 0
end

local function clearRollBall() -- 3 equivalent calls inferred from this helper
	Ball.currentBall:Destroy()
	Ball.currentBall = nil
	Ball.ballParticles:Destroy()
	Ball.ballParticles = nil
end

function Ball.init(_)
	if not Ball.didInit then
		Ball.didInit = true
	end

	Ball.debris = Instance.new("Folder")
	Ball.debris.Name = "BallRollDebris_Client"
	Ball.debris.Parent = workspace
	Ball:Start()
end

function Ball:End()
	local ballRolling = Ball.debris:FindFirstChild("BallRolling")

	for _, connection in pairs(Ball.connections) do
		connection:Disconnect()
	end

	for k, oldLightingSetting in pairs(Ball.oldLightingSettings) do
		Lighting[k] = oldLightingSetting
	end

	table.clear(Ball.connections)
	eventEffects.KATSEYE:explodeRollBall(Ball.currentBall, ballRolling.End, function()
		clearRollBall() -- inferred equivalent call
		local clone = ReplicatedStorage.Assets.CharmQuest.CharmTemplates["3"]:Clone()
		clone:PivotTo(ballRolling.End.RevealCharm.WorldCFrame)
		clone.Parent = Ball.debris
		return clone
	end, function()
		GetRemoteEvent("CharmRemote"):FireServer(3)
		ballRolling.Parent:Destroy()
	end)
end

function Ball:Start()
	local clone = ReplicatedStorage.Assets.BallRoll.BallRolling:Clone()
	clone.Parent = Ball.debris
	local ripcurrents = clone:WaitForChild("ripcurrents")

	for _, child in pairs(ripcurrents:GetChildren()) do
		child.waterSFX:Play()
	end

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.IgnoreWater = true
	local v = false

	local function startMove(raycastResult: RaycastResult)
		Ball.ballParticles.Position = raycastResult.Position + Vector3.new(0, Ball.ballParticles.Size.Y / 2, 0)
		VFXUtil_Version2:enableExisting(Ball.ballParticles, true)

		if not Ball.currentBall["0"].Moving.IsPlaying then
			Ball.currentBall["0"].Moving:Play()
		end

		v = true
	end

	local function endMove() -- 2 equivalent calls inferred from this helper
		VFXUtil_Version2:enableExisting(Ball.ballParticles, false)
		Ball.currentBall["0"].Moving:Stop()
		v = false
	end

	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if not (Ball.currentBall and Ball.ballParticles) then
			return
		end

		if checkBall(clone.Hitbox) then -- inferred equivalent call
			if checkBall(clone.End) then -- inferred equivalent call
				endMove() -- inferred equivalent call
				Ball:End()
			else
				for _, child in pairs(ripcurrents:GetChildren()) do
					if checkBall(child) then -- inferred equivalent call
						Ball.currentBall.PushForce.Force = child.CFrame.LookVector * child:GetAttribute("strength")
					end
				end

				raycastParams.FilterDescendantsInstances = { LocalPlayer.Character, Ball.currentBall }
				local raycastResult = workspace:Raycast(
					Ball.currentBall.Position,
					Vector3.new(0, -(Ball.currentBall.Size.Y / 2 * 1.25), 0),
					raycastParams
				)

				if raycastResult and Ball.currentBall.AssemblyLinearVelocity.Magnitude > 1 then
					startMove(raycastResult)
					return
				end

				endMove() -- inferred equivalent call
			end
		else
			clearRollBall() -- inferred equivalent call
		end
	end)
	table.insert(Ball.connections, renderSteppedConnection)
	local clone2 = ReplicatedStorage.Assets.BallRoll.BallSelect:Clone()
	clone2.Parent = Ball.debris
	local triggeredConnection = clone2.SpawnBall.Triggered:Connect(function()
		Ball:spawn(clone2)
	end)
	table.insert(Ball.connections, triggeredConnection)
	Ball.oldLightingSettings = { GeographicLatitude = Lighting.GeographicLatitude }
	Lighting.GeographicLatitude = 135
	local clone_2 = ReplicatedStorage.Assets.BallRoll.Fake:Clone()
	clone_2.Parent = Ball.debris
end

function Ball:spawn(p)
	if not Ball.didInit or tick() - Ball.spawnBallDebounce < 2 then
		return
	end

	if Ball.currentBall then
		clearRollBall() -- inferred equivalent call
	end

	local worldCFrame = Ball.debris:FindFirstChild("BallRolling"):WaitForChild("Start"):WaitForChild("BallSpawn").WorldCFrame
	Ball.currentBall = ReplicatedStorage.Assets.BallRoll.Ball:Clone()
	Ball.currentBall.CFrame = worldCFrame
	Ball.currentBall.Parent = Ball.debris
	local size = Ball.currentBall.Size
	Ball.currentBall.Size = createVector(0, 0, 0)
	VFXUtil_Version2:cleanTween(TweenService:Create(
		Ball.currentBall,
		TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Size = size }
	)):Play()
	Ball.spawnBallDebounce = tick()
	Ball.ballParticles = ReplicatedStorage.Assets.BallRoll.BallParticles:Clone()
	Ball.ballParticles.CFrame = Ball.currentBall.CFrame
	Ball.ballParticles.Parent = Ball.debris
	Ball.currentBall["0"].Spawn:Play()
	task.delay(0.15, function()
		Ball.currentBall["0"].Land:Play()
	end)
	local v = VFXUtil_Version2:highlight(false)
	v:setParent(p)
	v:setColor(Color3.fromRGB(255, 255, 255))
	v:ping(TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true), {
		FillTransparency = 0.2
	})
	VFXUtil_Version2:cleanTween(TweenService:Create(
		p,
		TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
		{
			Size = p.Size * 0.75
		}
	)):Play()
	task.delay(0.4, function()
		v:destroy()
	end)
end

return Ball