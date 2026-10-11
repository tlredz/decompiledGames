local parentModule = require(script.Parent)
return {
	parentModule.new({
		Index = 237,
		Name = "Sprinkler",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://139020130792337",
		Metadata = { PosePack = "Dance Pose Pack" }
	}),
	parentModule.new({
		Index = 238,
		Name = "Worm",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://107647457285998",
		Metadata = { PosePack = "Dance Pose Pack" }
	}),
	parentModule.new({
		Index = 239,
		Name = "Duck Walk",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://74461651807734",
		Metadata = { PosePack = "Dance Pose Pack" }
	})
}