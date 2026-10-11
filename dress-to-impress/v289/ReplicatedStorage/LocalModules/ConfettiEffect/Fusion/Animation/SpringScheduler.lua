local RunService = game:GetService("RunService")
local parent = script.Parent.Parent
require(parent.Types)
local packType = require(parent.Animation.packType)
local springCoefficients = require(parent.Animation.springCoefficients)
local updateAll = require(parent.Dependencies.updateAll)
local v = {}
local now = os.clock()
local SpringScheduler = {
	add = function(self)
		self._lastSchedule = now
		self._startDisplacements = {}
		self._startVelocities = {}

		for i, springGoal in ipairs(self._springGoals) do
			self._startDisplacements[i] = self._springPositions[i] - springGoal
			self._startVelocities[i] = self._springVelocities[i]
		end

		v[self] = true
	end,
	remove = function(p)
		v[p] = nil
	end
}

local function updateAllSprings()
	local v2 = {}
	now = os.clock()

	for k in pairs(v) do
		local v3, v4, v5, v6 = springCoefficients(now - k._lastSchedule, k._currentDamping, k._currentSpeed)
		local springPositions = k._springPositions
		local springVelocities = k._springVelocities
		local startDisplacements = k._startDisplacements
		local startVelocities = k._startVelocities
		local v7 = false

		for i, springGoal in ipairs(k._springGoals) do
			local startDisplacement = startDisplacements[i]
			local startVelocity = startVelocities[i]
			local v8 = startDisplacement * v3 + startVelocity * v4
			local v9 = startDisplacement * v5 + startVelocity * v6
			v7 = math.abs(v8) > 0.0001 or math.abs(v9) > 0.0001 or v7
			springPositions[i] = v8 + springGoal
			springVelocities[i] = v9
		end

		if not v7 then
			v2[k] = true
		end
	end

	for k in pairs(v) do
		k._currentValue = packType(k._springPositions, k._currentType)
		updateAll(k)
	end

	for k in pairs(v2) do
		v[k] = nil
	end
end

RunService:BindToRenderStep("__FusionSpringScheduler", Enum.RenderPriority.First.Value, updateAllSprings)
return SpringScheduler