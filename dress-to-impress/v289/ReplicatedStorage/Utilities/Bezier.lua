local createVector = vector.create
local function fac(p: number)
	if p == 0 then
		return 1
	end

	return p * fac(p - 1)
end

local Bezier = {}
local class = {}
class.__index = class

function Bezier.new(points)
	return (setmetatable({ Points = points }, class))
end

function Bezier.fromParts(instance)
	local children = instance:GetChildren()
	table.sort(children, function(a, b)
		return tonumber(a.Name) < tonumber(b.Name)
	end)
	local positions = {}

	for _, v in children do
		table.insert(positions, v.Position)
	end

	return Bezier.new(positions)
end

function Bezier.random(cframe, p: number, range: NumberRange, value: number?)
	local v = value or 0.9

	if typeof(cframe) == "Vector3" then
		cframe = CFrame.new(cframe) * CFrame.fromEulerAnglesYXZ(
			math.random() * 3.141592653589793 * 2 - 3.141592653589793,
			math.random() * 3.141592653589793 * 2 - 3.141592653589793,
			math.random() * 3.141592653589793 * 2 - 3.141592653589793
		)
	end

	local positions = { cframe.Position }

	for _ = 1, p - 1 do
		local v2 = math.random(range.Min, range.Max)
		local v3 = v2 * v / 2
		local v4 = cframe.LookVector * v2 + cframe.Position
		local v5 = CFrame.new(v4.X, v4.Y, v4.Z, select(4, cframe:GetComponents())) * CFrame.new(math.random(-v3, v3), math.random(-v3, v3), 0)
		table.insert(positions, v5.Position)
		local cframe2 = CFrame.lookAt(cframe.Position, v5.Position)
		cframe = CFrame.new(v5.X, v5.Y, v5.Z, select(4, cframe2:GetComponents()))
	end

	return Bezier.new(positions)
end

function class:DeCasteljau(p: number)
	local v = { unpack(self.Points) }
	local count = #v

	for i = 1, count - 1 do
		for j = 1, count - i do
			v[j] = v[j] * (1 - p) + v[j + 1] * p
		end
	end

	return v[1]
end

function class.GetPoint(p, p2: number)
	local points = p.Points
	local v = #points - 1
	local v2 = createVector(0, 0, 0)

	for i = 0, v do
		local v3 = v == 0 and 1 or v * fac(v - 1)
		local v4 = i == 0 and 1 or i * fac(i - 1)
		local v5 = v - i
		v2 += v3 / (v4 * (v5 == 0 and 1 or v5 * fac(v5 - 1))) * p2 ^ i * (1 - p2) ^ (v - i) * points[i + 1]
	end

	return v2
end

function class:Polynomial()
	local points = self.Points
	local v = #points - 1
	local result = {}

	for i = 0, v do
		local v2 = createVector(0, 0, 0)

		for j = 0, i do
			local v3 = (-1) ^ (j + i) * points[j + 1]
			local v4 = j == 0 and 1 or j * fac(j - 1)
			local v5 = i - j
			v2 += v3 / (v4 * (v5 == 0 and 1 or v5 * fac(v5 - 1)))
		end

		local v3 = v2 * (v == 0 and 1 or v * fac(v - 1))
		local v4 = v - i
		result[i] = v3 / (v4 == 0 and 1 or v4 * fac(v4 - 1))
	end

	return function(p: number)
		local v2 = createVector(0, 0, 0)

		for i = 0, v do
			v2 += p ^ i * result[i]
		end

		return v2
	end, result
end

function class:UpdateLUT(value: number?, flag: boolean?)
	local v = value or 101
	local _points = self.Points
	local lut = {}
	local total = 0
	local v2 = nil

	for i = 0, v - 1 do
		local deCasteljau = self:DeCasteljau(i / (v - 1))

		if i ~= 0 then
			total += (v2 - deCasteljau).Magnitude
		end

		lut[i] = total
		v2 = deCasteljau
	end

	self.LUT = lut
	self.Length = total

	if flag or self.RMFLUT then
		local derivative = self:GetDerivative(-0.001)
		local unit = (derivative + self:GetSecondDerivative(-0.001)):Cross(derivative).Unit
		local rmflut = {
			[0] = { self:DeCasteljau(0), derivative, unit, unit:Cross(derivative) }
		}

		for i = 0, 99 do
			local v3 = rmflut[i]
			local v4 = (i + 1) / 100
			local v5 = { self:DeCasteljau(v4), self:GetDerivative(v4) }
			local vector = v5[1] - v3[1]
			local dot = vector:Dot(vector)
			local v6 = v3[3] - vector * 2 / dot * vector:Dot(v3[3])
			local v7 = v3[2] - vector * 2 / dot * vector:Dot(v3[2])
			local vector2 = v5[2] - v7
			v5[3] = v6 - vector2 * 2 / vector2:Dot(vector2) * vector2:Dot(v6)
			v5[4] = v5[3]:Cross(v5[2])
			rmflut[i + 1] = v5
		end

		self.RMFLUT = rmflut
	end
