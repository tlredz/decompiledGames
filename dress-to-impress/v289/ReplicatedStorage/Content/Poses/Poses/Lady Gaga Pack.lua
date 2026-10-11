local parentModule = require(script.Parent)
return {
	parentModule.new({
		Name = "Abracadabra",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://76397360919751",
		Metadata = { PosePack = "Lady Gaga Pose Pack" }
	}),
	parentModule.new({
		Name = "Paws Up",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://105355989413149",
		Metadata = { PosePack = "Lady Gaga Pose Pack" }
	}),
	parentModule.new({
		Name = "Venus",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://71738145389980",
		Metadata = { PosePack = "Lady Gaga Pose Pack" }
	}),
	parentModule.new({
		Name = "Poker Face",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://134336598740625",
		Metadata = { PosePack = "Lady Gaga Pose Pack" }
	}),
	parentModule.new({
		Name = "Feel The Beat",
		Type = parentModule.Type.Duo,
		Animations = {
			ManMan = { "rbxassetid://93656460055864", "rbxassetid://102274721797568" },
			WomanWoman = { "rbxassetid://77810656083183", "rbxassetid://111636825244647" },
			ManWoman = { "rbxassetid://93656460055864", "rbxassetid://111636825244647" },
			WomanMan = { "rbxassetid://77810656083183", "rbxassetid://94451158671278" }
		},
		Metadata = { PosePack = "Lady Gaga Pose Pack" }
	}),
	parentModule.new({
		Name = "Off With Her Head",
		Type = parentModule.Type.Duo,
		Animations = {
			ManMan = { "rbxassetid://136278635592188", "rbxassetid://130876462519400" },
			WomanWoman = { "rbxassetid://113365114013824", "rbxassetid://129977501868524" },
			ManWoman = { "rbxassetid://94794919581626", "rbxassetid://108303975689794" },
			WomanMan = { "rbxassetid://123764109048735", "rbxassetid://126176729719625" }
		},
		Metadata = { PosePack = "Lady Gaga Pose Pack" }
	})
}