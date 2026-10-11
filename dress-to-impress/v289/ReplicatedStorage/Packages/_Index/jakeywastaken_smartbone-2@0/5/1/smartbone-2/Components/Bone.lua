--!native
local createVector = vector.create
local Dependencies = script.Parent.Parent:WaitForChild("Dependencies")
local Config = require(Dependencies:WaitForChild("Config"))
local Gizmo = require(Dependencies:WaitForChild("Debug"):WaitForChild("Gizmo"))
local Utilities = require(Dependencies:WaitForChild("Utilities"))
local Constraints = script.Parent:WaitForChild("Constraints")
local AxisConstraint = require(Constraints:WaitForChild("AxisConstraint"))
local CollisionConstraint = require(Constraints:WaitForChild("CollisionConstraint"))
local DistanceConstraint = require(Constraints:WaitForChild("DistanceConstraint"))
local FrictionConstraint = require(Constraints:WaitForChild("FrictionConstraint"))
local RopeConstraint = require(Constraints:WaitForChild("RopeConstraint"))
local RotationConstraint = require(Constraints:WaitForChild("RotationConstraint"))
local SpringConstraint = require(Constraints:WaitForChild("SpringConstraint"))
local SB_ASSERT_CB = Utilities.SB_ASSERT_CB

local function SafeUnit(vector: Vector3) -- 1 equivalent call inferred from this helper
	if vector.Magnitude == 0 then
		return createVector(0, 0, 0)
	end

	return vector.Unit
end

local function IsNaN(p)
	return p ~= p
end

local v = {}
local function QueryTransformedWorldCFrameNonSmartbone(p)
	local v2 = v[p]

	if v2 and v2.Frame == shared.FrameCounter then
		return v2.CFrame
	end

	local parent = p.Parent
	local v3

	if parent:IsA("Bone") then
		v3 = QueryTransformedWorldCFrameNonSmartbone(parent)
	else
		v3 = parent.CFrame
	end

	local cframe = v3 * p.TransformedCFrame
	v[p] = { Frame = shared.FrameCounter, CFrame = cframe }
	return cframe
end

local function QueryTransformedWorldCFrame(p, bone)
	bone.SolvedAnimatedCFrame = true
	local parentIndex = bone.ParentIndex
	local bone2 = bone.Bone

	if parentIndex < 1 then
		return (QueryTransformedWorldCFrameNonSmartbone(bone2))
	end

	local bone3 = p.Bones[parentIndex]

	if not bone3.SolvedAnimatedCFrame then
		bone3.AnimatedWorldCFrame = QueryTransformedWorldCFrame(p, bone3)
	end

	return bone3.AnimatedWorldCFrame * bone2.TransformedCFrame
end

local function ClipVector(lastPosition: Vector3, vector: Vector3, vector2: Vector3) -- 1 equivalent call inferred from this helper
	return lastPosition * (createVector(1, 1, 1) - vector2) + vector * vector2
end

local function GetFriction(rootPart, collisionHit) -- 1 equivalent call inferred from this helper
	local currentPhysicalProperties = rootPart.CurrentPhysicalProperties
	local currentPhysicalProperties2 = collisionHit.CurrentPhysicalProperties
	local friction = currentPhysicalProperties.Friction
	local frictionWeight = currentPhysicalProperties.FrictionWeight
	local friction2 = currentPhysicalProperties2.Friction
	local frictionWeight2 = currentPhysicalProperties2.FrictionWeight
	return (friction * frictionWeight + friction2 * frictionWeight2) / (frictionWeight + frictionWeight2)
end

