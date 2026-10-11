local parentModule = require(script.Parent)
local Events = {
	parentModule.new({
		Name = "Flowers",
		Render = { "rbxassetid://130077184106925" },
		Metadata = {}
	}),
	parentModule.new({
		Name = "Snowballs",
		Render = { "rbxassetid://72394891227293" },
		Metadata = {}
	}),
	parentModule.new({
		Name = "Snowman",
		Render = { "rbxassetid://104524823859500" },
		Metadata = { Cooldown = 5 }
	}),
	parentModule.new({
		Name = "Presents",
		Render = { "rbxassetid://121482646217099" },
		Metadata = { Layout = 1 }
	}),
	parentModule.new({
		Name = "Bats",
		Render = { "rbxassetid://95154819623766" },
		Metadata = { Layout = 1 }
	}),
	parentModule.new({
		Name = "Lantern",
		Render = { "rbxassetid://113345142395653" },
		Metadata = { Layout = 2 }
	}),
	parentModule.new({
		Name = "Shock",
		Render = { "rbxassetid://111178110209882" },
		Metadata = { Layout = 3 }
	}),
	parentModule.new({
		Name = "Roses",
		Render = { "rbxassetid://118751326460206" },
		Metadata = { Layout = 4 }
	}),
	parentModule.new({
		Name = "Hearts",
		Render = { "rbxassetid://84913024412747" },
		Metadata = { Layout = 5 }
	}),
	parentModule.new({
		Name = "Spotlight",
		Render = { "rbxassetid://113481438813209" },
		Metadata = { Layout = 6 }
	}),
	parentModule.new({
		Name = "Explode",
		Render = { "rbxassetid://127867405624829" },
		Metadata = { Layout = 7 }
	}),
	parentModule.new({
		Name = "Tomatoes",
		Render = { "rbxassetid://133823325356269" },
		Metadata = { Layout = 8 }
	}),
	parentModule.new({
		Name = "Poop",
		Render = { "rbxassetid://87826002399346" },
		Metadata = { Layout = 9 }
	})
}

for _, v in Events do
	v.Type = parentModule.Type.Effect
end

return Events