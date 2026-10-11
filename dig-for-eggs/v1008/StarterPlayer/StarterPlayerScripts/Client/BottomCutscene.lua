local createVector = vector.create
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DigConfig = require(ReplicatedStorage.Shared.DigConfig)
local Timeline = require(script.Timeline)
local Session = require(script.Session)
local BottomCutscene = {}
local flag = false
local heartbeatConnection = nil

function BottomCutscene.start()
	if flag then
		return
	end

	flag = true
	local localPlayer = Players.LocalPlayer
	local total = 0
	local total2 = 0
	local v = 0
	local v2 = nil
	local v3 = nil
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.RespectCanCollide = true
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt

		if total < 0.1 then
			return
		end

		local v4 = math.min(total, 0.15)
		total = 0
		local character = localPlayer.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local runtimeMap = workspace:FindFirstChild("RuntimeMap")
		local child = runtimeMap and runtimeMap:FindFirstChild(DigConfig.MineName)

		if character ~= v2 or child ~= v3 then
			total2 = 0
			v2 = character
			v3 = child
		end

		if
			not humanoidRootPart
			or not humanoid
			or humanoid.Health <= 0
			or not child
			or humanoidRootPart.Anchored
			or humanoid.FloorMaterial == Enum.Material.Air
			or os.clock() < v
		then
			total2 = 0
			return
		end

		local digFrame = child:GetAttribute("DigFrame")

		if typeof(digFrame) ~= "CFrame" then
			total2 = 0
			return
		end

		local v5 = humanoid.HipHeight + humanoidRootPart.Size.Y / 2 + DigConfig.CellSize / 2

		if not Timeline.atBottom(
			digFrame:PointToObjectSpace(humanoidRootPart.Position),
			child:GetAttribute("DigDepth"),
			child:GetAttribute("DigRadius"),
			DigConfig.CellSize,
			v5,
			humanoidRootPart.AssemblyLinearVelocity.Y
		) then
			total2 = 0
			return
		end

		local v6 = raycastParams
		local v7 = raycastParams
		local collisionGroup = humanoidRootPart.CollisionGroup
		v6.FilterDescendantsInstances = { child }
		v7.CollisionGroup = collisionGroup
		local raycastResult = workspace:Raycast(
			humanoidRootPart.Position,
			createVector(-0, -1, -0) * (v5 + 2),
			raycastParams
		)

		if not raycastResult or raycastResult.Instance:GetAttribute("MaterialName") ~= "Bedrock" then
			total2 = 0
			return
		end

		total2 += v4

		if total2 < Timeline.HoldSeconds then
			return
		end

		local v8 = os.clock() + 2
		total2 = 0
		v = v8

		if Session.play(character, child) then
			heartbeatConnection:Disconnect()
		end
	end)
end

function BottomCutscene.replay()
	Session.stop()

	if heartbeatConnection then
		heartbeatConnection:Disconnect()
	end

	flag = false
	BottomCutscene.start()
end

return BottomCutscene