local function SolveWind(data, data2, vector: Vector3)
	local settings = data2.Settings
	local windType = settings.WindType

	if windType ~= "Sine" and windType ~= "Noise" and windType ~= "Hybrid" then
		return createVector(0, 0, 0)
	end

	local v2 = data2.WindOffset + (os.clock() - data.HeirarchyLength * 0.2 + (data.TransformOffset.Position - data2.Root.WorldPosition).Magnitude * 0.2) * settings.WindInfluence
	local windSpeed = settings.WindSpeed
	local windStrength = settings.WindStrength

	if windSpeed <= 1e-6 or windStrength <= 1e-6 then
		return createVector(0, 0, 0)
	end

	local windDirection = settings.WindDirection
	local vector2 = SafeUnit(vector) -- inferred equivalent call
	local v3 = 1 - math.abs((vector2:Dot(windDirection)))

	if windSpeed > 0 then
		if vector2:Dot(windDirection) > 0 then
			v3 *= math.abs(1 - vector.Magnitude / windSpeed)
		else
			v3 *= 1 + vector.Magnitude / windSpeed
		end
	end

	local v4 = windSpeed * v3

	local function EaseInExpo(magnitude: number) -- 1 equivalent call inferred from this helper
		if magnitude == 0 then
			return 0
		end

		return 2 ^ (magnitude * 10 - 10)
	end

	local v5 = math.min(EaseInExpo(vector.Magnitude < 100 and vector.Magnitude or 100), 100) -- inferred equivalent call
	local v6 = v2 * math.max(v5, 1)
	local v7

	if v4 < 1 then
		v7 = v4 * v5
	else
		local v8 = v5 / 2
		v7 = v4 * (v8 > 1 and v8 or 1)
	end

	local v8 = nil

	local function GetNoise(p, p2, p3, p4) -- 3 equivalent calls inferred from this helper
		local v9 = math.clamp(math.noise(p, p2, p3), -1, 1)

		if p4 then
			return v9 ^ 2
		end

		return v9
	end

	local function SampleGust() -- 4 equivalent calls inferred from this helper
		return math.sin(v6 * 1) * 0.3 + 0.7
	end

	local function SampleSin()
		local v9 = windStrength ^ 0.8
		local v10 = v7 * 2
		local v11 = math.sin(v6 * v9)
		local v12 = math.cos(v6 / 10 * v9)
		local v13 = math.sin(v6 * 2 * v9)
		local v14 = math.cos(v6 * 3 * v9)
		local v15 = (v11 + v12 + v13 + v14) / 4
		local v16 = v15 * 0.5 + 0.5
		local v17 = v15 * v10
		local v18 = v16 * v10

		if v17 < v18 then
			v17 = v18 or v17
		end

		return windDirection * v17
	end

	local function SampleNoise(value, p)
		local v9 = value or 0
		local v10 = windStrength ^ 0.8
		local v11 = v7 * 2
		local windOffset = data2.WindOffset
		local v12 = GetNoise(v10, 0, windOffset, p) * (v11 + v9) -- inferred equivalent call
		local v13 = GetNoise(0, v10, windOffset, p) * (v11 + v9) -- inferred equivalent call
		local v14 = GetNoise(windOffset, 0, v10, p) * (v11 + v9) -- inferred equivalent call
		return windDirection * Vector3.new(v12, v13, v14)
	end

	if settings.WindType == "Sine" then
		v8 = SampleSin() * SampleGust() -- inferred equivalent call
	elseif settings.WindType == "Noise" then
		v8 = SampleNoise(0, true) * SampleGust() -- inferred equivalent call
	elseif settings.WindType == "Hybrid" then
		v8 = (SampleSin() * SampleGust() + SampleNoise(0.5, true) * SampleGust()) * 0.5 -- inferred equivalent call
	end

	return v8 / (data.FreeLength < 0.01 and 0.01 or data.FreeLength) * (settings.WindInfluence * (windStrength * 0.01) * (math.clamp(data.HeirarchyLength, 1, 10) * 0.1)) * data.Weight
end

local Bone = {}
Bone.__index = Bone

