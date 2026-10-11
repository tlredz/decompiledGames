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
local BallRoll = {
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
	if not BallRoll.currentBall then
		return
	end

	overlapParams.FilterDescendantsInstances = { BallRoll.currentBall }
	return #workspace:GetPartBoundsInBox(instance.CFrame, instance.Size, overlapParams) > 0
end

local function clearRollBall() -- 3 equivalent calls inferred from this helper
	BallRoll.currentBall:Destroy()
	BallRoll.currentBall = nil
	BallRoll.ballParticles:Destroy()
	BallRoll.ballParticles = nil
end

function BallRoll.init(_)
	if not BallRoll.didInit then
		BallRoll.didInit = true
	end

	BallRoll.debris = Instance.new("Folder")
	BallRoll.debris.Name = "BallRollDebris_Client"
	BallRoll.debris.Parent = workspace
	BallRoll:Start()
end

function BallRoll:End()
	local seishinZenLand = workspace:WaitForChild("Freeplay"):WaitForChild("⛩️ SeishinZenLand")
	local borderWalls = seishinZenLand:WaitForChild("Border Walls")
	local ballRolling = seishinZenLand:WaitForChild("BallRolling")
	local ballPath = borderWalls:WaitForChild("ballPath")

	for _, child in pairs(ballPath:GetChildren()) do
		child.CanCollide = false
	end

	for _, connection in pairs(BallRoll.connections) do
		connection:Disconnect()
	end

	for k, oldLightingSetting in pairs(BallRoll.oldLightingSettings) do
		Lighting[k] = oldLightingSetting
	end

	table.clear(BallRoll.connections)
	eventEffects.KATSEYE:explodeRollBall(BallRoll.currentBall, ballRolling.End, function()
		clearRollBall() -- inferred equivalent call
		local clone = ReplicatedStorage.Assets.CharmQuest.CharmTemplates["3"]:Clone()
		clone:PivotTo(ballRolling.End.RevealCharm.WorldCFrame)
		clone.Parent = BallRoll.debris
		return clone
	end, function()
		GetRemoteEvent("CharmRemote"):FireServer(3)
	end)
end

function BallRoll:Start()
	local seishinZenLand = workspace:WaitForChild("Freeplay"):WaitForChild("⛩️ SeishinZenLand")
	local ballPath = seishinZenLand:WaitForChild("Border Walls"):WaitForChild("ballPath")
	local ballRolling = seishinZenLand:WaitForChild("BallRolling")
	local ripcurrents = ballRolling:WaitForChild("ripcurrents")

	for _, child in pairs(ballPath:GetChildren()) do
		child.CanCollide = true
	end

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.IgnoreWater = true
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if not (BallRoll.currentBall and BallRoll.ballParticles) then
			return
		end

		if checkBall(ballRolling.Hitbox) then -- inferred equivalent call
			if checkBall(ballRolling.End) then -- inferred equivalent call
				print("reached the end!")
				VFXUtil_Version2:enableExisting(BallRoll.ballParticles, false)
				BallRoll:End()
			else
				local v = false

				for _, child in pairs(ripcurrents:GetChildren()) do
					if not checkBall(child) then -- inferred equivalent call
						continue
					end

					BallRoll.currentBall.PushForce.Force = child.CFrame.LookVector * child:GetAttribute("strength")
					v = true
				end

				if not v then
					BallRoll.currentBall.PushForce.Force = createVector(0, 0, 0)
				end

				raycastParams.FilterDescendantsInstances = { LocalPlayer.Character, BallRoll.currentBall }
				local raycastResult = workspace:Raycast(
					BallRoll.currentBall.Position,
					Vector3.new(0, -(BallRoll.currentBall.Size.Y / 2 * 1.25), 0),
					raycastParams
				)

				if not raycastResult then
					VFXUtil_Version2:enableExisting(BallRoll.ballParticles, false)
				elseif BallRoll.currentBall.AssemblyLinearVelocity.Magnitude > 1 then
					BallRoll.ballParticles.Position = raycastResult.Position + Vector3.new(0, BallRoll.ballParticles.Size.Y / 2, 0)
					VFXUtil_Version2:enableExisting(BallRoll.ballParticles, true)
				else
					VFXUtil_Version2:enableExisting(BallRoll.ballParticles, false)
				end
			end
		else
			clearRollBall() -- inferred equivalent call
		end
	end)
	table.insert(BallRoll.connections, renderSteppedConnection)
	local clone = ReplicatedStorage.Assets.BallRoll.BallSelect:Clone()
	clone.Parent = BallRoll.debris
	local triggeredConnection = clone.SpawnBall.Triggered:Connect(function()
		BallRoll:spawn()
	end)
	table.insert(BallRoll.connections, triggeredConnection)
	BallRoll.oldLightingSettings = { GeographicLatitude = Lighting.GeographicLatitude }
	Lighting.GeographicLatitude = 135
end

function BallRoll:spawn()
	if not BallRoll.didInit or tick() - BallRoll.spawnBallDebounce < 0.2 then
		return
	end

	if BallRoll.currentBall then
		clearRollBall() -- inferred equivalent call
	end

	local worldCFrame = workspace:WaitForChild("Freeplay"):WaitForChild("⛩️ SeishinZenLand"):WaitForChild("BallRolling"):WaitForChild("Start"):WaitForChild("BallSpawn").WorldCFrame
	BallRoll.currentBall = ReplicatedStorage.Assets.BallRoll.Ball:Clone()
	BallRoll.currentBall.CFrame = worldCFrame
	BallRoll.currentBall.Parent = BallRoll.debris
	local size = BallRoll.currentBall.Size
	BallRoll.currentBall.Size = createVector(0, 0, 0)
	VFXUtil_Version2:cleanTween(TweenService:Create(
		BallRoll.currentBall,
		TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Size = size }
	)):Play()
	BallRoll.spawnBallDebounce = tick()
	BallRoll.ballParticles = ReplicatedStorage.Assets.BallRoll.BallParticles:Clone()
	BallRoll.ballParticles.CFrame = BallRoll.currentBall.CFrame
	BallRoll.ballParticles.Parent = BallRoll.debris
end

return BallRoll