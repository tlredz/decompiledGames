local DiscoveryVFX = require(script.Parent.Parent.DiscoveryVFX)
local EffectStyles = require(script.Parent.EffectStyles)
local Aura = {}

function Aura.attach(_, p, _, p2)
	local parent = p.Parent
	local v = assert(EffectStyles[parent:GetAttribute("ArtifactId")], "Missing valuable VFX profile")
	return DiscoveryVFX.attach(parent, p, v, p2)
end

function Aura.burst(p, p2, p3)
	return DiscoveryVFX.burst(assert(EffectStyles[p2]), p, p3)
end

return Aura