function Bone.new(bone, rootBone, rootPart)
	local transformedWorldCFrame = bone.Parent:IsA("Bone") and bone.Parent.TransformedWorldCFrame or rootPart.CFrame
	local object = setmetatable({
		Bone = bone,
		FreeLength = -1,
		Weight = 0.7,
		ParentIndex = -1,
		HeirarchyLength = 0,
		Transform = bone.TransformedWorldCFrame:ToObjectSpace(transformedWorldCFrame):Inverse(),
		LocalTransform = bone.TransformedCFrame:ToObjectSpace(rootBone.TransformedCFrame):Inverse(),
		RootPart = rootPart,
		RootBone = rootBone,
		Radius = 0,
		Friction = 0,
		RotationLimit = 0,
		Force = nil,
		Gravity = nil,
		SolvedAnimatedCFrame = false,
		HasChild = false,
		AnimatedWorldCFrame = bone.TransformedWorldCFrame,
		StartingCFrame = bone.TransformedCFrame,
		TransformOffset = CFrame.identity,
		LocalTransformOffset = CFrame.identity,
		RestPosition = createVector(0, 0, 0),
		CalculatedWorldCFrame = bone.TransformedWorldCFrame,
		Position = bone.TransformedWorldCFrame.Position,
		LastPosition = bone.TransformedWorldCFrame.Position,
		WeldPosition = createVector(0, 0, 0),
		WeldCFrame = CFrame.identity,
		ActiveWeld = false,
		RigidWeld = false,
		Anchored = false,
		AxisLocked = { false, false, false },
		XAxisLimits = NumberRange.new(-1e999, 1e999),
		YAxisLimits = NumberRange.new(-1e999, 1e999),
		ZAxisLimits = NumberRange.new(-1e999, 1e999),
		IsSkippingUpdates = false,
		CollisionHits = {},
		CollisionsData = {}
	}, Bone)
	object.AttributeConnection = bone.AttributeChanged:Connect(function(_)
		local boneSettings = Utilities.GatherBoneSettings(bone)

		for k, boneSetting in boneSettings do
			local v2 = object

			if boneSetting == "¬" or not boneSetting then
				boneSetting = nil
			end

			v2[k] = boneSetting
		end
	end)
	return object
end

function Bone:ClipVelocity(vector: Vector3, vector2: Vector3)
	self.LastPosition = ClipVector(self.LastPosition, vector, vector2) -- inferred equivalent call
end

function Bone:PreUpdate(p)
	local bone = p.Bones[1]
	local bone2 = p.Bones[self.ParentIndex]
	self.SolvedAnimatedCFrame = true
	local parentIndex = self.ParentIndex
	local bone3 = self.Bone
	local animatedWorldCFrame

	if parentIndex < 1 then
		animatedWorldCFrame = QueryTransformedWorldCFrameNonSmartbone(bone3)
	else
		local bone4 = p.Bones[parentIndex]

		if not bone4.SolvedAnimatedCFrame then
			bone4.AnimatedWorldCFrame = QueryTransformedWorldCFrame(p, bone4)
		end

		animatedWorldCFrame = bone4.AnimatedWorldCFrame * bone3.TransformedCFrame
	end

	self.AnimatedWorldCFrame = animatedWorldCFrame
	local smartWeld = self.Bone:FindFirstChild("SmartWeld")
	self.ActiveWeld = false

	if smartWeld and smartWeld:IsA("ObjectValue") then
		local value = smartWeld.Value
		self.RigidWeld = smartWeld:GetAttribute("Rigid") == true

		if value then
			if value:IsA("Attachment") then
				self.WeldPosition = value.WorldPosition
				self.WeldCFrame = value.WorldCFrame
				self.ActiveWeld = true
			elseif value:IsA("BasePart") then
				self.WeldPosition = value.Position
				self.WeldCFrame = value.CFrame
				self.ActiveWeld = true
			end
		end
	end

	if self.ParentIndex < 1 then
		self.Anchored = true
	end

	if self.Bone == self.RootBone then
		local v2

		if self.Bone.Parent:IsA("Bone") then
			v2 = QueryTransformedWorldCFrameNonSmartbone(self.Bone.Parent)
		else
			v2 = self.RootPart.CFrame
		end

		self.TransformOffset = v2 * self.Transform
	else
		self.TransformOffset = bone2.AnimatedWorldCFrame * self.Transform
	end

	self.LocalTransformOffset = bone.Bone.CFrame * self.LocalTransform
end

function Bone:StepPhysics(p, vector: Vector3, p2: number)
	if self.Anchored then
		self.LastPosition = self.AnimatedWorldCFrame.Position
		self.Position = self.AnimatedWorldCFrame.Position
	else
		if self.Force or self.Gravity then
			vector = (self.Gravity or p.Settings.Gravity) + (self.Force or p.Settings.Force)
		end

		local settings = p.Settings
		local v2 = (self.Position - self.LastPosition) / p2

		if v2.Magnitude > 50 then
			v2 = v2.Unit * 50 or v2
		end

		local v3 = p.ObjectAcceleration * settings.Inertia
		local vector2 = SolveWind(self, p, v2)
		local v4 = vector + v3
		self.LastPosition = self.Position
		self.Position += v2 * (1 - settings.Damping) * p2 + v4 * p2 * p2 + vector2
	end
