local v = {
	Green = table.freeze({
		Gradient = ColorSequence.new(Color3.fromRGB(255, 255, 0), Color3.fromRGB(0, 255, 9)),
		Outline = Color3.fromRGB(0, 75, 14),
		Text = Color3.new(1, 1, 1),
		TextOutline = Color3.fromRGB(0, 75, 14),
		Shadow = Color3.fromRGB(0, 40, 8),
		Focus = Color3.fromRGB(239, 255, 173)
	}),
	Blue = table.freeze({
		Gradient = ColorSequence.new(Color3.fromRGB(0, 238, 255), Color3.fromRGB(0, 89, 255)),
		Outline = Color3.fromRGB(0, 55, 71),
		Text = Color3.new(1, 1, 1),
		TextOutline = Color3.fromRGB(0, 32, 71),
		Shadow = Color3.fromRGB(0, 24, 54),
		Focus = Color3.fromRGB(189, 249, 255)
	}),
	Navy = table.freeze({
		Gradient = ColorSequence.new(Color3.fromRGB(46, 118, 214), Color3.fromRGB(12, 46, 91)),
		Outline = Color3.fromRGB(4, 16, 40),
		Text = Color3.new(1, 1, 1),
		TextOutline = Color3.fromRGB(3, 7, 15),
		Shadow = Color3.fromRGB(2, 10, 26),
		Focus = Color3.fromRGB(189, 224, 255)
	}),
	Brown = table.freeze({
		Gradient = ColorSequence.new(Color3.fromRGB(173, 105, 55), Color3.fromRGB(91, 47, 27)),
		Outline = Color3.fromRGB(48, 22, 10),
		Text = Color3.new(1, 1, 1),
		TextOutline = Color3.fromRGB(45, 20, 9),
		Shadow = Color3.fromRGB(35, 15, 7),
		Focus = Color3.fromRGB(255, 222, 176)
	}),
	Purple = table.freeze({
		Gradient = ColorSequence.new(Color3.fromRGB(210, 91, 255), Color3.fromRGB(105, 38, 214)),
		Outline = Color3.fromRGB(57, 14, 92),
		Text = Color3.new(1, 1, 1),
		TextOutline = Color3.fromRGB(48, 9, 77),
		Shadow = Color3.fromRGB(37, 7, 67),
		Focus = Color3.fromRGB(235, 194, 255)
	}),
	Gold = table.freeze({
		Gradient = ColorSequence.new(Color3.fromRGB(255, 225, 0), Color3.fromRGB(255, 119, 0)),
		Outline = Color3.fromRGB(71, 33, 0),
		Text = Color3.new(1, 1, 1),
		TextOutline = Color3.fromRGB(58, 30, 0),
		Shadow = Color3.fromRGB(68, 29, 0),
		Focus = Color3.fromRGB(255, 243, 166)
	}),
	Red = table.freeze({
		Gradient = ColorSequence.new(Color3.fromRGB(255, 0, 55), Color3.fromRGB(255, 0, 0)),
		Outline = Color3.fromRGB(26, 0, 0),
		Text = Color3.new(1, 1, 1),
		TextOutline = Color3.fromRGB(58, 30, 0),
		Shadow = Color3.fromRGB(75, 0, 6),
		Focus = Color3.fromRGB(255, 203, 203)
	}),
	Neutral = table.freeze({
		Gradient = ColorSequence.new(Color3.fromRGB(239, 244, 247), Color3.fromRGB(133, 158, 176)),
		Outline = Color3.fromRGB(27, 42, 53),
		Text = Color3.new(1, 1, 1),
		TextOutline = Color3.fromRGB(27, 42, 53),
		Shadow = Color3.fromRGB(20, 31, 40),
		Focus = Color3.fromRGB(255, 255, 255)
	})
}
local v2 = {
	Primary = table.freeze({
		Tone = "Green",
		Shape = "Wide",
		DefaultText = "BUTTON",
		AspectRatio = 3.5,
		CornerRadius = 0.06,
		UsesCloseArtwork = false
	}),
	Secondary = table.freeze({
		Tone = "Blue",
		Shape = "Wide",
		DefaultText = "BUTTON",
		AspectRatio = 3.5,
		CornerRadius = 0.06,
		UsesCloseArtwork = false
	}),
	Purchase = table.freeze({
		Tone = "Green",
		Shape = "Compact",
		DefaultText = "342",
		AspectRatio = 4.5,
		CornerRadius = 0.06,
		UsesCloseArtwork = false
	}),
	Danger = table.freeze({
		Tone = "Red",
		Shape = "Wide",
		DefaultText = "DELETE",
		AspectRatio = 3.5,
		CornerRadius = 0.06,
		UsesCloseArtwork = false
	}),
	Close = table.freeze({
		Tone = "Red",
		Shape = "Square",
		DefaultText = "X",
		AspectRatio = 1,
		CornerRadius = 0.06,
		UsesCloseArtwork = true
	}),
	Icon = table.freeze({
		Tone = "Blue",
		Shape = "Square",
		DefaultText = "",
		AspectRatio = 1,
		CornerRadius = 0.1,
		UsesCloseArtwork = false
	})
}
local v3 = {
	Assets = table.freeze({
		ButtonStud = "rbxassetid://97999050874370",
		VipButtonStud = "rbxassetid://94400020850556",
		CloseStud = "rbxassetid://115221535901067",
		CloseMask = "rbxassetid://129900420751983",
		CardStud = "rbxassetid://84884448233715",
		CoinCardStud = "rbxassetid://82097096695490",
		VipCardStud = "rbxassetid://95056149368918",
		MenuHeaderInnerShadow = "rbxassetid://73482565052392",
		MenuHeaderStud = "rbxassetid://85682796055736",
		MenuHeaderMask = "rbxassetid://139092328523207",
		MenuHeaderEffect = "rbxassetid://127126505537636",
		MenuHeaderIcon = "rbxassetid://107806244462160",
		TowerHeightIcon = "rbxassetid://95009382526591",
		MineRefill = "rbxassetid://111617284405028",
		Robux = "rbxassetid://76350144235915",
		Shine = "rbxassetid://99784044346130",
		SampleIcon = "rbxassetid://91005300114960",
		VipIcon = "rbxassetid://110994874689541"
	}),
	Fonts = table.freeze({
		Bold = Font.new("rbxassetid://12187365977", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		SemiBold = Font.new("rbxassetid://12187365977", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
	}),
	Studs = table.freeze({
		Pitch = 18,
		ButtonTileSize = UDim2.fromOffset(252, 54),
		CardTileSize = UDim2.fromOffset(216, 216),
		CloseTileSize = UDim2.fromOffset(72, 72)
	}),
	Button = table.freeze({
		BorderThickness = 0.06,
		HighlightThickness = 0.04,
		HighlightTransparency = 0.4,
		TextStrokeThickness = 0.0882353,
		StudTransparency = 0.46,
		CloseStudTransparency = 0.27,
		ContentHeight = 0.7,
		DefaultSize = UDim2.fromScale(0.28, 0.08),
		DefaultSquareSize = UDim2.fromScale(0.08, 0.08)
	}),
	Panel = table.freeze({
		BorderThickness = 0.03,
		HighlightThickness = 0.02,
		HighlightTransparency = 0.5,
		StudTransparency = 0.55,
		CornerRadius = 0.08,
		ContentPadding = 0.05,
		TextStrokeThickness = 0.07
	}),
	Menu = table.freeze({
		Size = UDim2.fromScale(0.5546875, 0.601482868),
		AspectRatio = 1.640986,
		Compact = table.freeze({
			Size = UDim2.fromScale(0.4563281618, 0.601482868),
			AspectRatio = 1.35
		}),
		CornerRadius = 0.00616333,
		OuterStrokeThickness = 0.0154083,
		OuterStrokeTransparency = 0.17,
		InnerStrokeThickness = 0.00616333,
		HeaderHeight = 0.181818,
		HeaderCornerRadius = 0.0338983,
		HeaderStrokeThickness = 0.0254237,
		HeaderTitleStrokeThickness = 0.078638,
		BodyInsetThickness = 0.00564972
	}),
	Motion = table.freeze({
		Quick = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		Settle = TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		NormalScale = 1,
		HoverScale = 1.035,
		PressedScale = 0.94,
		FocusScale = 1.035
	}),
	Tones = table.freeze(v),
	Recipes = table.freeze(v2),
	getRecipe = function(value: string?)
		return v2[value or "Primary"] or v2.Primary
	end,
	getTone = function(value: string?)
		return v[value or "Green"] or v.Green
	end
}
return table.freeze(v3)