local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@CameraShakeService")
local module2 = require("@RagdollService")
local module3 = require("@Assets")
local module4 = require("@Emit")
local parent2

if RunService:IsServer() then
	parent2 = Instance.new("Folder")
	parent2.Name = "Meteors"
	parent2.Parent = workspace
else
	parent2 = workspace:WaitForChild("Meteors")
end

local MeteorUtil = {
	randomFloat = function(value)
		if typeof(value) == "number" then
			return value
		end

		return math.random() * (value.Max - value.Min) + value.Min
	end,
	randomBetween = function(p: number, p2: number)
		return math.random() * (p2 - p) + p
	end,
	randomPointInUnitCircle = function()
		local v = math.random() * 3.141592653589793 * 2
		local v2 = math.sqrt((math.random()))
		return math.cos(v) * v2, math.sin(v) * v2
	end,
	proximityAlpha = function(p: number, p2: number)
		return (math.clamp(1 - p / p2, 0, 1))
	end,
	resolveMeteorModel = function()
		local children = module3.Meteors.Models:GetChildren()
		assert(#children > 0, "Meteors folder is empty")
		local clone = children[math.random(1, #children)]:Clone()

		if clone:IsA("BasePart") then
			local model = Instance.new("Model")
			model.Name = clone.Name
			clone.Parent = model
			model.PrimaryPart = clone
			clone = model
		end

		assert(clone:IsA("Model"), "Meteors must be BaseParts or Models")
		assert(clone.PrimaryPart, "Meteor is missing PrimaryPart")

		for _, part in clone:GetDescendants() do
			if not part:IsA("BasePart") then
				continue
			end

			part.Anchored = false
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = true
			part.Massless = true
		end

		local primaryPart = clone.PrimaryPart
		local model = Instance.new("Model")
		model.Name = "MeteorContainer"
		clone:PivotTo(CFrame.new())
		clone.Parent = model
		local part = Instance.new("Part")
		part.Name = "Core"
		part.Size = createVector(1, 1, 1)
		part.Transparency = 1
		part.Anchored = false
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Massless = true
		part.Parent = model
		model.PrimaryPart = part
		local attachment = Instance.new("Attachment")
		attachment.Parent = part
		local attachment2 = Instance.new("Attachment")
		attachment2.Parent = primaryPart
		local ballSocketConstraint = Instance.new("BallSocketConstraint")
		ballSocketConstraint.Attachment0 = attachment
		ballSocketConstraint.Attachment1 = attachment2
		ballSocketConstraint.LimitsEnabled = false
		ballSocketConstraint.Parent = part
		model.Parent = parent2
		return model, primaryPart
	end,
	attachFallingVFX = function(parent, flag: boolean?)
		local fallingVFX = module3.Meteors.VFX.FallingVFX

		if flag then
			fallingVFX = module3.Meteors.VFX.FallingVFX_Performant
		end

		local clone = fallingVFX:Clone()
		local extentsSize = parent:GetExtentsSize()
		clone:PivotTo(parent:GetPivot() * CFrame.new(0, -extentsSize.Y / 2, 0))
		clone.Parent = parent

		for _, part in clone:GetDescendants() do
			if not part:IsA("BasePart") then
				continue
			end

			part.Anchored = false
			part.Massless = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
		end

		local primaryPart = parent.PrimaryPart
		assert(primaryPart, "Container model is missing PrimaryPart")
		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = primaryPart
		weldConstraint.Part1 = clone.PrimaryPart
		weldConstraint.Parent = primaryPart
	end,
	resolveCraterPart = function(p: number)
		local children = module3.Craters:GetChildren()
		assert(#children > 0, "Craters folder is empty")
		local clone = children[math.random(1, #children)]:Clone()

		if clone:IsA("BasePart") then
			local model = Instance.new("Model")
			clone.Parent = model
			model.PrimaryPart = clone
			clone = model
		end

		assert(clone:IsA("Model"), "Craters must be BaseParts or Models")
		assert(clone.PrimaryPart, "Crater is missing PrimaryPart")
		clone.PrimaryPart.Size = Vector3.new(math.random() + p * 1.75, math.random() + p / 6, math.random() + p * 1.75)

		for _, part in clone:GetDescendants() do
			if not part:IsA("BasePart") then
				continue
			end

			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
		end

		task.delay(20, function()
			for i = 0, 1, 0.05 do
				for _, part in clone:GetDescendants() do
					if part:IsA("BasePart") then
						part.Transparency = i
					end
				end

				task.wait(0.1)
			end

			if clone and clone.Parent then
				clone:Destroy()
			end
		end)
		return clone
	end,
	playImpactVFX = function(vector: Vector3, p: number, flag: boolean?)
		local smallExplosion = module3.Meteors.VFX.SmallExplosion

		if flag then
			smallExplosion = module3.Meteors.VFX.HugeExplosion
		end

		local clone = smallExplosion:Clone()
		clone:ScaleTo(p)
		clone:PivotTo(CFrame.new(vector))
		clone.Parent = Workspace
		module4(clone)
		task.delay(6, function()
			if clone and clone.Parent then
				clone:Destroy()
			end
		end)
	end,
	setupMeteorPhysics = function(parent, vector: Vector3, p: number, vector2: Vector3, p2: number, p3)
		local attachment = Instance.new("Attachment")
		attachment.Parent = parent
		local linearVelocity = Instance.new("LinearVelocity")
		linearVelocity.Attachment0 = attachment
		linearVelocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		linearVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
		linearVelocity.VectorVelocity = vector * p
		linearVelocity.MaxForce = 1e999
		linearVelocity.Parent = parent
		local angularVelocity = Instance.new("AngularVelocity")
		angularVelocity.Attachment0 = attachment
		angularVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
		angularVelocity.AngularVelocity = createVector(0, 0, 0)
		angularVelocity.MaxTorque = 1e999
		angularVelocity.Parent = parent
		local parent3 = p3 or parent
		local attachment2 = Instance.new("Attachment")
		attachment2.Parent = parent3
		local angularVelocity2 = Instance.new("AngularVelocity")
		angularVelocity2.Attachment0 = attachment2
		angularVelocity2.RelativeTo = Enum.ActuatorRelativeTo.World
		angularVelocity2.AngularVelocity = vector2 * p2
		angularVelocity2.MaxTorque = 1e999
		angularVelocity2.Parent = parent3
		return linearVelocity, angularVelocity2
	end,
	confirmGroundY = function(p: number, p2: number, p3: number, p4: number, p5: number)
		local raycastResult = Workspace:Raycast(Vector3.new(p, p3 + p4, p2), (Vector3.new(0, -(p4 * 3 + 100), 0)))

		if raycastResult then
			return raycastResult.Position.Y
		end

		return p5
	end
}

function MeteorUtil.applyImpactEffects(vector: Vector3, p: number, p2: number, data)
	local v = (p / 2 + 5) * data.DamageRadiusMultiplier
	local v2 = (p / 2 + 5) * data.RagdollRadiusMultiplier
	local v3 = data.CameraShakeSpeedInfluence * (p2 / data.CameraShakeBaseSpeed - 1) + 1
	local v4 = (data.CameraShakeFarRadius + p * data.CameraShakeSizeMultiplier) * v3
	local v5 = v4 * 0.2
	local v6 = v4 * 0.5

	for _, v7 in Players:GetPlayers() do
		local character = v7.Character

		if not character then
			continue
		end

		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

		if not humanoidRootPart then
			continue
		end

		local humanoid = character:FindFirstChildOfClass("Humanoid")

		if not humanoid or humanoid.Health <= 0 then
			continue
		end

		local magnitude = (humanoidRootPart.Position - vector).Magnitude
		local cameraShakePresetNear = nil

		if magnitude <= v5 then
			cameraShakePresetNear = data.CameraShakePresetNear
		elseif magnitude <= v6 then
			cameraShakePresetNear = data.CameraShakePresetMid
		elseif magnitude <= v4 then
			cameraShakePresetNear = data.CameraShakePresetFar
		end

		if cameraShakePresetNear then
			module:Shake(v7, cameraShakePresetNear)
		end

		if magnitude <= v then
			local v8 = MeteorUtil.proximityAlpha(magnitude, v) ^ data.DamageFalloffExponent
			local v9 = data.MinDamage + (data.MaxDamage - data.MinDamage) * v8

			if v9 > 0 then
				humanoid:TakeDamage(v9)
			end
		end

		if not (magnitude <= v2 and humanoid.Health > 0) then
			continue
		end

		local proximityAlpha = MeteorUtil.proximityAlpha(magnitude, v2)
		local v8 = data.MinRagdollImpulse + (data.MaxRagdollImpulse - data.MinRagdollImpulse) * proximityAlpha
		local v9 = (humanoidRootPart.Position - vector) * createVector(1, 0, 1)
		local unit = ((v9.Magnitude < 0.01 and createVector(1, 0, 0) or v9).Unit + Vector3.new(0, data.RagdollBlastLift, 0)).Unit
		module2:Ragdoll(v7)
		humanoidRootPart.AssemblyLinearVelocity = unit * v8
		local v10 = v7
		task.spawn(function()
			local total = 0

			while v10.Character == character and humanoidRootPart.Parent do
				local v11 = RunService.Heartbeat:Wait()

				if humanoidRootPart.AssemblyLinearVelocity.Magnitude <= data.RagdollSettleThreshold then
					total += v11

					if data.RagdollSettleMinTime <= total then
						break
					end
				else
					total = 0
				end
			end

			if v10.Character == character then
				module2:UnRagdoll(v10)
			end
		end)
	end
end

return MeteorUtil