end

function class:ConvertT(p: number)
	if not self.Length then
		self:UpdateLUT()
	end

	local lut = self.LUT
	local v = self.Length * p
	local v2 = 0
	local v3 = 0

	for k, v4 in lut do
		if not (v4 <= v and v2 < v4) then
			continue
		end

		v3 = k
		v2 = v4
	end

	if v2 == v then
		return v3 / #lut
	end

	if lut[v3 + 1] then
		return (v3 + (v - v2) / (lut[v3 + 1] - v2)) / #lut
	end

	return (v3 + (v - v2) / (lut[v3 - 1] - v2)) / #lut
end

function class:GetDerivative(p: number)
	local points = self.Points
	local v = #points - 2
	local v2 = createVector(0, 0, 0)

	for i = 0, v do
		local v3 = v == 0 and 1 or v * fac(v - 1)
		local v4 = i == 0 and 1 or i * fac(i - 1)
		local v5 = v - i
		v2 += v3 / (v4 * (v5 == 0 and 1 or v5 * fac(v5 - 1))) * p ^ i * (1 - p) ^ (v - i) * (points[i + 2] - points[i + 1])
	end

	return v2 * (v + 1)
end

function class:GetSecondDerivative(p: number)
	local points = self.Points
	local v = #points - 3
	local v2 = createVector(0, 0, 0)

	for i = 0, v do
		local v3 = v == 0 and 1 or v * fac(v - 1)
		local v4 = i == 0 and 1 or i * fac(i - 1)
		local v5 = v - i
		v2 += v3 / (v4 * (v5 == 0 and 1 or v5 * fac(v5 - 1))) * p ^ i * (1 - p) ^ (v - i) * ((v + 2) * (v + 1) * (points[i + 3] - 2 * points[i + 2] + points[i + 1]))
	end

	return v2
end

function class:CreateDerivativeCurve(value: number?)
	local v = value or 1
	local points = self.Points
	local v2 = {}

	for i = 1, #points - v do
		local v3 = createVector(0, 0, 0)

		for j = 0, v do
			local v4 = (-1) ^ (v - j)
			local v5 = v == 0 and 1 or v * fac(v - 1)
			local v6 = j == 0 and 1 or j * fac(j - 1)
			local v7 = v - j
			v3 += v4 * (v5 / (v6 * (v7 == 0 and 1 or v7 * fac(v7 - 1)))) * points[i + j]
		end

		table.insert(v2, v3)
	end

	return Bezier.new(v2)
end

function class:GetCurvature(p: number)
	local derivative = self:GetDerivative(p)
	return derivative:Cross(self:GetSecondDerivative(p)).Magnitude / derivative.Magnitude ^ 3
end

function class.GetIterations(p, p2: number, callback)
	local v = callback or class.DeCasteljau
	local result = {}

	for i = 0, p2 - 1 do
		table.insert(result, v(p, i / (p2 - 1)))
	end

	return result
end

function class.Subdivide(p, value: number?)
	local points = p.Points
	local count = #points
	local v = {}
	local v2 = value or 0.5
	local v3 = {}

	for i = 1, count - 1 do
		for j = 1, count - i do
			if j == 1 then
				table.insert(v3, points[1])
			end

			if j == count - i then
				table.insert(v, points[j + 1])
			end

			points[j] = points[j] * (1 - v2) + points[j + 1] * v2
		end
	end

	table.insert(v3, points[1])
	table.insert(v, points[1])
	return Bezier.new(v3), Bezier.new(v)
end

function class.ElevateDegree(p, p2: number?)
	local v = nil

	for _ = 1, p2 == nil and 1 or p2 do
		local v2 = v or p.Points
		v = {}
		local count = #v2
		v[1] = v2[1]
		v[count + 1] = v2[count]

		for i = 2, count do
			v[i] = (i - 1) / count * v2[i - 1] + (count - i + 1) / count * v2[i]
		end
	end

	return Bezier.new(v)
