local parentModule = require(script.Parent)
return {
	parentModule.new({
		Index = 255,
		Name = "Strategy",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://123628865321496",
		Metadata = { PosePack = "Ice Skating Pose Pack" }
	}),
	parentModule.new({
		Index = 256,
		Name = "Icy",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://114350799504280",
		Metadata = { PosePack = "Ice Skating Pose Pack" }
	}),
	parentModule.new({
		Index = 257,
		Name = "Star",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://138737821880691",
		Metadata = { PosePack = "Ice Skating Pose Pack" }
	}),
	parentModule.new({
		Index = 258,
		Name = "Tens",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://117275022215060",
		Metadata = { PosePack = "Ice Skating Pose Pack" }
	})
}