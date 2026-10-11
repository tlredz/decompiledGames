local createVector = vector.create
local HttpService = game:GetService("HttpService")
local Config = require(script.Parent:WaitForChild("Config"))
local DefaultObjectSettings = require(script.Parent:WaitForChild("DefaultObjectSettings"))
local v = {
	Block = "Box",
	Ball = "Sphere",
	Capsule = "Capsule",
	Sphere = "Sphere",
	Box = "Box",
	Cylinder = "Cylinder"
}

local function YAxisSafeUnit(vector: Vector3) -- 1 equivalent call inferred from this helper
	if vector.Magnitude <= 1e-6 then
		return createVector(-0, -1, -0)
	end

	return vector.Unit
end

local Utilities = {
	LogIndent = 0,
	GetRotationBetween = function(vector: Vector3, vector2: Vector3)
		local dot = vector:Dot(vector2)
		local magnitude = vector:Cross(vector2).Magnitude
		local v2 = math.atan2(magnitude, dot)
		local yAxisSafeUnit = YAxisSafeUnit(vector:Cross(vector2)) -- inferred equivalent call

		if not (magnitude < 1e-6) then
			return CFrame.fromAxisAngle(yAxisSafeUnit, v2)
		end

		if dot > 0 then
			return CFrame.new()
		end

		local vector3 = math.abs(vector.X) > math.abs(vector.Z) and Vector3.new(-vector.Y, vector.X, 0)
			or Vector3.new(0, -vector.Z, vector.Y)
		return CFrame.fromAxisAngle(vector3.Unit, 3.141592653589793)
	end,
	GetCFrameAxis = function(cframe: CFrame, p: string)
		local eulerAnglesXYZ, v2, v3 = cframe:ToEulerAnglesXYZ()

		if p == "X" then
			return eulerAnglesXYZ
		elseif p == "Y" then
			return v2
		elseif p == "Z" then
			return v3
		end

		return nil
	end,
	GatherObjectSettings = function(instance)
		local function Expect(attribute, typeName: string, attributeName: string) -- 1 equivalent call inferred from this helper
			if typeof(attribute) == typeName then
				return true
			end

			warn(`[SmartBone][Object] Expected attribute {attributeName} on {instance.Name} to be of type {typeName}, got type {typeof(attribute)}`)
			return false
		end

		local result = {}

		for attributeName, defaultObjectSetting in DefaultObjectSettings do
			local attribute = instance:GetAttribute(attributeName)

			if attribute ~= nil and not Expect(attribute, typeof(defaultObjectSetting), attributeName) then -- inferred equivalent call
				attribute = nil
			end

			result[attributeName] = attribute == nil and defaultObjectSetting or attribute
		end

		return result
	end,
	GatherBoneSettings = function(instance)
		local function Attrib(attributeName: string)
			return instance:GetAttribute(attributeName)
		end

		local function Expect(p, p2: string, p3: string)
			if typeof(p) ~= p2 then
				warn(`[SmartBone][Bone] Expected attribute {p3} on {instance.Name} to be of type {p2}, got type {typeof(p)}`)
			end
		end

		local xAxisLocked = instance:GetAttribute("XAxisLocked") or false
		local yAxisLocked = instance:GetAttribute("YAxisLocked") or false
		local zAxisLocked = instance:GetAttribute("ZAxisLocked") or false
		local xAxisLimits = instance:GetAttribute("XAxisLimits") or NumberRange.new(-1e999, 1e999)
		local yAxisLimits = instance:GetAttribute("YAxisLimits") or NumberRange.new(-1e999, 1e999)
		local zAxisLimits = instance:GetAttribute("ZAxisLimits") or NumberRange.new(-1e999, 1e999)
		local radius = instance:GetAttribute("Radius") or 0.25
		local rotationLimit = instance:GetAttribute("RotationLimit") or 180
		local force = instance:GetAttribute("Force") or "¬"
		local gravity = instance:GetAttribute("Gravity") or "¬"

		if typeof(xAxisLocked) ~= "boolean" then
			warn(`[SmartBone][Bone] Expected attribute XAxisLocked on {instance.Name} to be of type boolean, got type {typeof(xAxisLocked)}`)
		end

		if typeof(yAxisLocked) ~= "boolean" then
			warn(`[SmartBone][Bone] Expected attribute YAxisLocked on {instance.Name} to be of type boolean, got type {typeof(yAxisLocked)}`)
		end

		if typeof(zAxisLocked) ~= "boolean" then
			warn(`[SmartBone][Bone] Expected attribute ZAxisLocked on {instance.Name} to be of type boolean, got type {typeof(zAxisLocked)}`)
		end

		if typeof(xAxisLimits) ~= "NumberRange" then
			warn(`[SmartBone][Bone] Expected attribute XAxisLimits on {instance.Name} to be of type NumberRange, got type {typeof(xAxisLimits)}`)
		end

		if typeof(yAxisLimits) ~= "NumberRange" then
			warn(`[SmartBone][Bone] Expected attribute YAxisLimits on {instance.Name} to be of type NumberRange, got type {typeof(yAxisLimits)}`)
		end

		if typeof(zAxisLimits) ~= "NumberRange" then
			warn(`[SmartBone][Bone] Expected attribute ZAxisLimits on {instance.Name} to be of type NumberRange, got type {typeof(zAxisLimits)}`)
		end

		if typeof(radius) ~= "number" then
			warn(`[SmartBone][Bone] Expected attribute Radius on {instance.Name} to be of type number, got type {typeof(radius)}`)
		end

		if typeof(rotationLimit) ~= "number" then
			warn(`[SmartBone][Bone] Expected attribute RotationLimit on {instance.Name} to be of type number, got type {typeof(rotationLimit)}`)
		end

		if force ~= "¬" and typeof(force) ~= "Vector3" then
			warn(`[SmartBone][Bone] Expected attribute Force on {instance.Name} to be of type Vector3, got type {typeof(force)}`)
		end

		if force ~= "¬" and typeof(gravity) ~= "Vector3" then
			warn(`[SmartBone][Bone] Expected attribute Gravity on {instance.Name} to be of type Vector3, got type {typeof(gravity)}`)
		end

		return {
			AxisLocked = { xAxisLocked, yAxisLocked, zAxisLocked },
			XAxisLimits = xAxisLimits,
			YAxisLimits = yAxisLimits,
			ZAxisLimits = zAxisLimits,
			RotationLimit = rotationLimit,
			Radius = radius,
			Force = force,
			Gravity = gravity
		}
	end,
	ClosestPointOnLine = function(vector: Vector3, vector2: Vector3, max: number, vector3: Vector3)
		return vector + vector2 * math.clamp((vector3 - vector):Dot(vector2), -max, max)
	end,
	ClosestPointInBox = function(cframe: CFrame, vector: Vector3, vector2: Vector3)
		local pointToObjectSpace = cframe:PointToObjectSpace(vector2)
		local x = vector.X
		local x2 = vector.X
		local z = vector.Z
		local x3 = pointToObjectSpace.X
		local y = pointToObjectSpace.Y
		local z2 = pointToObjectSpace.Z

		if pointToObjectSpace ~= pointToObjectSpace or vector ~= vector then
			return false, cframe.Position, createVector(0, 1, 0)
		end

		local v2 = math.clamp(x3, -x * 0.5, x * 0.5)
		local v3 = math.clamp(y, -x2 * 0.5, x2 * 0.5)
		local v4 = math.clamp(z2, -z * 0.5, z * 0.5)

		if v2 ~= x3 or v3 ~= y or v4 ~= z2 then
			local v5 = cframe * Vector3.new(v2, v3, v4)
			return false, v5, (vector2 - v5).unit
		end

		local v5 = x3 - x * 0.5
		local v6 = y - x2 * 0.5
		local v7 = z2 - z * 0.5
		local v8 = -x3 - x * 0.5
		local v9 = -y - x2 * 0.5
		local v10 = -z2 - z * 0.5
		local v11 = math.max(v5, v6, v7, v8, v9, v10)

		if v11 == v5 then
			return true, cframe * Vector3.new(x * 0.5, y, z2), cframe.XVector
		end

		if v11 == v6 then
			return true, cframe * Vector3.new(x3, x2 * 0.5, z2), cframe.YVector
		end

		if v11 == v7 then
			return true, cframe * Vector3.new(x3, y, z * 0.5), cframe.ZVector
		end

		if v11 == v8 then
			return true, cframe * Vector3.new(-x * 0.5, y, z2), -cframe.XVector
		end

		if v11 == v9 then
			return true, cframe * Vector3.new(x3, -x2 * 0.5, z2), -cframe.YVector
		end

		if v11 == v10 then
			return true, cframe * Vector3.new(x3, y, -z * 0.5), -cframe.ZVector
		end

		warn("CLOSEST POINT ON BOX FAIL")
		return false, createVector(0, 0, 0), createVector(0, 1, 0)
	end,
	GetCollider = function(part)
		local selfCollider = part:FindFirstChild("self.Collider")
		local v2

		if selfCollider and selfCollider:IsA("ModuleScript") then
			local module = require(selfCollider)
			local v3 = nil
			pcall(function()
				v3 = HttpService:JSONDecode(module)
			end)
			v2 = v3
		end

		if v2 then
			return v2
		end

		local function GetShapeName(part2)
			local colliderShape = part2:GetAttribute("ColliderShape")

			if colliderShape then
				return colliderShape
			end

			if part2:IsA("Part") then
				return part2.Shape.Name
			end

			return "Box"
		end

		return {
			{
				Type = v[part:GetAttribute("ColliderShape") or not part:IsA("Part") and "Box" or part.Shape.Name] or "Box",
				ScaleX = 1,
				ScaleY = 1,
				ScaleZ = 1,
				OffsetX = 0,
				OffsetY = 0,
				OffsetZ = 0,
				RotationX = 0,
				RotationY = 0,
				RotationZ = 0
			}
		}
	end
}

function Utilities.SB_INDENT_LOG()
	Utilities.LogIndent += 1
end

function Utilities.SB_UNINDENT_LOG()
	Utilities.LogIndent -= 1
	Utilities.LogIndent = math.max(Utilities.LogIndent, 0)
end

function Utilities.SB_ASSERT_CB(p, callback, ...)
	if p == false or p == nil then
		callback(...)
	end
end

function Utilities.SB_VERBOSE_LOG(p: string)
	if not Config.LOG_VERBOSE then
		return
	end

	local v2 = string.rep("    ", Utilities.LogIndent)
	print(`{v2}[SmartBone][Log]: {p}`)
end

function Utilities.SB_VERBOSE_WARN(p: string)
	if not Config.LOG_VERBOSE then
		return
	end

	local v2 = string.rep("    ", Utilities.LogIndent)
	warn(`{v2}[SmartBone][Warn]: {p}`)
end

function Utilities.SB_VERBOSE_ERROR(p: string)
	if not Config.LOG_VERBOSE then
		return
	end

	local v2 = string.rep("    ", Utilities.LogIndent)
	error(`{v2}[SmartBone][Error]: {p}`)
end

return Utilities