end

local ModuleScript

if script:FindFirstChildWhichIsA("ModuleScript") then
	ModuleScript = require(script:FindFirstChildWhichIsA("ModuleScript"))
else
	ModuleScript = nil
end

local function len(rmflut) -- 1 equivalent call inferred from this helper
	local count = 0

	for _ in rmflut do
		count += 1
	end

	return count - 1
end

local function findRoots(list)
	local count = 0
	local result = {}

	for _ in list do
		count += 1
	end

	for i = 0, count - 1 - 1 do
		result[i] = 0
	end

	local count2 = 0

	for _ in list do
		count2 += 1
	end

	local v = count2 - 1
	local cmplx = ModuleScript.cmplx(0, 1)
	local v2 = math.pow(math.abs(list[0] / list[v]), 1 / v)
	local v3 = 6.283185307179586 / v
	local v4 = v3 / (v + 1)

	for i = 0, v - 1 do
		result[i] = ModuleScript.cmplx(v2, 0) * ModuleScript.exp(cmplx * ModuleScript.cmplx(v3 * i + v4, 0))
	end

	local v5 = {}

	for i = 0, v do
		v5[i] = 0
	end

	local cmplx2 = ModuleScript.cmplx(1e-14, 0)
	local count3 = 0
	local total = 0
	local count4 = 0

	for _ in v5 do
		count3 += 1
	end

	for i = 0, count3 - 1 - 1 do
		total += ModuleScript.pow(ModuleScript.abs(v5[i] - result[i]), 2)
	end

	local sqrt = ModuleScript.sqrt(total)

	while cmplx2 < sqrt and count4 < 10000 do
		count4 += 1

		for k, v6 in result do
			v5[k] = ModuleScript.cmplx(v6.Re, v6.Im)
		end

		local count5 = 0

		for _ in result do
			count5 += 1
		end

		for i = 0, count5 - 1 do
			local count6 = 0

			for _ in list do
				count6 += 1
			end

			local v6 = count6 - 1 + 1
			local cmplx3 = ModuleScript.cmplx(0, 0)
			local cmplx4 = ModuleScript.cmplx(list[v6 - 1], 0)

			for j = v6 - 2, 0, -1 do
				cmplx3 = cmplx3 * v5[i] + cmplx4
				cmplx4 = ModuleScript.cmplx(list[j], 0) + v5[i] * cmplx4
			end

			local v7 = cmplx4 / cmplx3
			local cmplx5 = ModuleScript.cmplx(0, 0)
			local count7 = 0

			for _ in v5 do
				count7 += 1
			end

			for j = 0, count7 - 1 - 1 do
				if j ~= i then
					cmplx5 += 1 / (v5[i] - v5[j])
				end
			end

			result[i] -= v7 / (1 - v7 * cmplx5)
		end

		local count6 = 0
		local total2 = 0

		for _ in v5 do
			count6 += 1
		end

		for i = 0, count6 - 1 - 1 do
			total2 += ModuleScript.pow(ModuleScript.abs(v5[i] - result[i]), 2)
		end

		sqrt = ModuleScript.sqrt(total2)
	end

	for k, v6 in result do
		result[k] = v6.Re
	end

	return result
end

function class:GetExtrema()
	if not ModuleScript then
		error("GetExtrema requires the installation of another module, please check the Bézier module or docs for more information.")
	end

	local _, v = self:CreateDerivativeCurve():Polynomial()
	local result = {}

	for _, v2 in { "X", "Y", "Z" } do
		local v3 = 0
		local v4 = 1
		local v5 = self:DeCasteljau(v3)[v2]
		local v6 = self:DeCasteljau(v4)[v2]
		local v7 = {}

		for k, v8 in v do
			v7[k] = v8[v2]
		end

		local roots = findRoots(v7)

		for _, root in roots do
			if not (root > 0.01 and root < 0.99) then
				continue
			end

			local v8 = self:DeCasteljau(root)[v2]

			if v6 < v5 then
				if v8 < v6 then
					v4 = root
					v6 = v8
				end

				if v5 < v8 then
					v3 = root
					v5 = v8
				end
			else
				if v8 < v5 then
					v3 = root
					v5 = v8
				end

				if v6 < v8 then
					v4 = root
					v6 = v8
				end
			end
		end

		result[v2] = { v3, v4 }
	end

	return result
