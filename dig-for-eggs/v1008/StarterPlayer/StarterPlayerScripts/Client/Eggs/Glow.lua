local DiscoveryVFX = require(script.Parent.Parent.DiscoveryVFX)
local EggProfiles = require(script.Parent.Parent.DiscoveryVFX.EggProfiles)
local Glow = {}

function Glow.attach(instance, p, p2)
	return DiscoveryVFX.attach(instance, instance.PrimaryPart, assert(EggProfiles[p]), p2)
end

function Glow.burst(p, p2, p3)
	return DiscoveryVFX.burst(assert(EggProfiles[p2]), p, p3)
end

return Glow