end

function Bone:Constrain(p, list, p2: number)
	if self.Anchored then
		return
	end

	local position = self.Position
	local cframe = self.RootPart.CFrame
	local frictionConstraint = FrictionConstraint(self, position, self.LastPosition)

	if #list ~= 0 then
		frictionConstraint = CollisionConstraint(self, frictionConstraint, list)
	end

	local position2

	if p.Settings.Constraint == "Spring" then
		position2 = SpringConstraint(self, frictionConstraint, nil, p, p2)
	elseif p.Settings.Constraint == "Distance" then
		position2 = DistanceConstraint(self, frictionConstraint, p)
	elseif p.Settings.Constraint == "Rope" then
		position2 = RopeConstraint(self, frictionConstraint, p)
	else
		position2 = self.AnimatedWorldCFrame.Position
	end

	local weldPosition = RotationConstraint(self, AxisConstraint(self, position2, self.LastPosition, cframe), p)

	if self.ActiveWeld then
		if self.RigidWeld then
			weldPosition = self.WeldPosition
		else
			weldPosition = SpringConstraint(self, weldPosition, self.WeldPosition, p, p2)
		end
	end

	self.Friction = 0

	for _, collisionHit in self.CollisionHits do
		local friction = GetFriction(self.RootPart, collisionHit) -- inferred equivalent call

		if friction < self.Friction then
			friction = self.Friction or friction
		end

		self.Friction = friction
	end

	self.Position = weldPosition
end

function Bone:SkipUpdate()
	if self.IsSkippingUpdates == false and Config.RESET_TRANSFORM_ON_SKIP then
		self.CalculatedWorldCFrame = self.AnimatedWorldCFrame
		self.IsSkippingUpdates = true
	end

	self.LastPosition = self.AnimatedWorldCFrame.Position + (self.LastPosition - self.Position)
	self.Position = self.AnimatedWorldCFrame.Position
end

function Bone:SolveTransform(p, p2: number)
	if self.ParentIndex < 1 then
		return
	end

	self.IsSkippingUpdates = false
	local bone = p.Bones[self.ParentIndex]
	local bone2 = bone.Bone

	if bone and bone2 then
		local transformOffset = bone.TransformOffset
		local v2 = self.Position - bone.Position
		local v3 = Utilities.GetRotationBetween(transformOffset.UpVector, v2).Rotation * transformOffset.Rotation
		local v4 = math.min(1 - 0.00001 ^ p2, 1)

		if bone.ActiveWeld and bone.RigidWeld then
			bone.CalculatedWorldCFrame = bone.WeldCFrame
		else
			bone.CalculatedWorldCFrame = bone2.WorldCFrame:Lerp(CFrame.new(bone.Position) * v3, v4)
		end

		local position = bone.CalculatedWorldCFrame.Position
		SB_ASSERT_CB(position == position, warn, "If you see this report this as a bug, (NaN Calc world cframe)")
	end
end

function Bone:ApplyTransform(p)
	self.SolvedAnimatedCFrame = false

	if self.ParentIndex < 1 then
		return
	end

	local bone = p.Bones[self.ParentIndex]
	local bone2 = bone.Bone

	if bone and bone2 then
		if bone.Anchored and not p.Settings.AnchorsRotate then
			bone2.WorldCFrame = bone.TransformOffset
		elseif bone.Anchored then
			bone2.WorldCFrame = CFrame.new(bone.Position) * bone.CalculatedWorldCFrame.Rotation
		else
			bone2.WorldCFrame = bone.CalculatedWorldCFrame
		end
	end
end

