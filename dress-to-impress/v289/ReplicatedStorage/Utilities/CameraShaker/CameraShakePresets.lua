local createVector = vector.create
local CameraShakeInstance = require(script.Parent.CameraShakeInstance)
local v = {
	Bump2 = function()
		local v = CameraShakeInstance.new(2.5, 4, 0.1, 0.75)
		v.PositionInfluence = createVector(0.15, 0.15, 0.15)
		v.RotationInfluence = createVector(1, 1, 1)
		return v
	end,
	Bump = function()
		local v = CameraShakeInstance.new(2, 7, 0, 0.75)
		v.PositionInfluence = createVector(0.25, 0.25, 0.25)
		v.RotationInfluence = createVector(0, 0, 0)
		return v
	end,
	Explosion = function()
		local v = CameraShakeInstance.new(5, 10, 0, 1.5)
		v.PositionInfluence = createVector(0.25, 0.25, 0.25)
		v.RotationInfluence = createVector(4, 1, 1)
		return v
	end,
	ExplosionSmall = function()
		local v = CameraShakeInstance.new(5, 10, 0, 0.75)
		v.PositionInfluence = createVector(0.25, 0.25, 0.25)
		v.RotationInfluence = createVector(2, 1, 1)
		return v
	end,
	MoonShake = function()
		local v = CameraShakeInstance.new(7, 20, 0, 2)
		v.PositionInfluence = createVector(0.05, 0.05, 0.05)
		v.RotationInfluence = createVector(0, 0, 0)
		return v
	end,
	Earthquake = function()
		local v = CameraShakeInstance.new(2, 3.5, 2, 10)
		v.PositionInfluence = createVector(0.25, 0.25, 0.25)
		v.RotationInfluence = createVector(1, 1, 4)
		return v
	end,
	BadTrip = function()
		local v = CameraShakeInstance.new(10, 0.15, 5, 10)
		v.PositionInfluence = createVector(0, 0, 0.15)
		v.RotationInfluence = createVector(2, 1, 4)
		return v
	end,
	HandheldCamera = function()
		local v = CameraShakeInstance.new(1, 0.25, 5, 10)
		v.PositionInfluence = createVector(0, 0, 0)
		v.RotationInfluence = createVector(1, 0.5, 0.5)
		return v
	end,
	Vibration = function()
		local v = CameraShakeInstance.new(0.4, 20, 2, 2)
		v.PositionInfluence = createVector(0, 0.15, 0)
		v.RotationInfluence = createVector(1.25, 0, 4)
		return v
	end,
	RoughDriving = function()
		local v = CameraShakeInstance.new(1, 2, 1, 1)
		v.PositionInfluence = createVector(0, 0, 0)
		v.RotationInfluence = createVector(1, 1, 1)
		return v
	end,
	Jumpscare = function()
		local v = CameraShakeInstance.new(10, 8, 0.1, 2)
		v.PositionInfluence = createVector(0.15, 0.15, 0)
		v.RotationInfluence = createVector(1, 1, 0.5)
		return v
	end,
	ElevatorRide = function()
		local v = CameraShakeInstance.new(0.3, 1.5, 2, 2)
		v.PositionInfluence = createVector(0.05, 0.1, 0.05)
		v.RotationInfluence = createVector(0.1, 0.1, 0.1)
		return v
	end
}
return (setmetatable({}, {
	__index = function(_, p)
		local v2 = v[p]

		if type(v2) == "function" then
			return v2()
		end

		error("No preset found with index \"" .. p .. "\"")
	end
}))