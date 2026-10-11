--!native
local createVector = vector.create
local random = Random.new(os.clock())
local MathUtil = require(script.Parent.MathUtil)

local function orientation(point: Vector2, point2: Vector2, point3: Vector2) -- 3 equivalent calls inferred from this helper
	local v = (point2.Y - point.Y) * (point3.X - point2.X) - (point2.X - point.X) * (point3.Y - point2.Y)

	if v == 0 then
		return 0
	end

	if v > 0 then
		return 1
	end

	return 2
end

local v = {
	unpack = function(data)
		if typeof(data) == "Vector3" then
			return data.X, data.Y, data.Z
		end

		return data.X, data.Y
	end,
	snap = function(data, p: number)
		if typeof(data) == "Vector3" then
			return (Vector3.new(MathUtil.round(data.X, p), MathUtil.round(data.Y, p), MathUtil.round(data.Z, p)))
		end

		return Vector2.new(MathUtil.round(data.X, p), MathUtil.round(data.Y, p))
	end
}

function v.roundLength(p, p2: number)
	return v.normalize(p) * MathUtil.round(p.Magnitude, p2)
end

function v.randomUnitVector()
	return random:NextUnitVector()
end

function v.truncate(p, p2: number)
	local magnitude = p.Magnitude

	if p2 < magnitude then
		return p * (p2 / magnitude)
	end

	return p
end

function v.getAngle(point: Vector2)
	return (math.atan2(point.Y, point.X))
end

function v.getAngleBetween(p, p2)
	return (math.acos((p.Unit:Dot(p2.Unit))))
end

function v.getSignedAngleBetweenVector3s(vector: Vector3, vector2: Vector3, vector3: Vector3)
	local angleBetween = v.getAngleBetween(vector, vector2)

	if vector:Cross(vector2):Dot(vector3) < 0 then
		angleBetween = -angleBetween
	end

	return angleBetween
end

function v.getSignedAngleBetweenVector2s(point: Vector2, point2: Vector2)
	return v.getAngle(point2) - v.getAngle(point)
end

function v.isNaN(p)
	return p ~= p
end

function v.abs(data)
	if typeof(data) == "Vector3" then
		return (Vector3.new(math.abs(data.X), math.abs(data.Y), (math.abs(data.Z))))
	end

	return (Vector2.new(math.abs(data.X), (math.abs(data.Y))))
end

function v.sign(data)
	if typeof(data) == "Vector3" then
		return (Vector3.new(math.sign(data.X), math.sign(data.Y), (math.sign(data.Z))))
	end

	return (Vector2.new(math.sign(data.X), (math.sign(data.Y))))
end

function v.normalize(p)
	if p.Magnitude == 0 then
		return p
	end

	return p.Unit
end

function v.flattenY(vector: Vector3, value: number?)
	return (Vector3.new(vector.X, value or 0, vector.Z))
end

function v.flatten(vector: Vector3, p, value: number?)
	if p then
		if p == Enum.Axis.X then
			return (Vector3.new(value or 0, vector.Y, vector.Z))
		end

		if p == Enum.Axis.Y then
			return (Vector3.new(vector.X, value or 0, vector.Z))
		end

		if p == Enum.Axis.Z then
			return (Vector3.new(vector.X, vector.Y, value or 0))
		end
	end

	return (Vector3.new(vector.X, value or 0, vector.Z))
end

function v.getAxis(vector: Vector3, p)
	return vector * Vector3.FromAxis(p)
end

function v.setAxis(vector: Vector3, p, p2: number)
	local x = vector.X
	local y = vector.Y
	local z = vector.Z

	if p == Enum.Axis.X then
		return (Vector3.new(p2, y, z))
	end

	if p == Enum.Axis.Y then
		return (Vector3.new(x, p2, z))
	end

	if p == Enum.Axis.Z then
		return (Vector3.new(x, y, p2))
	end

	error("Invalid Axis")
end

