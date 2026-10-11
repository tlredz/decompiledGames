local HeldTools = require(script.Parent.Parent.DiscoveryVFX.HeldTools)
local EffectStyles = require(script.Parent.EffectStyles)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ArtifactCatalog = require(ReplicatedStorage.Shared.ArtifactCatalog)
return {
	start = function(_)
		HeldTools.start("ArtifactTool", "ArtifactId", EffectStyles, ArtifactCatalog.Types)
	end
}