function Bone.DrawDebug(data, p, flag: boolean, flag2: boolean, flag3: boolean, flag4: boolean, flag5: boolean)
	local color = Color3.fromRGB(255, 0, 0)
	local color2 = Color3.fromRGB(255, 94, 0)
	local color3 = Color3.fromRGB(234, 1, 255)
	local color4 = Color3.fromRGB(0, 255, 255)
	local color5 = Color3.fromRGB(255, 0, 0)
	local color6 = Color3.fromRGB(0, 255, 0)
	local color7 = Color3.fromRGB(0, 0, 255)
	local color8 = Color3.fromRGB(0, 183, 255)
	local color9 = Color3.fromRGB(255, 0, 0)
	local color10 = Color3.fromRGB(0, 255, 0)
	local color11 = Color3.fromRGB(0, 0, 255)
	local color12 = Color3.fromRGB(28, 41, 224)
	local color13 = Color3.fromRGB(255, 27, 27)
	local v2 = 1
	local animatedWorldCFrame = data.AnimatedWorldCFrame
	local position = animatedWorldCFrame.Position
	local cframe = CFrame.new(data.Position)
	local cframe2 = CFrame.new(data.LastPosition)

	if flag3 then
		Gizmo.PushProperty("AlwaysOnTop", false)
		Gizmo.PushProperty("Color3", color)
		Gizmo.Sphere:Draw(cframe, data.Radius, 10, 360)
		Gizmo.PushProperty("Color3", color2)
		Gizmo.Sphere:Draw(cframe2, data.Radius, 10, 360)
		Gizmo.PushProperty("Color3", color3)
		Gizmo.Ray:Draw(data.Position, data.LastPosition)
	end

	if flag4 and not data.Anchored then
		local v3 = data.AxisLocked[1]
		local v4 = data.AxisLocked[2]
		local v5 = data.AxisLocked[3]
		local rootPart = data.RootPart
		local pointToObjectSpace = rootPart.CFrame:PointToObjectSpace(position)
		local rightVector = rootPart.CFrame.RightVector
		local upVector = rootPart.CFrame.UpVector
		local lookVector = rootPart.CFrame.LookVector

		if not v3 then
			Gizmo.PushProperty("Color3", color9)
			Gizmo.Arrow:Draw(position - rightVector * 2, position + rightVector * 2, 0.05, 0.15, 9)
			local v6 = data.XAxisLimits.Min - pointToObjectSpace.X
			local v7 = data.XAxisLimits.Max - pointToObjectSpace.X
			Gizmo.Plane:Draw(position + rightVector * v6, rightVector, createVector(5, 5, 0))
			Gizmo.Plane:Draw(position + rightVector * v7, rightVector, createVector(5, 5, 0))
		end

		if not v4 then
			Gizmo.PushProperty("Color3", color10)
			Gizmo.Arrow:Draw(position - upVector * 2, position + upVector * 2, 0.05, 0.15, 9)
			local v6 = data.YAxisLimits.Min - pointToObjectSpace.Y
			local v7 = data.YAxisLimits.Max - pointToObjectSpace.Y
			Gizmo.Plane:Draw(position + upVector * v6, upVector, createVector(5, 5, 0))
			Gizmo.Plane:Draw(position + upVector * v7, upVector, createVector(5, 5, 0))
		end

		if not v5 then
			Gizmo.PushProperty("Color3", color11)
			Gizmo.Arrow:Draw(position - lookVector * 2, position + lookVector * 2, 0.05, 0.15, 9)
			local v6 = data.ZAxisLimits.Min - pointToObjectSpace.Z
			local v7 = data.ZAxisLimits.Max - pointToObjectSpace.Z
			Gizmo.Plane:Draw(position - lookVector * v6, lookVector, createVector(5, 5, 0))
			Gizmo.Plane:Draw(position - lookVector * v7, lookVector, createVector(5, 5, 0))
		end
	end

	if flag2 then
		Gizmo.PushProperty("Color3", color4)
		Gizmo.Sphere:Draw(animatedWorldCFrame, 0.08, 5, 360)
		Gizmo.PushProperty("Color3", color5)
		Gizmo.VolumeArrow:Draw(position, position + animatedWorldCFrame.LookVector * 0.25, 0.005, 0.015, 0.05, true)
		Gizmo.PushProperty("Color3", color6)
		Gizmo.VolumeArrow:Draw(position, position + animatedWorldCFrame.UpVector * 0.25, 0.005, 0.015, 0.05, true)
		Gizmo.PushProperty("Color3", color7)
		Gizmo.VolumeArrow:Draw(position, position + animatedWorldCFrame.RightVector * 0.25, 0.005, 0.015, 0.05, true)
	end

	if flag and not data.Anchored then
		for _, v3 in data.CollisionsData do
			Gizmo.PushProperty("Color3", color12)
			Gizmo.Sphere:Draw(CFrame.new(v3.ClosestPoint), 0.08, 5, 360)
			Gizmo.PushProperty("Color3", color13)
			Gizmo.Arrow:Draw(v3.ClosestPoint, v3.ClosestPoint + v3.Normal * 0.5, 0.05, 0.15, 9)
		end
	end

	if flag5 and data.RotationLimit < 180 and data.RotationLimit > 0 and data.ParentIndex > 0 and data.HasChild then
		local v3 = 1
		local v4

		if data.RotationLimit < 89.5 then
			v4 = v2 * math.tan((math.rad(data.RotationLimit)))
		elseif data.RotationLimit > 90 then
			v4 = v2 * math.tan((math.rad(180 - data.RotationLimit)))
			v3 = -1
		else
			v4 = 5
			v2 = 0
		end

		local v5 = math.min(v4, 5)
		local v6 = v5 == 5 and 0 or v2
		local v7 = (data.Position - p.Bones[data.ParentIndex].Position).Unit * v3
		local cframe3 = CFrame.lookAt(position + v7 * (v6 * 0.5), position + -v7 * 500, animatedWorldCFrame.LookVector)
		Gizmo.PushProperty("Color3", color8)
		Gizmo.Cone:Draw(cframe3, v5, v6, 8 + v5 * 2)
	end
