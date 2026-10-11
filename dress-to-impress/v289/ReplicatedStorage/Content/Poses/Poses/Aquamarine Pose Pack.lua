local parentModule = require(script.Parent)
return {
	parentModule.new({
		Index = 301,
		Name = "Saltwater (WITH VFX)",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://135831631470167",
		Metadata = { PosePack = "Aquamarine Pose Pack", VFX = "Saltwater" }
	}),
	parentModule.new({
		Index = 302,
		Name = "Seabloom (WITH VFX)",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://107526927330236",
		Metadata = { PosePack = "Aquamarine Pose Pack", VFX = "WaterPose" }
	})
}