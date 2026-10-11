local parentModule = require(script.Parent)
return {
	parentModule.new({
		Name = "Stars",
		Icon = "rbxassetid://104542105780015",
		Type = parentModule.Type.General,
		DisplayOnHUD = true,
		Metadata = { ShowInWinnersRewards = true }
	}),
	parentModule.new({
		Name = "Money",
		Icon = "rbxassetid://72018334554051",
		Type = parentModule.Type.Currency,
		DisplayOnHUD = true,
		Metadata = { ShowInWinnersRewards = true, LayoutOrder = 3 }
	}),
	parentModule.new({
		Name = "Seashells",
		Type = parentModule.Type.Currency,
		DisplayOnHUD = false,
		Icon = "rbxassetid://110951455112699",
		Metadata = {}
	}),
	parentModule.new({
		Name = "Candy",
		Type = parentModule.Type.Currency,
		DisplayOnHUD = false,
		Icon = "rbxassetid://71867392550656",
		Metadata = {}
	}),
	parentModule.new({
		Name = "Snowflakes",
		Type = parentModule.Type.Currency,
		DisplayOnHUD = false,
		Icon = "rbxassetid://77256636084940",
		Metadata = {}
	}),
	parentModule.new({
		Name = "CandyHearts",
		Type = parentModule.Type.Currency,
		DisplayOnHUD = false,
		Icon = "rbxassetid://127165290037016",
		Metadata = {}
	}),
	parentModule.new({
		Name = "Taiyaki",
		Type = parentModule.Type.Currency,
		DisplayOnHUD = false,
		Icon = "rbxassetid://103313513049831",
		Metadata = {}
	}),
	parentModule.new({
		Name = "Flowers",
		Type = parentModule.Type.Currency,
		DisplayOnHUD = true,
		Icon = "rbxassetid://95805850427479",
		Metadata = {}
	}),
	parentModule.new({
		Name = "ThemeProps",
		Icon = "rbxassetid://83750171616026",
		Type = parentModule.Type.General,
		DisplayOnHUD = false,
		Metadata = {}
	}),
	parentModule.new({
		Name = "Wins",
		Icon = "rbxassetid://16918618371",
		Type = parentModule.Type.General,
		DisplayOnHUD = false,
		Metadata = {}
	})
}