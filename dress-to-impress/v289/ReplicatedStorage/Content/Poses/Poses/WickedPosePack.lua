local parentModule = require(script.Parent)
return {
	parentModule.new({
		Name = "Head Wave",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://79693811724786",
		Metadata = { PosePack = "Wicked Pose Pack" }
	}),
	parentModule.new({
		Name = "Elphaba Fly",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://87136612874329",
		Metadata = { PosePack = "Wicked Pose Pack" }
	}),
	parentModule.new({
		Name = "Glinda Roll",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://78113411102906",
		Metadata = { PosePack = "Wicked Pose Pack" }
	}),
	parentModule.new({
		Name = "Toss Toss",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://77834139760153",
		Metadata = { PosePack = "Wicked Pose Pack" }
	}),
	parentModule.new({
		Name = "What Is This Feeling?",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://123300824393584",
		Metadata = { PosePack = "Wicked Pose Pack", VFX = "WhatIsThisFeelingBook" }
	}),
	parentModule.new({
		Name = "What Is This Feeling? (No Book)",
		Type = parentModule.Type.Solo,
		Animation = "rbxassetid://93420090581785",
		Metadata = { PosePack = "Wicked Pose Pack" }
	}),
	parentModule.new({
		Name = "So Wicked",
		Type = parentModule.Type.Duo,
		Animations = {
			ManMan = { "rbxassetid://98739823187941", "rbxassetid://78970115009998" },
			WomanWoman = { "rbxassetid://82585831861978", "rbxassetid://78065799628991" },
			ManWoman = { "rbxassetid://116588327976839", "rbxassetid://75258534708830" },
			WomanMan = { "rbxassetid://84122274129122", "rbxassetid://96595899208509" }
		},
		Metadata = { PosePack = "Wicked Pose Pack" }
	}),
	parentModule.new({
		Name = "For Good",
		Type = parentModule.Type.Duo,
		Animations = {
			ManMan = { "rbxassetid://82901467793413", "rbxassetid://110015532978070" },
			WomanWoman = { "rbxassetid://97230773590647", "rbxassetid://75004120244353" },
			ManWoman = { "rbxassetid://80997404066392", "rbxassetid://102889897503095" }
		},
		Metadata = { PosePack = "Wicked Pose Pack" }
	}),
	parentModule.new({
		Name = "Ozdust",
		Type = parentModule.Type.Duo,
		Animations = {
			WomanWoman = { "rbxassetid://124538811199182", "rbxassetid://110258098433342" }
		},
		Metadata = {
			PosePack = "Wicked Pose Pack",
			NoMovement = true,
			GenderLimit = { "WomanWoman" },
			Distance = -3.89
		}
	})
}