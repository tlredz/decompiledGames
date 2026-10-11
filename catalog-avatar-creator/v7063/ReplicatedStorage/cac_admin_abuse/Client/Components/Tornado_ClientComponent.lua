local createVector = vector.create
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/Component")
local module2 = require("@Packages/BaseComponent")
local module3 = require("@RagdollController")
local module4 = require("@SFXManager")
local LocalPlayer = Players.LocalPlayer
local _ = {
	CAPTURE_DISTANCE = 75,
	CAPTURE_COOLDOWN = 5,
	TORNADO_HEIGHT = 120,
	BASE_ORBIT_RADIUS = 8,
	TOP_ORBIT_RADIUS = 36,
	ANGULAR_VELOCITY = 5,
	RISE_SPEED = 12,
	MIN_SUCK_SPEED = 50,
	MAX_SUCK_SPEED = 150,
	SUCK_IN_RAMP_DURATION = 0.5,
	SUCK_IN_EXPONENT = 4,
	FLING_OUTWARD_SPEED = 65,
	FLING_UPWARD_SPEED = 40,
	SETTLE_SPEED_THRESHOLD = 4,
	SETTLE_DURATION = 0.4,
	MOVE_SPEED = 50,
	STEERING_FORCE = 25
}
local v = module.new({
	Tag = "Tornado",
	Ancestors = { workspace },
	Extensions = { module2 }
})

function v:_awaitSettleAndUnragdoll()
	local total = 0
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
		if not (LocalPlayer.Parent and LocalPlayer.Character) then
			heartbeatConnection:Disconnect()
			return
		end

		local humanoidRootPart = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

		if not humanoidRootPart then
			heartbeatConnection:Disconnect()
			return
		end

		if humanoidRootPart.AssemblyLinearVelocity.Magnitude <= 4 then
			total += dt
		else
			total = 0
		end

		if total >= 0.4 then
			heartbeatConnection:Disconnect()
			module3:UnRagdoll()
		end
	end)
end

function v:_releaseClient(flag: boolean)
	if not self._capturedClient then
		return
	end

	local character = LocalPlayer.Character
	local v2 = not character and 0 or character:GetAttribute("TornadoAngle") or 0
	local task2 = self:GetTask("LinearVelocity")

	if flag and task2 then
		task2.VectorVelocity = Vector3.new(math.cos(v2), 0, (math.sin(v2))) * 65 + createVector(0, 40, 0)
	end

	self._capturedClient = false

	if self._windSound then
		self._windSound:Destroy()
		self._windSound = nil
	end

	if character then
		character:SetAttribute("TornadoState", nil)
		character:SetAttribute("TornadoAngle", nil)
		character:SetAttribute("SuckInTime", nil)
		character:SetAttribute("CaptureCooldown", os.clock() + 5)
	end

	task.delay(0.15, function()
		self:RemoveTask("LinearVelocity")
		self:_awaitSettleAndUnragdoll()
	end)
end

function v:_captureClient(parent, _: Vector3)
	if (parent:GetAttribute("CaptureCooldown") or 0) > os.clock() then
		return
	end

	local rootAttachment = parent:FindFirstChild("RootAttachment", true)

	if not (rootAttachment and rootAttachment:IsA("Attachment") and parent:FindFirstChild("HumanoidRootPart")) then
		return
	end

	local v2 = self:AddTask(Instance.new("LinearVelocity"), "Destroy", "LinearVelocity")
	v2.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	v2.RelativeTo = Enum.ActuatorRelativeTo.World
	v2.Attachment0 = rootAttachment
	v2.MaxForce = 1e999
	v2.VectorVelocity = createVector(0, 0, 0)
	v2.Parent = parent
	parent:SetAttribute("TornadoState", "SuckIn")
	module3:Ragdoll()
	self._capturedClient = true
	local sound = module4:CreateSound("TornadoWindHarsh")

	if sound then
		sound.Looped = true
		sound:Play()
		self._windSound = sound
	end
end