end

function Bone.DrawOverlay(data, p)
	p.Text(`Bone: {data.Bone.Name}`)

	if Config.DEBUG_OVERLAY_BONE_INFO or Config.DEBUG_OVERLAY_BONE_NUMERICS then
		p.Text(`Free Length: {data.FreeLength}`)
		p.Text(`Weight: {data.Weight}`)
		p.Text(`Parent Index: {data.ParentIndex}`)
		p.Text(`Heirarchy Length: {data.HeirarchyLength}`)
		p.Text(`Radius: {data.Radius}`)
		p.Text(`Friction: {data.Friction}`)
		p.Text(`Rotation Limit: {data.RotationLimit}`)
	end

	if Config.DEBUG_OVERLAY_BONE_INFO or Config.DEBUG_OVERLAY_BONE_CONSTRAIN then
		p.Text(`Anchored: {data.Anchored}`)
		p.Text(`Axis Locked: {data.AxisLocked[1]}, {data.AxisLocked[2]}, {data.AxisLocked[3]}`)
		p.Text(`X Axis Limit: {data.XAxisLimits}`)
		p.Text(`Y Axis Limit: {data.YAxisLimits}`)
		p.Text(`Z Axis Limit: {data.ZAxisLimits}`)
	end

	if Config.DEBUG_OVERLAY_BONE_INFO or Config.DEBUG_OVERLAY_BONE_WELD then
		p.Text(`Active Weld: {data.ActiveWeld}`)
		p.Text(`Rigid Weld: {data.RigidWeld}`)
		p.Text(`Weld Position: {string.format("%.3f, %.3f, %.3f", data.WeldPosition.X, data.WeldPosition.Y, data.WeldPosition.Z)}`)
	end

	if Config.DEBUG_OVERLAY_BONE_INFO or Config.DEBUG_OVERLAY_BONE_FORCES then
		local v2 = not data.Force and "-, -, -"
			or string.format("%.3f, %.3f, %.3f", data.Force.X, data.Force.Y, data.Force.Z)
			or "-, -, -"
		local v3 = data.Gravity and string.format("%.3f, %.3f, %.3f", data.Gravity.X, data.Gravity.Y, data.Gravity.Z)
			or "-, -, -"
		p.Text(`Force: {v2}`)
		p.Text(`Gravity: {v3}`)
	end
end

function Bone.Destroy(data)
	if Config.RESET_BONE_ON_DESTROY then
		task.synchronize()
		data.Bone.CFrame = data.StartingCFrame
	end

	data.AttributeConnection:Disconnect()
	setmetatable(data, nil)
end

return Bone