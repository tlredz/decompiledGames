local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local AstronomicalShovelGeometry = require(Shared.AstronomicalShovelGeometry)
local AstronomicalProfiles = require(script.Parent.AstronomicalProfiles)
local HeldTools = require(script.Parent.HeldTools)
local clone = table.clone(AstronomicalProfiles.Starlight)
clone.RateScale = 0.25
clone.Companions = {}
local ShovelAura = {}

for _, companion in AstronomicalProfiles.Starlight.Companions do
	table.insert(clone.Companions, table.clone(companion))
end

ShovelAura.Profiles = { Astronomical = clone }
ShovelAura.Options = {
	Radius = AstronomicalShovelGeometry.AuraRadius,
	Offset = AstronomicalShovelGeometry.CoreOffset
}

function ShovelAura.start()
	HeldTools.start("AstronomicalShovel", "ShovelId", ShovelAura.Profiles, nil, ShovelAura.Options)
end

return ShovelAura