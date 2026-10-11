--!native
local createVector = vector.create
local module = require("./utility")
local Shape = {
	getSurfaceCFrame = function(cframe: CFrame, vector: Vector3, position: Vector3)
		local v = math.abs((vector:Dot(createVector(0, 1, 0)))) > 0.99 and createVector(0, 0, 1)
			or createVector(0, 1, 0)
		local cframe2 = CFrame.lookAt(createVector(0, 0, 0), vector, v)
		return cframe * CFrame.new(position) * cframe2
	end
}

function Shape.getPointWithinBox(p: number, cframe: CFrame, vector: Vector3, p2)
	debug.profilebegin("getPointWithinBox")
	local random = Random.new(p)
	local vector2 = vector / 2
	local vector3 = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), random:NextNumber(-1, 1)) * vector2
	local surfaceCFrame = Shape.getSurfaceCFrame(cframe, Vector3.FromNormalId(p2), vector3)
	debug.profileend()
	return surfaceCFrame
end

function Shape.getPointOnBox(p: number, cframe: CFrame, vector: Vector3, p2)
	debug.profilebegin("getPointOnBox")
	local random = Random.new(p)
	local vector2 = Vector3.FromNormalId(p2)
	local vector3 = vector / 2
	local v = createVector(1, 1, 1) - vector2:Abs()
	local v2 = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), random:NextNumber(-1, 1)) * vector3 * v
	local surfaceCFrame = Shape.getSurfaceCFrame(cframe, vector2, v2 + vector2 * vector3)
	debug.profileend()
	return surfaceCFrame
end

function Shape.getPointWithinCylinder(p: number, p2: number, p3: number, cframe: CFrame, vector: Vector3, p4)
	debug.profilebegin("getPointWithinCylinder")
	local random = Random.new(p)
	local v = math.sqrt((random:NextNumber(p2, 1)))
	local number = random:NextNumber(0, 6.283185307179586)

	if p4 == Enum.NormalId.Left or p4 == Enum.NormalId.Right then
		cframe *= CFrame.fromOrientation(0, 1.5707963267948966 * (p4 == Enum.NormalId.Right and -1 or 1), 0)
		vector = Vector3.new(vector.Z, vector.Y, vector.X)
	elseif p4 == Enum.NormalId.Front or p4 == Enum.NormalId.Back then
		cframe *= CFrame.fromOrientation(0, 3.141592653589793, 0)
	end

	local v2 = 1 - random:NextNumber() ^ module.lerp(0.5, 1, (math.sqrt(p3)))
	local lerped = module.lerp(1, p3, v2)
	local vector2 = Vector3.new(v2 * 2 - 1, v * math.sin(number) * lerped, v * math.cos(number) * lerped) * vector / 2
	local vector3 = Vector3.new(0, math.sin(number) * lerped, math.cos(number) * lerped) * vector / 2
	local vector4 = Vector3.new(0, math.cos(number) * lerped, -math.sin(number) * lerped) * vector / 2
	local unit = vector4.Magnitude > 0.001 and vector4.Unit or cframe.UpVector
	local v3 = cframe * CFrame.new(vector2) * CFrame.lookAt(createVector(0, 0, 0), vector3, unit)
	debug.profileend()
	return v3
end

function Shape.getPointWithinSphere(p: number, p2: number, p3: number, cframe: CFrame, vector: Vector3, p4)
	debug.profilebegin("getPointWithinSphere")
	local random = Random.new(p)
	local number = random:NextNumber()
	local number2 = random:NextNumber()
	local v = number * 2 * 3.141592653589793
	local v2 = math.acos(2 * number2 - 1) * p3
	local v3 = random:NextNumber(p2, 1) ^ (1 / 3)
	local v4 = math.sin(v)
	local v5 = math.cos(v)
	local v6 = math.sin(v2)
	local v7 = math.cos(v2)
	local vector2 = Vector3.FromNormalId(p4)

	if p4 == Enum.NormalId.Left or p4 == Enum.NormalId.Right then
		vector = Vector3.new(vector.Z, vector.Y, vector.X)
	elseif p4 == Enum.NormalId.Top or p4 == Enum.NormalId.Bottom then
		vector = Vector3.new(vector.X, vector.Z, vector.Y)
	end

	local vector3 = vector / 2
	local surfaceCFrame = Shape.getSurfaceCFrame(cframe, vector2, createVector(0, 0, 0))
	local vector4 = Vector3.new(v3 * v6 * v5, v3 * v6 * v4, v3 * v7) * vector3
	local vector5 = Vector3.new(-v6 * v4, v6 * v5, 0) * vector3
	local v8 = not (vector5.Magnitude > 0.001) and createVector(1, 0, 0) or vector5.Unit
	local v9 = surfaceCFrame * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(vector4) * CFrame.lookAt(createVector(0, 0, 0), vector4, v8)
	debug.profileend()
	return v9
end

function Shape.getPointWithinDisc(p: number, p2: number, p3: number, cframe: CFrame, vector: Vector3, p4)
	debug.profilebegin("getPointWithinDisc")
	local random = Random.new(p)
	local vector2 = Vector3.FromNormalId(p4)
	local v = createVector(1, 1, 1) - vector2:Abs() * p2
	local vector3 = vector / 2
	local number = random:NextNumber(p2, 1)
	local lerped = module.lerp(1, 0.5, p3 ^ 4)
	local v2 = random:NextNumber(1 - p3, 1) ^ lerped
	local number2 = random:NextNumber(0, 6.283185307179586)
	local vector4 = Vector3.new(number * 2 - 1, v2 * math.sin(number2), v2 * math.cos(number2))

	if p4 == Enum.NormalId.Bottom or p4 == Enum.NormalId.Top then
		vector4 = Vector3.new(vector4.Z, vector4.X, vector4.Y)
	elseif p4 == Enum.NormalId.Front or p4 == Enum.NormalId.Back then
		vector4 = Vector3.new(vector4.Y, vector4.Z, vector4.X)
	end

	local vector5 = vector4 * (vector3 * v)
	local surfaceCFrame = Shape.getSurfaceCFrame(cframe, vector2, vector5 + vector2 * p2 * vector3)
	debug.profileend()
	return surfaceCFrame
end

return Shape