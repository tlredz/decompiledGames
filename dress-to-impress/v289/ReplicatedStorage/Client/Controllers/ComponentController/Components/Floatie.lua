local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Component = require(ReplicatedStorage.Packages.Component)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Spring = require(ReplicatedStorage.Utilities.Spring)
local random = Random.new(os.time())
local v = Component.new({
	Tag = "Floatie",
	Ancestors = { workspace },
	Extensions = {}
})

local function safeAxis(vector: Vector3) -- 1 equivalent call inferred from this helper
	if vector.Magnitude < 1e-6 then
		return createVector(0, 1, 0)
	end

	return vector.Unit
end

function v:Construct()
	local instance = self.Instance
	self._janitor = Janitor.new()
	self.Instance:SetAttribute("ForceRender", true)
	self._originalPivot = instance:GetPivot()
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	self.addedVFX = {}

	for _, child in ReplicatedStorage.Assets.VFX.GravityVFX:GetChildren() do
		local clone = child:Clone()
		clone.Parent = primaryPart
		table.insert(self.addedVFX, clone)
	end

	local floatiePosition = instance:GetAttribute("FloatiePosition")
		or primaryPart.Position + primaryPart.CFrame.LookVector * random:NextInteger(5, 10) + primaryPart.CFrame.UpVector * random:NextInteger(0, 6)
	local properties = {
		seedX = random:NextInteger(-50000, 50000),
		seedZ = random:NextInteger(-50000, 50000),
		hoverAmplitude = random:NextNumber(0.6, 1),
		driftAmplitude = random:NextNumber(1, 2),
		hoverFrequency = random:NextNumber(0.12, 0.25),
		driftSpeed = random:NextNumber(0.05, 0.1),
		rotationAxis = safeAxis(Vector3.new( -- inferred equivalent call
			random:NextNumber(-1, 1),
			random:NextNumber(-1, 1),
			random:NextNumber(-1, 1)
		)),
		rotationSpeed = random:NextNumber(0.015, 0.035),
		primary = primaryPart,
		basePosition = floatiePosition,
		time = 0
	}
	self._spr = Spring.new(0.7, 1.5, createVector(0, 0, 0))
	self._properties = properties
	self._anchor = self._originalPivot.Position * 1

	if self._stopped then
		return
	end

	local heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
		if self._stopped then
			return
		end

		self:Step(dt)
	end)
	self._janitor:Add(heartbeatConnection)
end

function v:Step(p: number)
	local properties = self._properties

	if not (properties and self._originalPivot) then
		return
	end

	properties.time += p
	local v2 = math.sin(properties.time * 3.141592653589793 * 2 * properties.hoverFrequency) * properties.hoverAmplitude
	local v3 = math.noise(properties.seedX, properties.time * properties.driftSpeed, 0) * properties.driftAmplitude
	local v4 = math.noise(properties.seedZ, 0, properties.time * properties.driftSpeed) * properties.driftAmplitude
	self._spr:setGoal((Vector3.new(v3, v2, v4)))
	self._spr:step(p)
	local v5 = select(1, self._spr:getState())
	local v6 = 1 - math.exp(p * -3)
	self._anchor = self._anchor:Lerp(properties.basePosition, v6)
	local v7 = properties.time * properties.rotationSpeed * 3.141592653589793 * 2 % 6.283185307179586
	local cframe = CFrame.fromAxisAngle(properties.rotationAxis, v7)
	local v8 = CFrame.new(self._anchor) * self._originalPivot.Rotation * cframe

	if self._stopped then
		return
	end

	self.Instance:PivotTo(v8 * CFrame.new(v5))
end

function v:Stop()
	self._stopped = true
	self._janitor:Destroy()
	self.Instance:SetAttribute("ForceRender", true)
	self.Instance:WaitForChild("DisplayOnMouseHover", 5)
	self.Instance:PivotTo(self._originalPivot)

	if self.addedVFX then
		for k, v2 in self.addedVFX do
			v2:Destroy()
			self.addedVFX[k] = nil
		end
	end

	task.wait(1)
	self.Instance:SetAttribute("ForceRender", false)
end

return v