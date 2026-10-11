local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local AbuseEventConfig = require(Shared.AbuseEventConfig)
local VisualConfig = { EventKinds = AbuseEventConfig.EventKinds }
local clones = {}

for k, v in {
	EggRain = require(script.Parent.EggRainConfig),
	TrainingOverdrive = require(script.Parent.TrainingOverdriveConfig),
	CashTsunami = require(script.Parent.CashTsunamiConfig)
} do
	local clone = table.clone(v)

	for k2, v2 in AbuseEventConfig.getEvent(k) do
		clone[k2] = v2
	end

	clones[k] = clone
end

function VisualConfig.getEvent(p)
	return clones[p]
end

VisualConfig.getWaveLaunchOffsets = AbuseEventConfig.getWaveLaunchOffsets
return VisualConfig