end

function class:GetBoundingBox(flag: boolean?, flag2: boolean?)
	if flag then
		if not flag2 then
			local extrema = self:GetExtrema()
			return
				Vector3.new(
					self:DeCasteljau(extrema.X[1]).X,
					self:DeCasteljau(extrema.Y[1]).Y,
					self:DeCasteljau(extrema.Z[1]).Z
				),
				(Vector3.new(
					self:DeCasteljau(extrema.X[2]).X,
					self:DeCasteljau(extrema.Y[2]).Y,
					self:DeCasteljau(extrema.Z[2]).Z
				))
		end

		local point = self.Points[1]
		local v = {}

		for _, point2 in self.Points do
			table.insert(v, point2 - point)
		end

		local count = #v
		local v2 = math.atan2(v[count].Z, v[count].X)

		for k, v3 in v do
			v[k] = Vector3.new(
				v3.X * math.cos(-v2) - v3.Z * math.sin(-v2),
				v3.Y,
				v3.X * math.sin(-v2) + v3.Z * math.cos(-v2)
			)
		end

		local v3 = Bezier.new(v)
		local extrema = v3:GetExtrema()
		local x = v3:DeCasteljau(extrema.X[1]).X
		local x2 = v3:DeCasteljau(extrema.X[2]).X
		local y = v3:DeCasteljau(extrema.Y[1]).Y
		local y2 = v3:DeCasteljau(extrema.Y[2]).Y
		local z = v3:DeCasteljau(extrema.Z[1]).Z
		local z2 = v3:DeCasteljau(extrema.Z[2]).Z
		local vector = Vector3.new(math.abs(x2 - x), math.abs(y2 - y), (math.abs(z2 - z)))
		local vector2 = Vector3.new((x + x2) / 2, (y + y2) / 2, (z + z2) / 2)
		local midpoint = (Vector3.new(0, 0, -vector.Z) + vector2 * 2) / 2
		local vector3 = Vector3.new(
			point.X + vector2.X * math.cos(v2) - vector2.Z * math.sin(v2),
			point.Y + vector2.Y,
			point.Z + vector2.X * math.sin(v2) + vector2.Z * math.cos(v2)
		)
		local vector4 = Vector3.new(
			point.X + midpoint.X * math.cos(v2) - midpoint.Z * math.sin(v2),
			point.Y + midpoint.Y,
			point.Z + midpoint.X * math.sin(v2) + midpoint.Z * math.cos(v2)
		)
		return CFrame.lookAt(vector3, vector4), vector, Vector3.new(x, y, z), (Vector3.new(x2, y2, z2))
	else
		local x = 1e999
		local x2 = -1e999
		local z = x2
		local z2 = x
		local y = z
		local y2 = z2
		z = y
		z2 = y2
		y = z

		for _, point in self.Points do
			if point.X < x then
				x = point.X
			end

			if x2 < point.X then
				x2 = point.X
			end

			if point.Y < y2 then
				y2 = point.Y
			end

			if y < point.Y then
				y = point.Y
			end

			if point.Z < z2 then
				z2 = point.Z
			end

			if z < point.Z then
				z = point.Z
			end
		end

		return Vector3.new(x, y2, z2), (Vector3.new(x2, y, z))
	end
end

function class:GetNormal(p: number)
	if not self.RMFLUT then
		self:UpdateLUT(nil, true)
	end

	local rmflut = self.RMFLUT
	local v = len(rmflut) -- inferred equivalent call
	local v2 = p * v
	local v3 = math.floor(v2)

	if v2 == v3 then
		return { o = rmflut[v3][1], dt = rmflut[v3][2], r = rmflut[v3][3], n = rmflut[v3][4] }
	end

	local v4 = v3 + 1
	local v5 = v3 / v
	local v6 = (p - v5) / (v4 / v - v5)
	local result = {}

	for k, v7 in { "o", "dt", "r", "n" } do
		result[v7] = rmflut[v3][k]:Lerp(rmflut[v4][k], v6)
	end

	return result
end

local function deepCopy(items)
	local result = {}

	for k, item in items do
		if type(item) == "table" then
			item = deepCopy(item)
		end

		result[k] = item
	end

	return result
end

function class.Clone(p)
	return (setmetatable(deepCopy(p), class))
end

function class.Destroy(list)
	table.clear(list)
	setmetatable(list, nil)
end

return Bezier