function v.rotateVector3(vector: Vector3, cframe)
	if typeof(cframe) == "table" then
		cframe = CFrame.Angles(table.unpack(cframe))
	elseif typeof(cframe) == "Vector3" then
		cframe = CFrame.Angles(cframe.X, cframe.Y, cframe.Z)
	end

	return cframe:VectorToWorldSpace(vector)
end

function v.rotateVector2(point: Vector2, p: number)
	local v2 = math.sin(p)
	local v3 = math.cos(p)
	local v4 = point.X * v3 - point.Y * v2
	local v5 = point.X * v2 + point.Y * v3
	return Vector2.new(v4, v5)
end

function v.rotateVector(p, ...)
	if typeof(p) == "Vector3" then
		return v.rotateVector3(p, ...)
	end

	if typeof(p) == "Vector2" then
		return v.rotateVector2(p, ...)
	end

	error("VectorUtil.rotateVector: Invalid Vector Type")
end

function v.closestPointOnLine(vector: Vector3, vector2: Vector3, vector3: Vector3)
	return vector2 + vector3 * (vector3:Dot(vector - vector2) / vector3:Dot(vector3))
end

function v.closestPointsBetweenLines(vector: Vector3, vector2: Vector3, vector3: Vector3, vector4: Vector3)
	local dot = vector2:Dot(vector2)
	local dot2 = vector2:Dot(vector4)
	local dot3 = vector4:Dot(vector4)
	local dot4 = (vector - vector3):Dot(vector2)
	local dot5 = (vector - vector3):Dot(vector4)
	local v2 = (dot2 * dot5 - dot3 * dot4) / (dot * dot3 - dot2 * dot2)
	local v3 = (dot * dot5 - dot2 * dot4) / (dot * dot3 - dot2 * dot2)
	return vector + vector2 * v2, vector3 + vector4 * v3
end

function v.planeIntersectionPoint(vector: Vector3, vector2: Vector3, vector3: Vector3, vector4: Vector3)
	local v2 = (vector4:Dot(vector3) - vector4:Dot(vector)) / vector4:Dot(vector2)

	if v2 < 0 then
		return nil
	end

	return vector + vector2 * v2
end

function v.lineIntersectsSphere(vector: Vector3, vector2: Vector3, vector3: Vector3, p: number)
	return (v.closestPointOnLine(vector3, vector, vector2) - vector3).Magnitude <= p
end

function v.lineSegmentIntersectsSphere(vector: Vector3, vector2: Vector3, vector3: Vector3, p: number)
	local vector4 = vector2 - vector
	local v2 = (vector3 - vector):Dot(vector4) / vector4.Magnitude ^ 2
	return (vector3 - (vector + vector4 * (v2 < 0 and 0 or v2 > 1 and 1 or v2))).Magnitude ^ 2 <= p ^ 2
end

function v.calculatePlaneFromPoints(vector: Vector3, vector2: Vector3, vector3: Vector3)
	local unit = (vector2 - vector):Cross(vector3 - vector).Unit
	return v.calculatePlaneFromPointAndNormal(vector, unit)
end

function v.calculatePlaneFromPointAndNormal(vector: Vector3, vector2: Vector3)
	local v2 = vector.X * vector2.X + vector.Y * vector2.Y + vector.Z * vector2.Z
	return { vector2.X, vector2.Y, vector2.Z, v2 }
end

function v.pointLiesOnPlane(vector: Vector3, list)
	local v2 = list[1]
	local v3 = list[2]
	local v4 = list[3]
	return v2 * vector.X + v3 * vector.Y + v4 * vector.Z == list[4]
end

function v.projectVectorToPlane(vector: Vector3, vector2: Vector3?)
	local unit = (vector2 or createVector(0, 1, 0)).Unit
	return vector - vector:Dot(unit) * unit
end

