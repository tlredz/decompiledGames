local createVector = vector.create
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local FallBrakeConfig = require(ReplicatedStorage.Shared.FallBrakeConfig)
local DigConfig = require(ReplicatedStorage.Shared.DigConfig)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local localPlayer = Players.LocalPlayer

		local function getMine() -- 1 equivalent call inferred from this helper
			local runtimeMap = workspace:FindFirstChild("RuntimeMap")
			return runtimeMap and runtimeMap:FindFirstChild(DigConfig.MineName)
		end

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		raycastParams.RespectCanCollide = true
		RunService.PreSimulation:Connect(function(dt)
			local character = localPlayer.Character
			local mine = getMine() -- inferred equivalent call
			local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if
				not mine
				or not humanoidRootPart
				or not humanoid
				or humanoid.Health <= 0
				or humanoidRootPart.Anchored
				or humanoid.SeatPart
			then
				return
			end

			local digFrame = mine:GetAttribute("DigFrame")

			if
				typeof(digFrame) ~= "CFrame"
				or not FallBrakeConfig.inShaft(
					digFrame:PointToObjectSpace(humanoidRootPart.Position),
					mine:GetAttribute("DigRadius"),
					mine:GetAttribute("DigDepth"),
					0
				)
			then
				return
			end

			local assemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity

			if assemblyLinearVelocity.Y < -FallBrakeConfig.SafeFallSpeed then
				local v = raycastParams
				local v2 = raycastParams
				local collisionGroup = humanoidRootPart.CollisionGroup
				v.FilterDescendantsInstances = { mine }
				v2.CollisionGroup = collisionGroup
				local v3 = math.max(40, -assemblyLinearVelocity.Y * math.min(dt, 0.25) * 3)
				local blockcast = workspace:Blockcast(
					humanoidRootPart.CFrame,
					humanoidRootPart.Size,
					createVector(-0, -1, -0) * math.min(512, v3),
					raycastParams
				)

				if blockcast and blockcast.Normal.Y > 0.5 then
					humanoidRootPart.AssemblyLinearVelocity = Vector3.new(
						assemblyLinearVelocity.X,
						-FallBrakeConfig.SafeFallSpeed,
						assemblyLinearVelocity.Z
					)
					humanoidRootPart.AssemblyAngularVelocity = createVector(0, 0, 0)
				end
			end
		end)
	end
}