function v:_tickSuckIn(instance, vector: Vector3, vector2: Vector3, vector3: Vector3, p: number)
	if instance:GetAttribute("TornadoState") ~= "SuckIn" then
		instance:SetAttribute("TornadoState", "SuckIn")
		instance:SetAttribute("SuckInTime", 0)
		instance:SetAttribute("TornadoAngle", nil)
	end

	local vector4 = Vector3.new(vector.X - vector2.X, 0, vector.Z - vector2.Z)
	local magnitude = vector4.Magnitude

	if magnitude <= 8 then
		instance:SetAttribute("TornadoState", "Spiral")
		instance:SetAttribute("TornadoAngle", (math.atan2(vector.Z - vector2.Z, vector.X - vector2.X)))
		instance:SetAttribute("SuckInTime", 0)
	else
		local v2 = (instance:GetAttribute("SuckInTime") or 0) + p
		instance:SetAttribute("SuckInTime", v2)
		local v3 = math.min(v2 / 0.5, 1) ^ 4 * 100 + 50
		local v4 = not (magnitude > 0.01) and createVector(1, 0, 0) or vector4.Unit
		local task = self:GetTask("LinearVelocity")

		if task then
			local v5 = -v4 * v3
			local vector5 = Vector3.new(vector3.X, 0, vector3.Z)
			local v6 = createVector(0, 1, 0) * (v3 * 0.2)
			task.VectorVelocity = v5 + vector5 + v6
		end
	end
end

function v:_tickSpiral(instance, vector: Vector3, vector2: Vector3, p: number)
	if vector.Y >= 120 then
		self:_releaseClient(true)
		return
	end

	local v2 = (instance:GetAttribute("TornadoAngle") or 0) + p * 5
	instance:SetAttribute("TornadoAngle", v2)
	local vector3 = Vector3.new(vector.X - vector2.X, 0, vector.Z - vector2.Z)
	local magnitude = vector3.Magnitude
	local v3 = not (magnitude > 0.01) and createVector(1, 0, 0) or vector3.Unit
	local v4 = math.clamp(vector.Y / 120, 0, 1) * 28 + 8
	local vector4 = Vector3.new(-math.sin(v2), 0, (math.cos(v2)))
	local v5 = v4 * 5
	local v6 = v4 - magnitude
	local vectorVelocity = vector4 * v5 + v3 * v6 * 8 + createVector(0, 12, 0)
	local task = self:GetTask("LinearVelocity")

	if task then
		task.VectorVelocity = vectorVelocity
	end
end

function v:_getGroundCenter()
	local position = self.Instance.Position
	return (Vector3.new(position.X, 0, position.Z))
end

function v:_forceReleaseClient()
	local character = LocalPlayer.Character

	if character then
		character:SetAttribute("TornadoState", nil)
		character:SetAttribute("TornadoAngle", nil)
		character:SetAttribute("SuckInTime", nil)
	end

	if self._windSound then
		self._windSound:Destroy()
		self._windSound = nil
	end

	self._capturedClient = false
	self:_awaitSettleAndUnragdoll()
end

function v:Construct()
	self._capturedClient = false
	self._windSound = nil
end

function v:Start()
	self:AddTask(RunService.Heartbeat:Connect(function(dt: number)
		local groundCenter = self:_getGroundCenter()
		local character = LocalPlayer.Character

		if not (character and character.Parent) then
			return
		end

		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

		if not humanoidRootPart then
			return
		end

		local position = humanoidRootPart.Position
		local tornadoState = character:GetAttribute("TornadoState")

		if tornadoState and self._capturedClient then
			if tornadoState ~= "SuckIn" then
				self:_tickSpiral(character, position, groundCenter, dt)
				return
			end

			self:_tickSuckIn(character, position, groundCenter, self.Instance.AssemblyLinearVelocity, dt)
		else
			local vector = Vector3.new(position.X - groundCenter.X, 0, position.Z - groundCenter.Z)

			if position.Y < 120 and vector.Magnitude < 75 then
				self:_captureClient(character, groundCenter)
			end
		end
	end))
end

function v:Stop()
	if self._capturedClient then
		self:_forceReleaseClient()
	end

	local tagged = CollectionService:GetTagged(v.Tag)
	local index = table.find(tagged, self.Instance)

	if index then
		table.remove(tagged, index)
	end

	local character = LocalPlayer.Character

	if character and #tagged <= 0 then
		character:SetAttribute("TornadoState", nil)
		character:SetAttribute("TornadoAngle", nil)
		character:SetAttribute("SuckInTime", nil)
		character:SetAttribute("CaptureCooldown", nil)
	end
end

return v