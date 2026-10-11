local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/CameraShaker")
local cameraShakeInstance = module.CameraShakeInstance
local v = {
	Bump = function()
		local v = cameraShakeInstance.new(2.5, 4, 0.1, 0.75)
		v.PositionInfluence = createVector(0.15, 0.15, 0.15)
		v.RotationInfluence = createVector(1, 1, 1)
		return v
	end,
	Explosion = function()
		local v = cameraShakeInstance.new(5, 10, 0, 1.5)
		v.PositionInfluence = createVector(0.25, 0.25, 0.25)
		v.RotationInfluence = createVector(4, 1, 1)
		return v
	end,
	Earthquake = function()
		local v = cameraShakeInstance.new(0.6, 3.5, 2, 10)
		v.PositionInfluence = createVector(0.25, 0.25, 0.25)
		v.RotationInfluence = createVector(1, 1, 4)
		return v
	end,
	BadTrip = function()
		local v = cameraShakeInstance.new(10, 0.15, 5, 10)
		v.PositionInfluence = createVector(0, 0, 0.15)
		v.RotationInfluence = createVector(2, 1, 4)
		return v
	end,
	HandheldCamera = function()
		local v = cameraShakeInstance.new(1, 0.25, 5, 10)
		v.PositionInfluence = createVector(0, 0, 0)
		v.RotationInfluence = createVector(1, 0.5, 0.5)
		return v
	end,
	Vibration = function()
		local v = cameraShakeInstance.new(0.4, 20, 2, 2)
		v.PositionInfluence = createVector(0, 0.15, 0)
		v.RotationInfluence = createVector(1.25, 0, 4)
		return v
	end,
	RoughDriving = function()
		local v = cameraShakeInstance.new(1, 2, 1, 1)
		v.PositionInfluence = createVector(0, 0, 0)
		v.RotationInfluence = createVector(1, 1, 1)
		return v
	end,
	ShortShake = function()
		local v = cameraShakeInstance.new(2.5, 6, 0, 0.8)
		v.PositionInfluence = createVector(0.1, 0.1, 0.1)
		v.RotationInfluence = createVector(2, 0.5, 0.5)
		return v
	end,
	RumbleLow1 = function()
		local v = cameraShakeInstance.new(0.8, 2.5, 0.05, 0.6)
		v.PositionInfluence = createVector(0.05, 0.05, 0.05)
		v.RotationInfluence = createVector(0.5, 0.25, 0.25)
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