function v.pointInPolygon2D(point: Vector2, list)
	local count = #list
	local count2 = 0

	for i = 1, count do
		local point2 = list[i]
		local point3 = list[i % count + 1]

		if not ((point2.Y > point.Y) ~= (point3.Y > point.Y) and (point3.X - point2.X) * (point.Y - point2.Y) / (point3.Y - point2.Y) + point2.X > point.X) then
			continue
		end

		count2 += 1
	end

	return count2 % 2 == 1
end

function v.pointInPolygon3D(vector: Vector3, list, vector2: Vector3?, flag: boolean?)
	if #list < 3 then
		return false
	end

	local vector3 = list[1]

	local function projectPointOntoPlane(vector4: Vector3, vector5: Vector3) -- 2 equivalent calls inferred from this helper
		return vector4 - vector5 * (vector4 - vector3):Dot(vector5)
	end

	local vector4 = vector2 or createVector(0, 1, 0)
	local v2 = {}

	for _, v3 in pairs(list) do
		table.insert(v2, projectPointOntoPlane(v3, vector4)) -- inferred equivalent call
	end

	local vector5 = projectPointOntoPlane(vector, vector4) -- inferred equivalent call
	local unit = (v2[2] - v2[1]).Unit
	local cross = vector4:Cross(unit)
	local vectors = {}

	for _, v3 in pairs(v2) do
		local vector6 = v3 - vector3
		table.insert(vectors, Vector2.new(vector6:Dot(unit), vector6:Dot(cross)))
	end

	local vector6 = vector5 - vector3
	local vector7 = Vector2.new(vector6:Dot(unit), vector6:Dot(cross))

	if flag then
		vectors = v.calculateConvexHullGiftWrap(vectors)
	end

	return v.pointInPolygon2D(vector7, vectors)
end

function v:calculateConvexHullGrahamScan()
	local count = #self

	if count < 3 then
		warn("Cannot calculate convex hull with less than 3 points.")
		return self
	end

	local v2 = 1

	for i = 2, count do
		if not (self[i].Y < self[v2].Y or self[i].Y == self[v2].Y and self[i].X < self[v2].X) then
			continue
		end

		v2 = i
	end

	local v3 = self[v2]
	local v4 = self[1]
	self[1] = v3
	self[v2] = v4
	local point = self[1]
	table.sort(self, function(a, b)
		local v5 = orientation(point, a, b) -- inferred equivalent call

		if v5 == 0 then
			return (point - a).Magnitude < (point - b).Magnitude
		end

		return v5 == 2
	end)
	local result = { self[1], self[2] }
	local v5 = 2

	for i = 3, count do
		while v5 >= 2 do
			if orientation(result[v5 - 1], result[v5], self[i]) == 2 then -- inferred equivalent call
				break
			end

			table.remove(result, v5)
			v5 -= 1
		end

		v5 += 1
		table.insert(result, v5, self[i])
	end

	return result
end

function v.calculateConvexHullGiftWrap(list)
	local count = #list

	if count < 3 then
		warn("Cannot calculate convex hull with less than 3 points.")
		return list
	end

	local v2 = 1

	for i = 2, count do
		if not (list[i].X < list[v2].X or list[i].X == list[v2].X and list[i].Y < list[v2].Y) then
			continue
		end

		v2 = i
	end

	local result = table.create((math.floor(count / 2)))
	local v3 = v2

	while true do
		table.insert(result, list[v3])
		local v4 = (v3 + 1) % count + 1

		for i = 1, count do
			if orientation(list[v3], list[i], list[v4]) == 2 then -- inferred equivalent call
				v4 = i
			end
		end

		if v4 == v2 then
			return result
		else
			v3 = v4
		end
	end
end

function v.reflect(vector: Vector3, vector2: Vector3)
	return vector - 2 * vector:Dot(vector2) * vector2
end

function v.reflectIgnoringY(vector: Vector3, vector2: Vector3)
	local vector3 = Vector3.new(vector2.X, 0, vector2.Z)
	local unit = vector3.Magnitude > 0 and vector3.Unit or createVector(0, 0, 0)
	return vector - 2 * vector:Dot(unit) * unit
end

return table.freeze(v)