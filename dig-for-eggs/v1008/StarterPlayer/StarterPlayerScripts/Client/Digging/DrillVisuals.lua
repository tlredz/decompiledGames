local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local v = {}

local function add(p) -- 2 equivalent calls inferred from this helper
	v[p] = { angle = 0, predicted = 0 }
end

local DrillVisuals = {}

for _, v2 in CollectionService:GetTagged("DigDrill") do
	add(v2) -- inferred equivalent call
end

CollectionService:GetInstanceAddedSignal("DigDrill"):Connect(add)
CollectionService:GetInstanceRemovedSignal("DigDrill"):Connect(function(p)
	v[p] = nil
end)

function DrillVisuals.pulse(p)
	if not v[p] then
		add(p) -- inferred equivalent call
	end

	v[p].predicted = workspace:GetServerTimeNow() + 0.2
	v[p].stopped = false
end

function DrillVisuals.stop(p)
	if v[p] then
		v[p].stopped = true
		v[p].predicted = 0
	end
end

function DrillVisuals.isActive(instance)
	local v2 = instance and v[instance]
	return v2 ~= nil
		and not v2.stopped
		and instance.Enabled
		and instance:IsDescendantOf(workspace)
		and workspace:GetServerTimeNow() <= math.max(v2.predicted, instance:GetAttribute("DrillActiveUntil") or 0)
end

RunService.PreSimulation:Connect(function(dt)
	for k, v2 in v do
		if not DrillVisuals.isActive(k) then
			continue
		end

		local handle = k:FindFirstChild("Handle")
		local drillRotor = handle and handle:FindFirstChild("DrillRotor")

		if not drillRotor then
			continue
		end

		v2.angle = (v2.angle + dt * 3.141592653589793 * (k:GetAttribute("DigSpeedMultiplier") or 4)) % 6.283185307179586
		drillRotor.Transform = CFrame.Angles(v2.angle, 0, 0)
	end
end)
return DrillVisuals