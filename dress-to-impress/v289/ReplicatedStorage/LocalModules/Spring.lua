--!native
local createVector = vector.create
local RunService = game:GetService("RunService")
local exp = math.exp
local sin = math.sin
local cos = math.cos
local min = math.min
local max = math.max
local sqrt = math.sqrt
local atan2 = math.atan2
local round = math.round

local function magnitudeSq(items)
	local total = 0

	for _, item in items do
		total += item ^ 2
	end

	return total
end

local function distanceSq(items, g) -- 1 equivalent call inferred from this helper
	local total = 0

	for k, item in items do
		total += (g[k] - item) ^ 2
	end

	return total
end

local class = {}
class.__index = class

function class.new(p: number, p2: number, p3, rawGoal, typedat)
	local intermediate = typedat.toIntermediate(p3)
	return (setmetatable({
		d = p,
		f = p2,
		g = intermediate,
		p = intermediate,
		v = table.create(#intermediate, 0),
		typedat = typedat,
		rawGoal = rawGoal
	}, class))
end

function class:setGoal(rawGoal)
	self.rawGoal = rawGoal
	self.g = self.typedat.toIntermediate(rawGoal)
end

function class:setDampingRatio(p: number)
	self.d = p
end

function class:setFrequency(p: number)
	self.f = p
end

function class:canSleep()
	local total = 0

	for _, v in self.v do
		total += v ^ 2
	end

	return not (total > 0.0001) and not (distanceSq(self.p, self.g) > 6.781684027777778e-8) -- inferred equivalent call
end

function class:step(p: number)
	local d = self.d
	local v = self.f * 6.283185307179586
	local g = self.g
	local p2 = self.p
	local v2 = self.v

	if d == 1 then
		local v3 = exp(-v * p)
		local v4 = p * v3
		local v5 = v3 + v4 * v
		local v6 = v3 - v4 * v
		local v7 = v4 * v * v

		for i = 1, #p2 do
			local v8 = p2[i] - g[i]
			p2[i] = v8 * v5 + v2[i] * v4 + g[i]
			v2[i] = v2[i] * v6 - v8 * v7
		end
	elseif d < 1 then
		local v3 = exp(-d * v * p)
		local v4 = sqrt(1 - d * d)
		local v5 = cos(p * v * v4)
		local v6 = sin(p * v * v4)
		local v7

		if v4 > 0.00001 then
			v7 = v6 / v4
		else
			local v8 = p * v
			v7 = v8 + (v8 * v8 * (v4 * v4) * (v4 * v4) / 20 - v4 * v4) * (v8 * v8 * v8) / 6
		end

		local v8

		if v * v4 > 0.00001 then
			v8 = v6 / (v * v4)
		else
			local v9 = v * v4
			v8 = p + (p * p * (v9 * v9) * (v9 * v9) / 20 - v9 * v9) * (p * p * p) / 6
		end

		for i = 1, #p2 do
			local v9 = p2[i] - g[i]
			p2[i] = (v9 * (v5 + v7 * d) + v2[i] * v8) * v3 + g[i]
			v2[i] = (v2[i] * (v5 - v7 * d) - v9 * (v7 * v)) * v3
		end
	else
		local v3 = sqrt(d * d - 1)
		local v4 = -v * (d + v3)
		local v5 = -v * (d - v3)
		local v6 = exp(v4 * p)
		local v7 = exp(v5 * p)

		for i = 1, #p2 do
			local v8 = p2[i] - g[i]
			local v9 = (v2[i] - v8 * v4) / (2 * v * v3)
			local v10 = v6 * (v8 - v9)
			p2[i] = v10 + v9 * v7 + g[i]
			v2[i] = v10 * v4 + v9 * v7 * v5
		end
	end

	return self.typedat.fromIntermediate(self.p)
end

local class2 = {}
class2.__index = class2

function class2.new(p: number, p2: number, cframe: CFrame, cframe2: CFrame)
	return (setmetatable({
		d = p,
		f = p2,
		g = cframe2:Orthonormalize(),
		p = cframe:Orthonormalize(),
		v = createVector(0, 0, 0)
	}, class2))
end

function class2:setGoal(cframe: CFrame)
	self.g = cframe:Orthonormalize()
end

function class2:setDampingRatio(p: number)
	self.d = p
end

function class2:setFrequency(p: number)
	self.f = p
end

local function dot(vector: Vector3, vector2: Vector3) -- 6 equivalent calls inferred from this helper
	return vector.X * vector2.X + vector.Y * vector2.Y + vector.Z * vector2.Z
end

local function areRotationsClose(cframe: CFrame, g: CFrame) -- 1 equivalent call inferred from this helper
	local v = dot(cframe.XVector, g.XVector) -- inferred equivalent call
	local v2 = dot(cframe.YVector, g.YVector) -- inferred equivalent call
	local v3 = dot(cframe.ZVector, g.ZVector) -- inferred equivalent call
	return v + v2 + v3 > 2.9999999695382584
end

local function angleDiff(cframe: CFrame, cframe2: CFrame)
	local v = dot(cframe.XVector, cframe2.XVector) -- inferred equivalent call
	local v2 = dot(cframe.YVector, cframe2.YVector) -- inferred equivalent call
	local v3 = dot(cframe.ZVector, cframe2.ZVector) -- inferred equivalent call
	local v4 = v + v2 + v3 - 1
	return (atan2(sqrt((max(0, 1 - v4 * v4 * 0.25))), v4 * 0.5))
end

local function fromAxisAngle(unit: Vector3, magnitude: number)
	local v = cos(magnitude)
	local v2 = sin(magnitude)
	local x = unit.X
	local y = unit.Y
	local z = unit.Z
	local v3 = x * y * (1 - v)
	local v4 = y * z * (1 - v)
	local v5 = z * x * (1 - v)
	local vector = Vector3.new(x * x * (1 - v) + v, v3 + z * v2, v5 - y * v2)
	local vector2 = Vector3.new(v3 - z * v2, y * y * (1 - v) + v, v4 + x * v2)
	local vector3 = Vector3.new(v5 + y * v2, v4 - x * v2, z * z * (1 - v) + v)
	return CFrame.fromMatrix(createVector(0, 0, 0), vector, vector2, vector3):Orthonormalize()
end

local function rotateAxis(vector: Vector3, g: CFrame) -- 3 equivalent calls inferred from this helper
	local identity = CFrame.identity
	local magnitude = vector.Magnitude

	if magnitude > 1e-6 then
		identity = fromAxisAngle(vector.Unit, magnitude)
	end

	return identity * g
end

local function axisAngleDiff(cframe: CFrame, g: CFrame) -- 1 equivalent call inferred from this helper
	local axisAngle = (cframe * g:Inverse()):ToAxisAngle()
	local v = angleDiff(cframe, g)
	return axisAngle.Unit * v
end

function class2:canSleep()
	local v = areRotationsClose(self.p, self.g) -- inferred equivalent call
	local v2 = self.v.Magnitude < 0.0017453292519943296
	return v and v2
end

function class2:step(p: number)
	local d = self.d
	local v = self.f * 6.283185307179586
	local g = self.g
	local p2 = self.p
	local v2 = self.v
	local v3 = axisAngleDiff(p2, g) -- inferred equivalent call
	local v4 = exp(-d * v * p)
	local v5, v6

	if d == 1 then
		local vector = (v3 * (1 + v * p) + v2 * p) * v4
		v5 = rotateAxis(vector, g) -- inferred equivalent call
		v6 = (v2 * (1 - p * v) - v3 * (p * v * v)) * v4
	elseif d < 1 then
		local v7 = sqrt(1 - d * d)
		local v8 = cos(p * v * v7)
		local v9 = sin(p * v * v7)
		local v10 = v9 / (v * v7)
		local v11 = v9 / v7
		local vector = (v3 * (v8 + v11 * d) + v2 * v10) * v4
		v5 = rotateAxis(vector, g) -- inferred equivalent call
		v6 = (v2 * (v8 - v11 * d) - v3 * (v11 * v)) * v4
	else
		local v7 = sqrt(d * d - 1)
		local v8 = -v * (d + v7)
		local v9 = -v * (d - v7)
		local v10 = (v2 - v3 * v8) / (2 * v * v7)
		local v11 = (v3 - v10) * exp(v8 * p)
		local v12 = v10 * exp(v9 * p)
		local vector = v11 + v12
		v5 = rotateAxis(vector, g) -- inferred equivalent call
		v6 = v11 * v8 + v12 * v9
	end

	self.p = v5
	self.v = v6
	return v5
end

local vector = {
	springType = class.new,
	toIntermediate = function(data)
		return { data.X, data.Y, data.Z }
	end,
	fromIntermediate = function(list)
		return (Vector3.new(list[1], list[2], list[3]))
	end
}
local class3 = {}
class3.__index = class3

function class3.new(p: number, p2: number, cframe: CFrame, cframe2: CFrame, _)
	return (setmetatable(
		{
			rawGoal = cframe2,
			_position = class.new(p, p2, cframe.Position, cframe2.Position, vector),
			_rotation = class2.new(p, p2, cframe.Rotation, cframe2.Rotation)
		},
		class3
	))
end

function class3:setGoal(rawGoal: CFrame)
	self.rawGoal = rawGoal
	self._position:setGoal(rawGoal.Position)
	self._rotation:setGoal(rawGoal.Rotation)
end

function class3:setDampingRatio(p: number)
	self._position.d = p
	self._rotation.d = p
end

function class3:setFrequency(p: number)
	self._position.f = p
	self._rotation.f = p
end

function class3:canSleep()
	return self._position:canSleep() and self._rotation:canSleep()
end

function class3:step(p)
	local vector2 = self._position:step(p)
	return self._rotation:step(p) + vector2
end

local function inverseGammaCorrectD65(p) -- 3 equivalent calls inferred from this helper
	return p < 0.0404482362771076 and p / 12.92 or 0.87941546140213 * (p + 0.055) ^ 2.4
end

local function gammaCorrectD65(p) -- 3 equivalent calls inferred from this helper
	return p < 0.0031306684425 and 12.92 * p or 1.055 * p ^ (5 / 12) - 0.055
end

local function rgbToLuv(value: Color3)
	local r = value.R
	local g = value.G
	local b = value.B
	local v = inverseGammaCorrectD65(r) -- inferred equivalent call
	local v2 = inverseGammaCorrectD65(g) -- inferred equivalent call
	local v3 = inverseGammaCorrectD65(b) -- inferred equivalent call
	local v4 = 0.9257063972951867 * v - 0.8333736323779866 * v2 - 0.09209820666085898 * v3
	local v5 = 0.2125862307855956 * v + 0.7151703037034108 * v2 + 0.0722004986433362 * v3
	local v6 = 3.6590806972265884 * v + 11.442689580057424 * v2 + 4.114991502426484 * v3
	local v7 = v5 > 0.008856451679035631 and 116 * v5 ^ (1 / 3) - 16 or 903.296296296296 * v5
	local v8, v9

	if v6 > 1e-14 then
		v8 = v7 * v4 / v6
		v9 = v7 * (9 * v5 / v6 - 0.46832)
	else
		v8 = -0.19783 * v7
		v9 = -0.46832 * v7
	end

	return { v7, v8, v9 }
end

local function luvToRgb(list)
	local v = list[1]

	if v < 0.0197955 then
		return Color3.new(0, 0, 0)
	end

	local v2 = list[2] / v + 0.19783
	local v3 = list[3] / v + 0.46832
	local v4 = (v + 16) / 116
	local v5 = v4 > 6 / 29 and v4 * v4 * v4 or v4 * (108 / 841) - 0.01771290335807126
	local v6 = v5 * v2 / v3
	local v7 = v5 * ((3 - v2 * 0.75) / v3 - 5)
	local v8 = v6 * 7.2914074 - v5 * 1.537208 - v7 * 0.4986286
	local v9 = v6 * -2.180094 + v5 * 1.8757561 + v7 * 0.0415175
	local v10 = v6 * 0.1253477 - v5 * 0.2040211 + v7 * 1.0569959

	if v8 < 0 and v8 < v9 and v8 < v10 then
		v9 -= v8
		v10 -= v8
		v8 = 0
	elseif v9 < 0 and v9 < v10 then
		v8 -= v9
		v10 -= v9
		v9 = 0
	elseif v10 < 0 then
		v8 -= v10
		v9 -= v10
		v10 = 0
	end

	return Color3.new(min(gammaCorrectD65(v8), 1), min(gammaCorrectD65(v9), 1), (min(gammaCorrectD65(v10), 1))) -- inferred equivalent call
end

local v = {
	boolean = {
		springType = class.new,
		toIntermediate = function(p)
			return { p and 1 or 0 }
		end,
		fromIntermediate = function(list)
			return list[1] >= 0.5
		end
	},
	number = {
		springType = class.new,
		toIntermediate = function(p)
			return { p }
		end,
		fromIntermediate = function(list)
			return list[1]
		end
	},
	NumberRange = {
		springType = class.new,
		toIntermediate = function(p)
			return { p.Min, p.Max }
		end,
		fromIntermediate = function(list)
			return NumberRange.new(list[1], list[2])
		end
	},
	UDim = {
		springType = class.new,
		toIntermediate = function(p)
			return { p.Scale, p.Offset }
		end,
		fromIntermediate = function(list)
			return UDim.new(list[1], (round(list[2])))
		end
	},
	UDim2 = {
		springType = class.new,
		toIntermediate = function(p)
			local x = p.X
			local y = p.Y
			return { x.Scale, x.Offset, y.Scale, y.Offset }
		end,
		fromIntermediate = function(list)
			return UDim2.new(list[1], round(list[2]), list[3], (round(list[4])))
		end
	},
	Vector2 = {
		springType = class.new,
		toIntermediate = function(p)
			return { p.X, p.Y }
		end,
		fromIntermediate = function(list)
			return Vector2.new(list[1], list[2])
		end
	},
	Vector3 = vector,
	Color3 = { springType = class.new, toIntermediate = rgbToLuv, fromIntermediate = luvToRgb },
	ColorSequence = {
		springType = class.new,
		toIntermediate = function(sequence)
			local keypoints = sequence.Keypoints
			local v = rgbToLuv(keypoints[1].Value)
			local v2 = rgbToLuv(keypoints[#keypoints].Value)
			return { v[1], v[2], v[3], v2[1], v2[2], v2[3] }
		end,
		fromIntermediate = function(list)
			return ColorSequence.new(luvToRgb({ list[1], list[2], list[3] }), luvToRgb({ list[4], list[5], list[6] }))
		end
	},
	CFrame = { springType = class3.new, toIntermediate = error, fromIntermediate = error }
}
local v2 = {
	Pivot = {
		class = "PVInstance",
		get = function(instance)
			return instance:GetPivot()
		end,
		set = function(instance, cframe: CFrame)
			instance:PivotTo(cframe)
		end
	},
	Scale = {
		class = "Model",
		get = function(object)
			return object:GetScale()
		end,
		set = function(instance, value: number)
			instance:ScaleTo((math.clamp(value, 1.402e-45, 16777216)))
		end
	}
}

local function getProperty(camera, k: string) -- 1 equivalent call inferred from this helper
	local v3 = v2[k]

	if v3 and camera:IsA(v3.class) then
		return v3.get(camera)
	end

	return camera[k]
end

local function setProperty(instance, k: string, p) -- 3 equivalent calls inferred from this helper
	local v3 = v2[k]

	if v3 and instance:IsA(v3.class) then
		v3.set(instance, p)
	else
		instance[k] = p
	end
end

local v3 = {}
local v4 = {}
local v5 = {}

local function processSprings(items, dt: number)
	for k, item in items do
		for k2, v6 in item do
			if v6:canSleep() then
				item[k2] = nil
				setProperty(k, k2, v6.rawGoal) -- inferred equivalent call
			else
				setProperty(k, k2, v6:step(dt)) -- inferred equivalent call
			end
		end

		if next(item) then
			continue
		end

		items[k] = nil
		local v6 = v5[k]

		if not v6 then
			continue
		end

		v5[k] = nil

		for _, callback in v6 do
			task.spawn(callback)
		end
	end
end

RunService.PreSimulation:Connect(function(dt)
	processSprings(v3, dt)
end)
RunService.PostSimulation:Connect(function(dt)
	processSprings(v4, dt)
end)

local function assertType(p: number, p2: string, value: string, p3)
	if not value:find((typeof(p3))) then
		error(`bad argument #{p} to {p2} ({value} expected, got {typeof(p3)})`, 3)
	end
end

return table.freeze({
	target = function(camera, p: number, p2: number, items)
		if not ("Instance"):find((typeof(camera))) then
			error(`bad argument #{1} to spr.target (Instance expected, got {typeof(camera)})`, 3)
		end

		if not ("number"):find((typeof(p))) then
			error(`bad argument #{2} to spr.target (number expected, got {typeof(p)})`, 3)
		end

		if not ("number"):find((typeof(p2))) then
			error(`bad argument #{3} to spr.target (number expected, got {typeof(p2)})`, 3)
		end

		if not ("table"):find((typeof(items))) then
			error(`bad argument #{4} to spr.target (table expected, got {typeof(items)})`, 3)
		end

		if p ~= p or p < 0 then
			error(("expected damping ratio >= 0; got %.2f"):format(p), 2)
		end

		if p2 ~= p2 or p2 < 0 then
			error(("expected undamped frequency >= 0; got %.2f"):format(p2), 2)
		end

		local v6

		if camera:IsA("Camera") then
			v6 = v4
		else
			v6 = v3
		end

		local v7 = v6[camera]

		if not v7 then
			v7 = {}
			v6[camera] = v7
		end

		for k, item in items do
			local property = getProperty(camera, k) -- inferred equivalent call

			if typeof(item) ~= typeof(property) then
				error(`bad property {k} to spr.target ({typeof(property)} expected, got {typeof(item)})`, 2)
			end

			if p2 == 1e999 then
				setProperty(camera, k, item) -- inferred equivalent call
				v7[k] = nil
			else
				local v8 = v7[k]

				if not v8 then
					local v9 = v[typeof(item)]

					if not v9 then
						error("unsupported type: " .. typeof(item), 2)
					end

					v8 = v9.springType(p, p2, property, item, v9)
					v7[k] = v8
				end

				v8:setGoal(item)
				v8:setDampingRatio(p)
				v8:setFrequency(p2)
			end
		end

		if not next(v7) then
			v6[camera] = nil
		end
	end,
	stop = function(p, p2: string?)
		if not ("Instance"):find((typeof(p))) then
			error(`bad argument #{1} to spr.stop (Instance expected, got {typeof(p)})`, 3)
		end

		if not ("string|nil"):find((typeof(p2))) then
			error(`bad argument #{2} to spr.stop (string|nil expected, got {typeof(p2)})`, 3)
		end

		if p2 then
			local v6 = v3[p] or v4[p]

			if v6 then
				v6[p2] = nil
			end
		else
			v3[p] = nil
			v4[p] = nil
		end
	end,
	completed = function(p, callback)
		if not ("Instance"):find((typeof(p))) then
			error(`bad argument #{1} to spr.completed (Instance expected, got {typeof(p)})`, 3)
		end

		if not ("function"):find((typeof(callback))) then
			error(`bad argument #{2} to spr.completed (function expected, got {typeof(callback)})`, 3)
		end

		local v6 = v5[p]

		if v6 then
			table.insert(v6, callback)
		else
			v5[p] = { callback }
		end
	end
})