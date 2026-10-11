local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local parentModule = require(script.Parent)
local RobuxSets = require(Content.RobuxSets)
local Sets = require(Content.Sets)
local clothingTypes = parentModule.ClothingTypes
local Clothing = {
	parentModule.new({
		Name = "Summer: Diar Long Sleeve",
		Render = { "rbxassetid://95062170553153", "rbxassetid://95062170553153" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "VerDress2",
		Render = { "rbxassetid://95062170553153", "rbxassetid://95062170553153" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Cardigan",
		Render = { "rbxassetid://95062170553153", "rbxassetid://95062170553153" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Summer: Golden Choker",
		Render = { "rbxassetid://95062170553153", "rbxassetid://95062170553153" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Seashell Crown",
		Render = { "rbxassetid://118511777799089", "rbxassetid://81238109184627" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Siren Tail",
		Render = { "rbxassetid://113907589777668", "rbxassetid://136503967213608" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Skirts, clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Scarlett Fierce Hair",
		Render = { "rbxassetid://96995977594494", "rbxassetid://133890679721702" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories },
			SubType = parentModule.Type.Hair
		}
	}),
	parentModule.new({
		Name = "Scarlett Fierce Skirt",
		Render = { "rbxassetid://113638792696313", "rbxassetid://107019583216632" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Scarlett Fierce Boots",
		Render = { "rbxassetid://117551228223825", "rbxassetid://71655396180768" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Scarlett Fierce Top",
		Render = { "rbxassetid://79408390358859", "rbxassetid://126048716382241" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "DTI x Twitch Wings",
		Aliases = { "Cyberpunk Wings" },
		Render = { "rbxassetid://80798165066765", "rbxassetid://135763461692449" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Moongazer Crown",
		Render = { "rbxassetid://135225559338269", "rbxassetid://125040757580128" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.MoongazerSet.GamepassId,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Moongazer Skirt",
		Render = { "rbxassetid://87654273126260", "rbxassetid://113157535410107" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.MoongazerSet.GamepassId,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Moongazer Sleeves",
		Render = { "rbxassetid://80548971290190", "rbxassetid://134403245575771" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.MoongazerSet.GamepassId,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Moongazer Top",
		Render = { "rbxassetid://137927352109500", "rbxassetid://114151976579597" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.MoongazerSet.GamepassId,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Rich Girl Jacket",
		Render = { "rbxassetid://71530578552446", "rbxassetid://119042583067033" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.RichGirlSet.GamepassId,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Rich Girl Boots",
		Render = { "rbxassetid://133129692989494", "rbxassetid://73285396259911" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.RichGirlSet.GamepassId,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Rich Girl Bag",
		Render = { "rbxassetid://138471523949861", "rbxassetid://104369037386589" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.RichGirlSet.GamepassId,
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "Denim Set Top",
		Render = { "rbxassetid://103773308352603", "rbxassetid://135390183904233" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.DenimSet.GamepassId,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Denim Set Pants",
		Render = { "rbxassetid://119929049272812", "rbxassetid://72506290246652" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.DenimSet.GamepassId,
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "Denim Set Boots",
		Render = { "rbxassetid://86381498530425", "rbxassetid://119260153664816" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.DenimSet.GamepassId,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Denim Bag",
		Render = { "rbxassetid://88835146177442", "rbxassetid://112490494597490" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.DenimSet.GamepassId,
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "French Luxury Bag",
		Render = { "rbxassetid://123500232002281", "rbxassetid://103287483817346" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.FrenchLuxuryBag.GamepassId,
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "French Luxury Beret",
		Render = { "rbxassetid://80852108463745", "rbxassetid://90910917756002" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.FrenchLuxuryBag.GamepassId,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "French Luxury Corset",
		Render = { "rbxassetid://124952557969220", "rbxassetid://108091774074327" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.FrenchLuxuryBag.GamepassId,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "French Luxury Jacket",
		Render = { "rbxassetid://110164916801538", "rbxassetid://116496546897684" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.FrenchLuxuryBag.GamepassId,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "French Luxury Heels",
		Render = { "rbxassetid://133219941881491", "rbxassetid://87377023643817" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.FrenchLuxuryBag.GamepassId,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Futuristic Suit",
		Render = { "rbxassetid://89305119017237", "rbxassetid://108568085963757" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.FuturisticSuit.GamepassId,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "QueenOfHeartsTop",
		Aliases = { "Queen Of Hearts Top" },
		Render = { "rbxassetid://116048790491206", "rbxassetid://115907637720404" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.QueenOfHearts.GamepassId,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "QueenOfHeartsPants",
		Aliases = { "Queen Of Hearts Pants" },
		Render = { "rbxassetid://128985500479253", "rbxassetid://76204202808961" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.QueenOfHearts.GamepassId,
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "QueenOfHeartsJacket",
		Aliases = { "Queen Of Hearts Jacket" },
		Render = { "rbxassetid://111740393528643", "rbxassetid://77925819712350" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.QueenOfHearts.GamepassId,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "QueenOfHeartsShoes",
		Aliases = { "Queen Of Hearts Shoes" },
		Render = { "rbxassetid://80513935418269", "rbxassetid://122537870476535" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.QueenOfHearts.GamepassId,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "QueenOfHeartsAccessory",
		Aliases = { "Queen Of Hearts Accessory" },
		Render = { "rbxassetid://127844152034277", "rbxassetid://125111760711040" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.QueenOfHearts.GamepassId,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Sweet Berry Chocolate Box",
		Render = { "rbxassetid://113784353924116", "rbxassetid://88062909945330" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.SweetBerrySet.GamepassId,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Sweet Berry Dress",
		Render = { "rbxassetid://125368511456872", "rbxassetid://133516432947204" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.SweetBerrySet.GamepassId,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Sweet Berry Heels",
		Render = { "rbxassetid://100103591650772", "rbxassetid://126418246431578" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.SweetBerrySet.GamepassId,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Sweet Berry Sundae",
		Render = { "rbxassetid://92828535227084", "rbxassetid://78111933263705" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.SweetBerrySet.GamepassId,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Sweet Berry Bag",
		Render = { "rbxassetid://117942072421055", "rbxassetid://75937149476332" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.SweetBerrySet.GamepassId,
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "Haunting Beauty Dress",
		Render = { "rbxassetid://77289856327597", "rbxassetid://140618688932168" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.HauntingBeauty.GamepassId,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Haunting Beauty Headpiece",
		Render = { "rbxassetid://106799183355742", "rbxassetid://87622988551932" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.HauntingBeauty.GamepassId,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Haunting Beauty Neckpiece",
		Render = { "rbxassetid://86634788358381", "rbxassetid://93676569468352" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.HauntingBeauty.GamepassId,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Haunting Beauty Shoes",
		Render = { "rbxassetid://130420271230656", "rbxassetid://78168855545230" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.HauntingBeauty.GamepassId,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Haunting Beauty Sleeves",
		Render = { "rbxassetid://118374287252471", "rbxassetid://123092807725894" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.HauntingBeauty.GamepassId,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Haunting Beauty - Hair",
		Aliases = { "Haunting Beauty Hair" },
		Render = { "rbxassetid://140729263245563", "rbxassetid://82378034765310" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.HauntingBeauty.GamepassId,
			ClothingType = { clothingTypes.HatsHeadAccessories },
			SubType = parentModule.Type.Hair
		}
	}),
	parentModule.new({
		Name = "Runway Queen Bag",
		Render = { "rbxassetid://135652169099511", "rbxassetid://111841485394914" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			RankedItem = 3000,
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "Trend-Setter Skirt",
		Render = { "rbxassetid://76335915854301", "rbxassetid://100567364994454" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			RankedItem = 6000,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Runway Diva Crown",
		Render = { "rbxassetid://101979891199562", "rbxassetid://71919494474948" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			RankedItem = 15000,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Top Model Silk Robe",
		Render = { "rbxassetid://90181161022489", "rbxassetid://140316059874561" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			RankedItem = 25000,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Supernova Crown",
		Render = { "rbxassetid://110282094668902", "rbxassetid://88485837846403" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			RankedItem = 100000,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Fashion Maven Nails",
		Render = { "rbxassetid://105626601323435", "rbxassetid://91252753576262" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			RankedItem = 1500,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Kylie Dress",
		Aliases = { "Showdown Dress" },
		Render = { "rbxassetid://73000553912492", "rbxassetid://107433341770757" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Kylie Gloves",
		Aliases = { "Showdown Gloves" },
		Render = { "rbxassetid://74191012916997", "rbxassetid://71482569942016" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Kylie Head Piece",
		Aliases = { "Showdown Headpiece" },
		Render = { "rbxassetid://121604493847523", "rbxassetid://118997201143423" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Cupid Top",
		Render = { "rbxassetid://135820519027808", "rbxassetid://94660225528331" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Cupid Skirt",
		Render = { "rbxassetid://78491036632184", "rbxassetid://110436389862202" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Shield",
		Render = { "rbxassetid://118502572207651", "rbxassetid://96537275569741" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Caged Crow",
		Render = { "rbxassetid://115987485084320", "rbxassetid://80383543845871" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Chiton",
		Render = { "rbxassetid://86672671359078", "rbxassetid://133932531768599" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories, clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Lana Freedom Dress",
		Render = { "rbxassetid://112342616361300", "rbxassetid://74731247756678" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Magic Girl Skirt",
		Render = { "rbxassetid://123426184699166", "rbxassetid://116245854828109" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 2500,
			Set = Sets["Myra: The Magical Girl"],
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Magic Girl Shoes",
		Render = { "rbxassetid://114586217926360", "rbxassetid://82125933107162" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 2500,
			Set = Sets["Myra: The Magical Girl"],
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Magic Girl Puff Sleeves",
		Render = { "rbxassetid://95569376816217", "rbxassetid://77718730992513" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 700,
			Set = Sets["Myra: The Magical Girl"],
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Magic Girl Choker",
		Render = { "rbxassetid://88776699410388", "rbxassetid://91893929428197" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 600,
			Set = Sets["Myra: The Magical Girl"],
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Magic Girl Gloves",
		Render = { "rbxassetid://85499695537597", "rbxassetid://79685220660194" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1000,
			Set = Sets["Myra: The Magical Girl"],
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Magic Girl Corset",
		Render = { "rbxassetid://131066506394702", "rbxassetid://86020404485253" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 2500,
			Set = Sets["Myra: The Magical Girl"],
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Magic Girl Hair",
		Render = { "rbxassetid://101032168044271", "rbxassetid://118431964180897" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 3000,
			Set = Sets["Myra: The Magical Girl"],
			ClothingType = { clothingTypes.HatsHeadAccessories },
			SubType = parentModule.Type.Hair
		}
	}),
	parentModule.new({
		Name = "Sparkling Dress",
		Render = { "rbxassetid://135244698259180", "rbxassetid://95399736667368" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 4500,
			ClothingType = { clothingTypes.Dresses },
			Offsale = DateTime.fromUniversalTime(2026, 1, 3, 16, 0, 0).UnixTimestamp,
			WeeklyRotation = true
		}
	}),
	parentModule.new({
		Name = "Sparkling Necklace",
		Render = { "rbxassetid://117853345175014", "rbxassetid://122860379820272" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 500,
			ClothingType = { clothingTypes.OtherAccessories },
			Offsale = DateTime.fromUniversalTime(2026, 1, 3, 16, 0, 0).UnixTimestamp,
			WeeklyRotation = true
		}
	}),
	parentModule.new({
		Name = "Sparkling Sleeve",
		Render = { "rbxassetid://127311335382665", "rbxassetid://120790990497719" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1000,
			ClothingType = { clothingTypes.OtherAccessories },
			Offsale = DateTime.fromUniversalTime(2026, 1, 3, 16, 0, 0).UnixTimestamp,
			WeeklyRotation = true
		}
	}),
	parentModule.new({
		Name = "Sparkling Heels",
		Render = { "rbxassetid://133310276668547", "rbxassetid://98205948108044" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 2500,
			ClothingType = { clothingTypes.Shoes },
			Offsale = DateTime.fromUniversalTime(2026, 1, 3, 16, 0, 0).UnixTimestamp,
			WeeklyRotation = true
		}
	}),
	parentModule.new({
		Name = "Kissy Lips Bodysuit",
		Render = { "rbxassetid://100351333254842", "rbxassetid://103331562553202" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 3000,
			LayoutOrder = 7,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Withered Rose Blindfold",
		Render = { "rbxassetid://119171947186895", "rbxassetid://72423077249788" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 900,
			LayoutOrder = 8,
			Set = Sets["Withered Rose Set"],
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Withered Rose Dress",
		Render = { "rbxassetid://135146107303227", "rbxassetid://91989940083693" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 2500,
			LayoutOrder = 8,
			Set = Sets["Withered Rose Set"],
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Withered Rose Necklace",
		Render = { "rbxassetid://79792625865663", "rbxassetid://136350865733148" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 800,
			LayoutOrder = 8,
			Set = Sets["Withered Rose Set"],
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Withered Rose Sleeves",
		Render = { "rbxassetid://102608109554835", "rbxassetid://79786842473095" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1000,
			LayoutOrder = 8,
			Set = Sets["Withered Rose Set"],
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Ripped Cropped Overshirt",
		Render = { "rbxassetid://73165216464833", "rbxassetid://137544095076920" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1500,
			LayoutOrder = 8,
			Set = Sets["Grunge Collection"],
			ClothingType = { clothingTypes.OtherAccessories, clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Ripped Knit Top",
		Render = { "rbxassetid://84269834897757", "rbxassetid://102796234944205" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1500,
			LayoutOrder = 8,
			Set = Sets["Grunge Collection"],
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Ripped Graphic Hoodie",
		Render = { "rbxassetid://114753944590881", "rbxassetid://132164349036500" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 3000,
			LayoutOrder = 8,
			Set = Sets["Grunge Collection"],
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Western Shirt",
		Render = { "rbxassetid://122586606018214", "rbxassetid://118348171451756" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1200,
			LayoutOrder = 8,
			Set = Sets["Wild West Set"],
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Western Belt",
		Render = { "rbxassetid://137617506480039", "rbxassetid://86444918728024" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1000,
			LayoutOrder = 8,
			Set = Sets["Wild West Set"],
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Western Gloves",
		Render = { "rbxassetid://87309393553785", "rbxassetid://86116892265985" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 700,
			LayoutOrder = 8,
			Set = Sets["Wild West Set"],
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Pistol",
		Render = { "rbxassetid://93210173463635", "rbxassetid://115503880893656" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 2500,
			LayoutOrder = 8,
			Set = Sets["Wild West Set"],
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Western Chaps",
		Render = { "rbxassetid://100871914562018", "rbxassetid://74674727748859" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1200,
			LayoutOrder = 8,
			Set = Sets["Wild West Set"],
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "Western Hat",
		Render = { "rbxassetid://105967184689392", "rbxassetid://94398530033446" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 800,
			LayoutOrder = 8,
			Set = Sets["Wild West Set"],
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Supernova Star Corset",
		Render = { "rbxassetid://129744756133067", "rbxassetid://96194278959793" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1500,
			Set = Sets["Supernova Star Set"],
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Supernova Star Skirt",
		Render = { "rbxassetid://115886125236741", "rbxassetid://114441493468969" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1500,
			Set = Sets["Supernova Star Set"],
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Witch Set: Corset",
		Render = { "rbxassetid://139930833452723", "rbxassetid://140718265147433" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1200,
			Set = Sets["Witch Set"],
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Witch Set: Sleeves",
		Render = { "rbxassetid://122172328179194", "rbxassetid://117744410231483" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 500,
			Set = Sets["Witch Set"],
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Witch Set: Skirt",
		Render = { "rbxassetid://91217319091995", "rbxassetid://87926492583503" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1000,
			Set = Sets["Witch Set"],
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Witch Set: Hat",
		Render = { "rbxassetid://140372701643053", "rbxassetid://137308182773063" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 900,
			Set = Sets["Witch Set"],
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Skull Thigh-High Boots",
		Render = { "rbxassetid://82189564864425", "rbxassetid://72880877386441" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1500,
			LayoutOrder = 4,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Acoustic Guitar",
		Render = { "rbxassetid://104350276883252", "rbxassetid://99623775958106" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1200,
			LayoutOrder = 4,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Teddy Bear",
		Render = { "rbxassetid://104543794948314", "rbxassetid://99740547412063" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 1500,
			LayoutOrder = 3,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Coquette Dress",
		Render = { "rbxassetid://125017284886061", "rbxassetid://95843788644696" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 900,
			LayoutOrder = 3,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Strawberry Dress",
		Render = { "rbxassetid://116947830637659", "rbxassetid://115575350247316" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 6000,
			LayoutOrder = 2,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Summer Ruffle Dress (& Skirt)",
		Aliases = { "Summer Ruffle Dress" },
		Render = { "rbxassetid://95842137914996", "rbxassetid://113542143189446" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 3000,
			LayoutOrder = 2,
			ClothingType = { clothingTypes.Dresses, clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Vintage Mini Dress",
		Render = { "rbxassetid://112541826761591", "rbxassetid://131330221698125" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 4000,
			Set = Sets["Vintage Mini Dress Set"],
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Vintage Mini Dress Choker",
		Render = { "rbxassetid://118301648514589", "rbxassetid://117147373041130" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 100,
			Set = Sets["Vintage Mini Dress Set"],
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Vintage Mini Dress Headband",
		Render = { "rbxassetid://124388959326929", "rbxassetid://92881572421699" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 200,
			Set = Sets["Vintage Mini Dress Set"],
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Huge Ruffle Skirt",
		Aliases = { "Huge Ruffle Dress" },
		Render = { "rbxassetid://117262729579894", "rbxassetid://126309365895425" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 3000,
			ClothingType = { clothingTypes.Dresses },
			LayoutOrder = 999
		}
	}),
	parentModule.new({
		Name = "Beige Dress",
		Render = { "rbxassetid://104467002380320", "rbxassetid://109379441473609" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 5000,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Tank Dress",
		Render = { "rbxassetid://101612253765235", "rbxassetid://114331018472881" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 3500,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Coquette T-Shirt",
		Render = { "rbxassetid://118451184892828", "rbxassetid://76553811524452" },
		Category = parentModule.Category.Currency,
		Metadata = {
			Price = 800,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "DTI x BRAT: 360 Dress",
		Aliases = { "Brat 360 Dress" },
		Render = { "rbxassetid://133740938698546", "rbxassetid://101560302022584" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Brat",
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "DTI x BRAT: Brat Boots",
		Aliases = { "Brat Boots" },
		Render = { "rbxassetid://116533824622579", "rbxassetid://75533353764466" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Brat",
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "DTI x BRAT: Brat Staps",
		Aliases = { "Brat Staps" },
		Render = { "rbxassetid://120041651920579", "rbxassetid://87147966921425" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Brat",
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "DTI x BRAT: Brat Tee",
		Aliases = { "Brat Tee" },
		Render = { "rbxassetid://102049523826652", "rbxassetid://130968502458193" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Brat",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "DTI x BRAT: Denim Rag Skirt",
		Aliases = { "Brat Rag Skirt" },
		Render = { "rbxassetid://114651920958752", "rbxassetid://99572211054519" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Brat",
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "DTI x BRAT: Fur Jacket",
		Aliases = { "Brat Fur Jacket" },
		Render = { "rbxassetid://85411391734454", "rbxassetid://84930752010946" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Brat",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "DTI x BRAT: Holes Shirt",
		Aliases = { "Brat Holes Shirt" },
		Render = { "rbxassetid://91360900727750", "rbxassetid://122272807232724" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Brat",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "DTI x BRAT: Holes Skirt",
		Aliases = { "Brat Holes Skirt" },
		Render = { "rbxassetid://112393643376592", "rbxassetid://128639840631361" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Brat",
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "DTI x BRAT: Jacket",
		Aliases = { "Brat Jacket" },
		Render = { "rbxassetid://72490532743736", "rbxassetid://76527157760956" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Brat",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "DTI x BRAT: Charli XCX Glasses",
		Aliases = { "Charli XCX Glasses" },
		Render = { "rbxassetid://102134423775434", "rbxassetid://100320055254338" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Brat",
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "BowAndArrow",
		Aliases = { "Bow And Arrow" },
		Render = { "rbxassetid://111556058156384", "rbxassetid://88235851090202" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "JackOfHeartsShoes",
		Aliases = { "Jack Of Hearts Shoes" },
		Render = { "rbxassetid://74016755638722", "rbxassetid://113771827432125" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "JackOfHeartsChoker",
		Aliases = { "Jack Of Hearts Choker" },
		Render = { "rbxassetid://80315603121131", "rbxassetid://139026956033800" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Harp",
		Render = { "rbxassetid://111010751179919", "rbxassetid://110459567703802" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "HeartHandsBag",
		Aliases = { "Heart Hands Bag" },
		Render = { "rbxassetid://123660889797876", "rbxassetid://106527029995403" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "JackOfHeartsPants",
		Aliases = { "Jack Of Hearts Pants" },
		Render = { "rbxassetid://113113892680016", "rbxassetid://112239353770159" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "JackOfHeartsTop",
		Aliases = { "Jack Of Hearts Top" },
		Render = { "rbxassetid://113990340414875", "rbxassetid://111849157490618" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "JackOfHeartsCane",
		Aliases = { "Jack Of Hearts Cane" },
		Render = { "rbxassetid://99902139402333", "rbxassetid://115818359970280" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "DionRibbonDress",
		Aliases = { "Ribbon Dress" },
		Render = { "rbxassetid://94778426981567", "rbxassetid://136624682335731" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Rose Dress",
		Render = { "rbxassetid://112629649701291", "rbxassetid://131566474436055" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "African Arm Jewelry",
		Render = { "rbxassetid://135279113147972", "rbxassetid://89700403323559" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "African Earrings",
		Render = { "rbxassetid://84010294820245", "rbxassetid://91624655191698" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			Free = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "African Necklace",
		Render = { "rbxassetid://101070015161953", "rbxassetid://85505353005329" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Ribbon Set - Corset Top",
		Render = { "rbxassetid://123851061101501", "rbxassetid://102674847006381" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "HeartHeels",
		Aliases = { "Heart Heels" },
		Render = { "rbxassetid://71358484839594", "rbxassetid://75429024041207" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			Free = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Ribbon Set - Arm Puffs",
		Aliases = { "Ribbon Arm Puffs" },
		Render = { "rbxassetid://130976175017654", "rbxassetid://100914407269383" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Ribbon Set - Skirt ",
		Aliases = { "Ribbon Skirt" },
		Render = { "rbxassetid://100163098080398", "rbxassetid://70831526047284" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Ribbon Set - Legs",
		Aliases = { "Ribbon Leg Wraps" },
		Render = { "rbxassetid://135992581385125", "rbxassetid://122506044222888" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Laced Allure Pants",
		Aliases = { "Laced Pants" },
		Render = { "rbxassetid://94149612865150", "rbxassetid://84707716599090" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "Laced Allure Jacket",
		Aliases = { "Laced Jacket" },
		Render = { "rbxassetid://78974390288361", "rbxassetid://115456587573245" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Laced Allure Top",
		Aliases = { "Laced Top" },
		Render = { "rbxassetid://93890918779954", "rbxassetid://115501872189518" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Bloomers",
		Render = { "rbxassetid://137321255917787", "rbxassetid://118093535206658" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			Free = true,
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "CagedHeartDress",
		Aliases = { "Caged Heart Dress" },
		Render = { "rbxassetid://113528749968129", "rbxassetid://71617630131914" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "RoseSetSleeves",
		Aliases = { "Rose Sleeves" },
		Render = { "rbxassetid://83903830993263", "rbxassetid://128072961594310" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "RoseSetCorset",
		Aliases = { "Rose Corset" },
		Render = { "rbxassetid://72126777453161", "rbxassetid://98718762999913" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "RoseSetNecklace",
		Aliases = { "Rose Necklace" },
		Render = { "rbxassetid://96056645035196", "rbxassetid://70686440642477" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Val2025", "Valentines26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Fairy Heart Skirt",
		Render = { "rbxassetid://78658592028468", "rbxassetid://78693078987662" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Val2025",
			Free = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "FemmeFataleJacket",
		Aliases = { "Femme Fatale Jacket" },
		Render = { "rbxassetid://119999913615145", "rbxassetid://122054645817995" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Val2025",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "V26 Satin Sleepwear Dress",
		Aliases = { "Satin Sleepwear Dress" },
		Render = { "rbxassetid://131964674892831", "rbxassetid://94806777858382" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Valentines26",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "V26 Satin Sleepwear Robe",
		Aliases = { "Satin Sleepwear Robe" },
		Render = { "rbxassetid://114732316300619", "rbxassetid://83196541145670" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Valentines26",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "V26 Satin Sleepwear Heels",
		Aliases = { "Satin Sleepwear Heels" },
		Render = { "rbxassetid://71964444250990", "rbxassetid://115314837223594" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Valentines26",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "V26 City Aviator Jacket",
		Aliases = { "City Aviator Jacket" },
		Render = { "rbxassetid://75536487177295", "rbxassetid://101470945687113" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Valentines26",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "V26 City Aviator Bag",
		Aliases = { "City Aviator Bag" },
		Render = { "rbxassetid://109975956470382", "rbxassetid://109645188719969" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Valentines26",
			Free = true,
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "V26BallerinaDress",
		Aliases = { "Off Duty Ballerina Dress" },
		Render = { "rbxassetid://95478585292861", "rbxassetid://111323231340711" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Valentines26",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "V26BallerinaShoes",
		Aliases = { "Off Duty Ballerina Shoes" },
		Render = { "rbxassetid://79464662789715", "rbxassetid://136939937068605" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Valentines26",
			Free = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Baguette",
		Aliases = { "Baguette" },
		Render = { "rbxassetid://82291105268119", "rbxassetid://84067266319943" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Valentines26",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Elegant Pearl Necklace",
		Aliases = { "Pearl Necklace", "SUBM15CY", "Submiscy" },
		Render = { "rbxassetid://109081777484170", "rbxassetid://17216644108" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Lashes",
		Aliases = { "Lashes", "SUBM15CY", "Submiscy" },
		Render = { "rbxassetid://17189618517", "rbxassetid://17216953410" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Juicy Pants Leah Ashe",
		Aliases = { "LA Pants", "LEAHASHE" },
		Render = { "rbxassetid://89083331794836", "rbxassetid://85416496179176" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "Juicy Top Leah Ashe",
		Aliases = { "LA Top", "LEAHASHE" },
		Render = { "rbxassetid://118527562519345", "rbxassetid://89123899963783" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "LH Boots",
		Aliases = { "LA Boots", "Leah Ashe Boots", "LABOOTS" },
		Render = { "rbxassetid://91324381703489", "rbxassetid://16583993790" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Lana Rae's Bow",
		Aliases = { "Lana Rae's Bow", "LANABOW" },
		Render = { "rbxassetid://105725431039993", "rbxassetid://16510173129" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Lana Rae's Leg Warmers",
		Aliases = { "Lana Rae's Leg Warmers" },
		Render = { "rbxassetid://75390560612796", "rbxassetid://16534587235" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Lana Rae's Shorts",
		Aliases = { "Lana Rae's Shorts" },
		Render = { "rbxassetid://85993041509748", "rbxassetid://16534055365" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "Lana Rae's Top",
		Aliases = { "Lana Rae's Top" },
		Render = { "rbxassetid://140240770030574", "rbxassetid://16534053706" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Miss Tekk's Bag",
		Aliases = { "Miss Tekk's Bag", "TEKKYOOZ" },
		Render = { "rbxassetid://104158377203686", "rbxassetid://16510153836" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "^^Bunny Slippers",
		Aliases = { "Bunny Slippers", "ASHLEYBUNNI" },
		Render = { "rbxassetid://17444485259", "rbxassetid://17444500107" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "^^CaseOh Kitty",
		Aliases = { "CaseOh Kitty", "KITTYUUHH", "CallMehHaley" },
		Render = { "rbxassetid://18740933257", "rbxassetid://18740964670" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "^^FashionDress",
		Aliases = { "Fashion Dress" },
		Render = { "rbxassetid://18708126187", "rbxassetid://18708182558" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "^^IBellaJacket",
		Aliases = { "IBella Jacket", "BELALASLAY" },
		Render = { "rbxassetid://18706296991", "rbxassetid://18706323820" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "^^Iconic Dress",
		Aliases = { "Iconic Dress", "Classic Event", "Classic Dress", "REWARD4CLASS1C" },
		Render = { "rbxassetid://17585216683", "rbxassetid://17585219755" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "^^KreekKraftHat",
		Aliases = { "Kreek Hat", "Kreek Kraft" },
		Render = { "rbxassetid://18706898339", "rbxassetid://18706912977" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "^^Mermaid Tail",
		Aliases = { "Mermaid Tail", "M3RM4ID" },
		Render = { "rbxassetid://112525082722986", "rbxassetid://85843533004083" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "^^Mermaid Top",
		Aliases = { "Mermaid Top", "M3RM4ID" },
		Render = { "rbxassetid://138430063425360", "rbxassetid://90093589484502" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "^^Nicholas Jacket",
		Aliases = { "Nicholas Jacket", "ITSJUSTNICHOLAS" },
		Render = { "rbxassetid://18187655972", "rbxassetid://18187666429" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "^^Owen Thai Crown",
		Aliases = { "Owen's Crown", "M0T0PRINCESSWAV" },
		Render = { "rbxassetid://18690254323", "rbxassetid://18690259510" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "^^Queen Mermaid Arms",
		Aliases = { "Mermaid Queen Arms", "THEGAMES" },
		Render = { "rbxassetid://18652828886", "rbxassetid://18652805130" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "^^Queen Mermaid Tail",
		Aliases = { "Mermaid Queen Tail", "THEGAMES" },
		Render = { "rbxassetid://18652816540", "rbxassetid://18652800547" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "^^Riko's Babydoll Dress",
		Aliases = { "Babydoll Dress", "CHOOPIE10K" },
		Render = { "rbxassetid://18158190203", "rbxassetid://18158132215" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "^^Riko's Bunny Purse",
		Aliases = { "Bunny Purse", "CHOOPIE10K" },
		Render = { "rbxassetid://18158181048", "rbxassetid://18158127655" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "^^OwenAxe",
		Aliases = { "Owen's Axe", "S3M_0W3N_Y4Y" },
		Render = { "rbxassetid://72530168999237", "rbxassetid://123520153277202" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "^^DiorPurse",
		Aliases = { "Dior's Purse", "D1ORST4R" },
		Render = { "rbxassetid://110426772027470", "rbxassetid://93548759334669" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "^^DiorBow",
		Aliases = { "Dior's Bow", "D1ORST4R" },
		Render = { "rbxassetid://78034245407997", "rbxassetid://108687805577067" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "^^Umoyae Dress",
		Aliases = { "Umoyae's Dress" },
		Render = { "rbxassetid://90688559383794", "rbxassetid://128199848630001" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "- Hair IBella",
		Aliases = { "IBella's Hair", "IBELLASLAY" },
		Render = { "rbxassetid://138224961421235", "rbxassetid://85311159133666" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories },
			SubType = parentModule.Type.Hair
		}
	}),
	parentModule.new({
		Name = "MeganPlays Cowboy Boots",
		Aliases = { "Megan's Boots", "MEGANPLAYSBOOTS" },
		Render = { "rbxassetid://139746708147533", "rbxassetid://121143911037514" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Lana Doll",
		Render = { "rbxassetid://99286492200149", "rbxassetid://111594248037199" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Lolita Corset",
		Aliases = { "Lolita Corset", "4B", "4 Billion", "4BILLION" },
		Render = { "rbxassetid://111536093747250", "rbxassetid://115723146558910" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Lolita Skirt",
		Aliases = { "Lolita Skirt", "4B", "4 Billion", "4BILLION" },
		Render = { "rbxassetid://117889241793102", "rbxassetid://80581113558711" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Iconicfatma's Code",
		Aliases = { "Fatma's Cardigan", "Iconicfatma", "1CON1CF4TMA" },
		Render = { "rbxassetid://131232285614524", "rbxassetid://122936143679451" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Pixiiuwu Dress",
		Aliases = { "Pixi's Dress", "PIXIIUWU" },
		Render = { "rbxassetid://91401272530351", "rbxassetid://133894188405144" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Winter: Petal Dress (3 hour code)",
		Aliases = { "Petal Dress", "WINTERUPDATE" },
		Render = { "rbxassetid://85775686975276", "rbxassetid://108246859457722" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Ella's Skirt",
		Render = { "rbxassetid://111792135051853", "rbxassetid://85427135685585" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Cloud",
		Render = { "rbxassetid://105456554844581", "rbxassetid://109992465530732" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "SWEETHEART Dress",
		Aliases = { "Sweetheart Dress", "SWEETHEART" },
		Render = { "rbxassetid://91090990350087", "rbxassetid://127824567697074" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "SWEETHEART Pants",
		Aliases = { "Sweetheart Pants", "SWEETHEART" },
		Render = { "rbxassetid://118542360815864", "rbxassetid://76406781892286" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "SWEETHEART Shirt",
		Aliases = { "Sweetheart Shirt", "SWEETHEART" },
		Render = { "rbxassetid://75082955431322", "rbxassetid://70490045178366" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Bunny Girl Top",
		Render = { "rbxassetid://94629306920608", "rbxassetid://110606280369303" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Bunny Girl Shorts",
		Render = { "rbxassetid://81104465974373", "rbxassetid://131083345296394" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "Bunny Girl Ears",
		Render = { "rbxassetid://123983398592472", "rbxassetid://117093057587165" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Easter Bunny Plushie",
		Render = { "rbxassetid://84611649971216", "rbxassetid://138192308482266" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Angels Helmet",
		Aliases = { "Angels Helmet", "ANGELT4NKED" },
		Render = { "rbxassetid://72676003698580", "rbxassetid://134304727849254" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Enchanteddizzy Wand",
		Aliases = { "Izzy's Wand", "3NCHANTEDD1ZZY" },
		Render = { "rbxassetid://95970192362607", "rbxassetid://97485338461734" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "VanillaMaceHat",
		Aliases = { "Vanillamace's Hat", "VANILLAMACE" },
		Render = { "rbxassetid://74594453507251", "rbxassetid://85029795344808" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "RDC Lanyard",
		Aliases = { "Lanyard", "RDC2025" },
		Render = { "rbxassetid://110960056111255", "rbxassetid://95193450333348" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "RDC Waist Chains",
		Aliases = { "RDC Waist Chains", "RDC2025" },
		Render = { "rbxassetid://75262337147185", "rbxassetid://138824458869245" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "SnakeNecklace",
		Aliases = { "Snake Necklace", "YEAROFTHESNAKE" },
		Render = { "rbxassetid://120604311088634", "rbxassetid://136874045289105" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "SnakeHeadpiece",
		Aliases = { "Snake Headpiece", "YEAROFTHESNAKE" },
		Render = { "rbxassetid://133131157448705", "rbxassetid://73770441151974" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "SnakeBracelets",
		Aliases = { "Snake Bracelets", "YEAROFTHESNAKE" },
		Render = { "rbxassetid://89908306134877", "rbxassetid://90890328936584" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "DTI 2 Year Doll",
		Aliases = { "DTI 2 Year Doll", "2YEARS" },
		Render = { "rbxassetid://137830917852570", "rbxassetid://114296029981267" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "DTI 2 Year Dress",
		Aliases = { "DTI 2 Year Dress", "2GETHER" },
		Render = { "rbxassetid://75721736932299", "rbxassetid://89504074015546" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Choopie Jacket",
		Aliases = { "Choopie's Jacket", "CH00P1E_B4CK_AGA1N" },
		Render = { "rbxassetid://91866504388802", "rbxassetid://133522201877634" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Choopie Shoes",
		Aliases = { "Choopie's Shoes", "CH00P1E_B4CK_AGA1N" },
		Render = { "rbxassetid://81563885068122", "rbxassetid://118307259892091" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Choopie Shorts",
		Aliases = { "Choopie's Shorts", "CH00P1E_B4CK_AGA1N" },
		Render = { "rbxassetid://94756257713439", "rbxassetid://131715310163367" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "Choopie Skirt",
		Aliases = { "Choopie's Skirt", "CH00P1E_B4CK_AGA1N" },
		Render = { "rbxassetid://131876173780288", "rbxassetid://100884855398381" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "2026Glasses",
		Aliases = { "2026 Glasses" },
		Render = { "rbxassetid://106373391044501", "rbxassetid://118252707950331" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "2026Balloons",
		Aliases = { "2026 Balloons" },
		Render = { "rbxassetid://106671839389537", "rbxassetid://84429225925564" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "2026StarHeadpiece",
		Aliases = { "2026 Star Headpiece" },
		Render = { "rbxassetid://73128829492814", "rbxassetid://126497250207090" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "CMH Bear Onesie",
		Aliases = { "CMH Bear Onesie", "CA11MEHHALEY", "CallMehHaley" },
		Render = { "rbxassetid://128244307556338", "rbxassetid://92729051137131" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "CMH Bear Dress",
		Aliases = { "CMH Bear Dress", "CA11MEHHALEY", "CallMehHaley" },
		Render = { "rbxassetid://127997488073637", "rbxassetid://100810603460200" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "CMH Bear Ears",
		Aliases = { "CMH Bear Ears", "CA11MEHHALEY", "CallMehHhaley" },
		Render = { "rbxassetid://107152705710936", "rbxassetid://121122865941172" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "Black Panther Party Dress",
		Aliases = { "Black Panther Party Dress", "BHM", "X" },
		Render = { "rbxassetid://106519215944337", "rbxassetid://110400665026587" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Black Panther Party Jacket",
		Aliases = { "Black Panther Party Jacket", "BHM", "X" },
		Render = { "rbxassetid://91671988785676", "rbxassetid://114613628917982" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Tang Suit",
		Aliases = { "Tang Suit", "LNY2025", "Lunar New Year" },
		Render = { "rbxassetid://90074802647036", "rbxassetid://139702397492980" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "ChoopieLNY",
		Aliases = { "Hanfu", "HAPPYNEWYEAR", "Lunar New Year" },
		Render = { "rbxassetid://123904985459497", "rbxassetid://91538364427005" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Qipao",
		Aliases = { "Qipao", "LNY", "Lunar New Year" },
		Render = { "rbxassetid://137207953719010", "rbxassetid://75699031323429" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Tang Dynasty Hanfu",
		Aliases = { "Tang Dynasty Hanfu", "LNY", "Lunar New Year" },
		Render = { "rbxassetid://73741982093267", "rbxassetid://99744940143819" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "LNY Lantern",
		Aliases = { "LNY Lantern", "LNY", "Lunar New Year" },
		Render = { "rbxassetid://91129919036172", "rbxassetid://81758251853624" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "Lion Dancer Hat",
		Aliases = { "Lion Dancer Hat", "LNY", "Lunar New Year" },
		Render = { "rbxassetid://103746741866358", "rbxassetid://85323849174606" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Lion Dancer Top",
		Aliases = { "Lion Dancer Top", "LNY", "Lunar New Year" },
		Render = { "rbxassetid://73253247429832", "rbxassetid://124167985728313" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Lion Dancer Pants",
		Aliases = { "Lion Dancer Pants", "LNY", "Lunar New Year" },
		Render = { "rbxassetid://102588166779179", "rbxassetid://128174437953552" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "ChickenHeels",
		Aliases = { "Chicken Heels", "BADDIE4LIFE" },
		Render = { "rbxassetid://112553359676585", "rbxassetid://117795028615711" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Troll Head",
		Aliases = { "Troll Head", "FACELIFT" },
		Render = { "rbxassetid://137729470453958", "rbxassetid://108915948931787" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Lana Doll Dress",
		Aliases = { "Lana Doll Dress", "Lana Tutu" },
		Render = { "rbxassetid://107114884320743", "rbxassetid://76213122721124" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Winter: Ice Queen Dress",
		Aliases = { "Ice Queen Dress" },
		Render = { "rbxassetid://102656928662748", "rbxassetid://124058209392658" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Winter: Ice Queen Heels",
		Aliases = { "Ice Queen Heels" },
		Render = { "rbxassetid://127579754711403", "rbxassetid://93229257509528" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Winter: Ice Queen Sleeves",
		Aliases = { "Ice Queen Sleeves" },
		Render = { "rbxassetid://128959580794951", "rbxassetid://75697820748567" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Chibi Deer",
		Render = { "rbxassetid://101679967868992", "rbxassetid://74416666650548" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Winter: Santa Hat",
		Aliases = { "Santa Hat" },
		Render = { "rbxassetid://124976049583755", "rbxassetid://78140901283771" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Winter",
			RequiresOwnership = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Winter: Christmas Diva Socks & Shoes",
		Aliases = { "Christmas Diva Shoes" },
		Render = { "rbxassetid://100832124385587", "rbxassetid://75877219769052" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Winter",
			RequiresOwnership = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Winter: Christmas Diva Dress",
		Aliases = { "Christmas Diva Dress" },
		Render = { "rbxassetid://97977033281582", "rbxassetid://127282137740370" },
		Category = parentModule.Category.Rewards,
		Metadata = { Chest = "Winter", RequiresOwnership = true }
	}),
	parentModule.new({
		Name = "Winter: Ribbon Bag",
		Aliases = { "Ribbon Bag" },
		Render = { "rbxassetid://102312297955841", "rbxassetid://116057644903551" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Winter",
			RequiresOwnership = true,
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "Winter: Laced Gloves",
		Aliases = { "Laced Gloves" },
		Render = { "rbxassetid://116035996634752", "rbxassetid://121055267758262" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Winter",
			RequiresOwnership = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Winter: Laced Necklace",
		Aliases = { "Laced Necklace" },
		Render = { "rbxassetid://91603757481106", "rbxassetid://113359345865590" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Winter",
			RequiresOwnership = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Winter: Dion Presents",
		Aliases = { "Present Boxes" },
		Render = { "rbxassetid://120610612781839", "rbxassetid://114174999740196" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Winter",
			RequiresOwnership = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Winter: Gingerbread Dress",
		Aliases = { "Gingerbread Dress" },
		Render = { "rbxassetid://132805429419689", "rbxassetid://126472295447963" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Winter",
			RequiresOwnership = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Winter: Feather Boa",
		Aliases = { "Feather Boa" },
		Render = { "rbxassetid://72181285548603", "rbxassetid://112287849922770" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Winter",
			RequiresOwnership = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Winter: - Winter Wind Hair",
		Aliases = { "Wind Hair" },
		Render = { "rbxassetid://121395300692885", "rbxassetid://112665336997897" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			SubType = parentModule.Type.Hair,
			Chest = "Winter",
			RequiresOwnership = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Winter: Feather Dress",
		Aliases = { "Feather Dress" },
		Render = { "rbxassetid://83337667945727", "rbxassetid://95869480815441" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Chest = "Winter",
			RequiresOwnership = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "2025Balloons",
		Aliases = { "2025 Balloons" },
		Render = { "rbxassetid://105220745215539", "rbxassetid://81396252020561" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "2025Hat",
		Aliases = { "2025 Hat" },
		Render = { "rbxassetid://82271058173429", "rbxassetid://123250309812507" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Culture - Brazil Fan",
		Aliases = { "Brazil Fan" },
		Render = { "rbxassetid://79580737954297", "rbxassetid://105063891875092" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Brazil Headpiece",
		Aliases = { "Brazil Headpiece" },
		Render = { "rbxassetid://79861173337639", "rbxassetid://113414767090630" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Brazil M Shorts",
		Aliases = { "Brazil M Shorts" },
		Render = { "rbxassetid://81657816201130", "rbxassetid://108427094005512" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "Culture - Brazil M Sleeves",
		Aliases = { "Brazil M Sleeves" },
		Render = { "rbxassetid://77261245411169", "rbxassetid://95024372674859" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Brazil Shoes",
		Aliases = { "Brazil Shoes" },
		Render = { "rbxassetid://113801694159932", "rbxassetid://78034633877023" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Culture - Brazil Top",
		Aliases = { "Brazil Top" },
		Render = { "rbxassetid://106194106168794", "rbxassetid://71206023525182" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Culture - Filipina Shawl",
		Aliases = { "Filipina Shawl" },
		Render = { "rbxassetid://109214685362094", "rbxassetid://118490965607982" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Filipina Skirt",
		Aliases = { "Filipina Skirt" },
		Render = { "rbxassetid://117521766253901", "rbxassetid://108564810068557" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Culture - Filipina Top",
		Aliases = { "Filipina Top" },
		Render = { "rbxassetid://113101133005088", "rbxassetid://103191469985243" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Culture - India Dupatta",
		Aliases = { "India Fem Dupatta" },
		Render = { "rbxassetid://81148030403251", "rbxassetid://72962119960115" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Culture - India Fem Top",
		Aliases = { "Indian Fem Top" },
		Render = { "rbxassetid://76970928602875", "rbxassetid://140473746406489" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Culture - India Skirt",
		Aliases = { "Indian Fem Skirt" },
		Render = { "rbxassetid://128789256579344", "rbxassetid://103385832305845" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Culture - Indian M Pants",
		Aliases = { "Indian M Pants" },
		Render = { "rbxassetid://109472902316630", "rbxassetid://86311201379923" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "Culture - Indian M Top",
		Aliases = { "Indian M Top" },
		Render = { "rbxassetid://114498335595061", "rbxassetid://84552510527551" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Culture - Japan Kimono",
		Aliases = { "Japan Kimono" },
		Render = { "rbxassetid://133086344957522", "rbxassetid://134004149509717" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Culture - Japan Parasol",
		Aliases = { "Japan Parasol" },
		Render = { "rbxassetid://133713772286856", "rbxassetid://80132929362522" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Japan Uchiwa Fan",
		Aliases = { "Japan Uchiwa Fan" },
		Render = { "rbxassetid://111804094628980", "rbxassetid://124035113202928" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Japan Zori",
		Aliases = { "Japan Zori" },
		Render = { "rbxassetid://96505719657440", "rbxassetid://129849594969349" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Culture - Mexican Charro Hat",
		Aliases = { "Mexican Charro Hat" },
		Render = { "rbxassetid://82315915083613", "rbxassetid://124374798319811" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Mexican Charro Pants",
		Aliases = { "Mexican Charro Pants" },
		Render = { "rbxassetid://128371434281968", "rbxassetid://134303384646434" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "Culture - Mexican Charro Top",
		Aliases = { "Mexican Charro Top" },
		Render = { "rbxassetid://85724976747827", "rbxassetid://78747951219241" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Culture - Mexican JarochaDress",
		Aliases = { "Mexican Jarocha Dress" },
		Render = { "rbxassetid://79208967088415", "rbxassetid://137372102629628" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Culture - Scottish Bag Pipe",
		Aliases = { "Scottish Bag Pipe" },
		Render = { "rbxassetid://117395758670780", "rbxassetid://95043725432260" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Scottish Fem Skirt",
		Aliases = { "Scottish Fem Skirt" },
		Render = { "rbxassetid://135757221690670", "rbxassetid://73963977388705" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Culture - Scottish Fem Top",
		Aliases = { "Scottish Fem Top" },
		Render = { "rbxassetid://108470495846921", "rbxassetid://78811466540213" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Culture - Scottish Masc Kilt",
		Aliases = { "Scottish Masc Kilt" },
		Render = { "rbxassetid://80161761880763", "rbxassetid://75002313323331" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Culture - Scottish Masc Socks",
		Aliases = { "Scottish Masc Socks" },
		Render = { "rbxassetid://98773871513932", "rbxassetid://134663915370755" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Scottish Masc Sporran",
		Aliases = { "Scottish Masc Sporran" },
		Render = { "rbxassetid://119369860972444", "rbxassetid://79961889850085" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Scottish Masc Top",
		Aliases = { "Scottish Masc Top" },
		Render = { "rbxassetid://124472455169894", "rbxassetid://135017936532405" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Culture - Spanish Fan",
		Aliases = { "Spanish Fan" },
		Render = { "rbxassetid://111021749791357", "rbxassetid://85004446070392" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Spanish Flamenco",
		Aliases = { "Spanish Flamenco" },
		Render = { "rbxassetid://105716573191057", "rbxassetid://121408963297344" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Culture - Spanish Rose",
		Aliases = { "Spanish Rose" },
		Render = { "rbxassetid://91057024490844", "rbxassetid://110922042587586" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Spanish Shawl",
		Aliases = { "Spanish Shawl" },
		Render = { "rbxassetid://78459379644011", "rbxassetid://71669142492104" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Thai Cuffs",
		Aliases = { "Thai Cuffs" },
		Render = { "rbxassetid://124210936273381", "rbxassetid://74635022145237" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Thai Jewels",
		Aliases = { "Thai Jewels" },
		Render = { "rbxassetid://108483140527704", "rbxassetid://126503349739948" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Thai Mongkut",
		Aliases = { "Thai Mongkut" },
		Render = { "rbxassetid://128766428945287", "rbxassetid://114037635708347" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Thai Sbai",
		Aliases = { "Thai Sbai" },
		Render = { "rbxassetid://107593650800649", "rbxassetid://110436904469522" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Thai Skirt",
		Aliases = { "Thai Skirt" },
		Render = { "rbxassetid://121748188855184", "rbxassetid://84343523315113" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Culture - Nigerian Headwrap",
		Aliases = { "Nigerian Headwrap" },
		Render = { "rbxassetid://100293888690560", "rbxassetid://125976419167075" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Nigerian Kufi",
		Aliases = { "Nigerian Kufi" },
		Render = { "rbxassetid://110050024718491", "rbxassetid://118986513478092" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture - Nigerian Masc Dashiki",
		Aliases = { "Nigerian Masc Dashiki" },
		Render = { "rbxassetid://89104257178328", "rbxassetid://73667330383377" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Culture - Nigerian Dashiki",
		Aliases = { "Nigerian Fem Dashiki" },
		Render = { "rbxassetid://113667129651026", "rbxassetid://131884055342829" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Culture - Nigerian Choker",
		Aliases = { "Nigerian Choker" },
		Render = { "rbxassetid://135127808316326", "rbxassetid://100966235737763" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture26 Congo Blazer",
		Aliases = { "Congo Blazer" },
		Render = { "rbxassetid://122667696202159", "rbxassetid://92608243243902" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Culture26 Congo Hat",
		Aliases = { "Congo Hat" },
		Render = { "rbxassetid://77055154712189", "rbxassetid://134077805370361" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture26 Congo Masc Cap",
		Aliases = { "Congo Masc Cap" },
		Render = { "rbxassetid://124538275182440", "rbxassetid://125959165516148" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture26 Congo Masc Jacket",
		Aliases = { "Congo Masc Jacket" },
		Render = { "rbxassetid://125398981513227", "rbxassetid://93397012441781" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Culture26 Congo Masc Pants",
		Aliases = { "Congo Masc Pants" },
		Render = { "rbxassetid://99094989418637", "rbxassetid://127914864878678" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "Culture26 Congo Pants",
		Aliases = { "Congo Pants" },
		Render = { "rbxassetid://113933117338003", "rbxassetid://110774488641186" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "Culture26 Congo Shirt",
		Aliases = { "Congo Shirt" },
		Render = { "rbxassetid://92533273199430", "rbxassetid://72145737277556" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Culture26 Haiti Dress",
		Aliases = { "Haiti Dress" },
		Render = { "rbxassetid://87659796655475", "rbxassetid://105640396829953" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Culture26 Haiti Hat",
		Aliases = { "Haiti Hat" },
		Render = { "rbxassetid://104454356362318", "rbxassetid://81565335413808" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture26 Haiti Headwrap",
		Aliases = { "Haiti Headwrap" },
		Render = { "rbxassetid://112620947385834", "rbxassetid://76083128472685" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture26 Haiti Jewelry",
		Aliases = { "Haiti Jewelry" },
		Render = { "rbxassetid://111339283999561", "rbxassetid://125529346768696" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture26 Haiti Sandals",
		Aliases = { "Haiti Sandals" },
		Render = { "rbxassetid://77535561794959", "rbxassetid://93791129772038" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Culture26 Masc Navajo Blanket",
		Aliases = { "Navajo Masc Blanket" },
		Render = { "rbxassetid://77755886075417", "rbxassetid://129683358550193" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture26 Masc Navajo Blouse",
		Aliases = { "Navajo Masc Blouse" },
		Render = { "rbxassetid://76854135951905", "rbxassetid://83968047614992" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Culture26 Navajo Blouse",
		Aliases = { "Navajo Blouse" },
		Render = { "rbxassetid://74542540929865", "rbxassetid://92230971291427" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Culture26 Navajo Skirt",
		Aliases = { "Navajo Skirt" },
		Render = { "rbxassetid://138671416061358", "rbxassetid://97081419319423" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Culture26 Palestine Keffiyeh",
		Aliases = { "Palestine Keffiyeh" },
		Render = { "rbxassetid://106631411322095", "rbxassetid://110459717671918" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture26 Palestine Shatweh",
		Aliases = { "Palestine Shatweh" },
		Render = { "rbxassetid://86009649100708", "rbxassetid://137495504070929" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Culture26 Palestine Thobe",
		Aliases = { "Palestine Thobe" },
		Render = { "rbxassetid://122772146133713", "rbxassetid://73956495454155" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Culture26 Sudan Jalabiya",
		Aliases = { "Sudan Jalabiya" },
		Render = { "rbxassetid://76635753581212", "rbxassetid://98884273998779" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Culture26 Sudan Toub",
		Aliases = { "Sudan Toub" },
		Render = { "rbxassetid://113369508417116", "rbxassetid://82827014139289" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Culture26 Sudan Turban",
		Aliases = { "Sudan Turban" },
		Render = { "rbxassetid://99642241198697", "rbxassetid://85907555453581" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "WorldCultureUpdate",
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "BowHeels",
		Aliases = { "Ribbon Heels" },
		Render = { "rbxassetid://94606474389779", "rbxassetid://133273689859718" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "PetalUpdate", "Spring26" },
			Free = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "FairyTop",
		Aliases = { "Fairy Top" },
		Render = { "rbxassetid://122701688978483", "rbxassetid://117689934709286" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "PetalUpdate", "Spring26" },
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Butterfly",
		Render = { "rbxassetid://96625433992807", "rbxassetid://96422394973280" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "PetalUpdate", "Spring26" },
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Magical Pearl Corset",
		Aliases = { "Pearl Corset" },
		Render = { "rbxassetid://123122665236831", "rbxassetid://77757898634534" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "PetalUpdate", "Spring26" },
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Flower Fascinator",
		Aliases = { "Floral Fascinator" },
		Render = { "rbxassetid://136445595653909", "rbxassetid://111906697105829" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "PetalUpdate", "Spring26" },
			Free = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Butterfly Girl Shoes",
		Aliases = { "Butterfly Shoes" },
		Render = { "rbxassetid://134305613688898", "rbxassetid://134318365723318" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "PetalUpdate", "Spring26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Butterfly Girl Skirt",
		Aliases = { "Butterfly Skirt" },
		Render = { "rbxassetid://94358970215574", "rbxassetid://135680274363436" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "PetalUpdate", "Spring26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "Butterfly Girl Sleeves",
		Aliases = { "Butterfly Sleeves" },
		Render = { "rbxassetid://128919441877974", "rbxassetid://120595838042859" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "PetalUpdate", "Spring26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Butterfly Girl Top",
		Aliases = { "Butterfly Top" },
		Render = { "rbxassetid://81522826498254", "rbxassetid://81220642604801" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "PetalUpdate", "Spring26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "DionBowl",
		Aliases = { "Bowl" },
		Render = { "rbxassetid://105913826007638", "rbxassetid://108130242132552" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "PetalUpdate", "Spring26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "SpringLayeredSkirt",
		Aliases = { "Layered Skirt" },
		Render = { "rbxassetid://104048411406884", "rbxassetid://131220105761400" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "PetalUpdate", "Spring26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "RobotLegs",
		Aliases = { "Robot Legs" },
		Render = { "rbxassetid://81275056908834", "rbxassetid://112954683797080" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "PetalUpdate",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "RobotTorso",
		Aliases = { "Robot Torso" },
		Render = { "rbxassetid://130772691460640", "rbxassetid://110946004381164" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "PetalUpdate",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "RobotArms",
		Aliases = { "Robot Arms" },
		Render = { "rbxassetid://117282581883944", "rbxassetid://101968467994846" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "PetalUpdate",
			VIPExclusive = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Lana Dress",
		Render = { "rbxassetid://99955004614978", "rbxassetid://17220627845" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "White Dove Headpiece",
		Render = { "rbxassetid://137101163934745", "rbxassetid://76487360024570" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Charlie Wings",
		Render = { "rbxassetid://72394721642575", "rbxassetid://85547697149058" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingTypes = { clothingTypes.OtherAccessories },
			Free = true
		}
	}),
	parentModule.new({
		Name = "The Takeover Pants",
		Render = { "rbxassetid://96863873745270", "rbxassetid://108693688742916" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingTypes = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "V-Cut Bell Bottoms",
		Render = { "rbxassetid://104038837379477", "rbxassetid://96102225337255" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Summer25",
			ClothingType = { clothingTypes.Pants },
			Free = true
		}
	}),
	parentModule.new({
		Name = "Square Top",
		Render = { "rbxassetid://86383562273061", "rbxassetid://82804573053504" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Summer25",
			ClothingType = { clothingTypes.Tops },
			Free = true
		}
	}),
	parentModule.new({
		Name = "Vintage Swimsuit",
		Render = { "rbxassetid://107679264752733", "rbxassetid://96314238380792" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Summer25",
			ClothingType = { clothingTypes.Tops },
			Free = true
		}
	}),
	parentModule.new({
		Name = "FlowerLei",
		Aliases = { "Flower Lei" },
		Render = { "rbxassetid://78897535384703", "rbxassetid://130808252505723" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Summer25",
			ClothingType = { clothingTypes.OtherAccessories },
			Free = true
		}
	}),
	parentModule.new({
		Name = "Watergun",
		Aliases = { "Water Gun" },
		Render = { "rbxassetid://134486929269812", "rbxassetid://116168644757235" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Summer25",
			ClothingType = { clothingTypes.OtherAccessories },
			Free = true
		}
	}),
	parentModule.new({
		Name = "TasselTop",
		Aliases = { "Tassel Top" },
		Render = { "rbxassetid://124174157083415", "rbxassetid://90754099370480" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Summer25",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Tops },
			Free = true
		}
	}),
	parentModule.new({
		Name = "TasselSarong",
		Aliases = { "Tassel Sarong" },
		Render = { "rbxassetid://74662995527435", "rbxassetid://102386985082196" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Summer25",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Skirts },
			Free = true
		}
	}),
	parentModule.new({
		Name = "MaleBeachShorts",
		Aliases = { "Beach Shorts" },
		Render = { "rbxassetid://81366130352712", "rbxassetid://75141985199849" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Summer25",
			ClothingType = { clothingTypes.Pants },
			Free = true
		}
	}),
	parentModule.new({
		Name = "Bracelet Cluster",
		Aliases = { "Bracelet Cluster" },
		Render = { "rbxassetid://95872638220718", "rbxassetid://88421237506595" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Summer25",
			VIPExclusive = true,
			ClothingType = { clothingTypes.OtherAccessories },
			Free = true
		}
	}),
	parentModule.new({
		Name = "Floatie",
		Render = { "rbxassetid://121562820803600", "rbxassetid://87227127028582" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Summer25",
			ClothingType = { clothingTypes.OtherAccessories },
			Free = true
		}
	}),
	parentModule.new({
		Name = "Sport Jersey",
		Render = { "rbxassetid://139991856616535", "rbxassetid://76076538523251" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Summer25",
			ClothingType = { clothingTypes.Tops },
			Free = true
		}
	}),
	parentModule.new({
		Name = "Surfboard",
		Render = { "rbxassetid://70651890748262", "rbxassetid://97950408490145" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Knitted Beach Skirt",
		Render = { "rbxassetid://122937675371196", "rbxassetid://132663489127636" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Skirts }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Knitted Beach Top",
		Render = { "rbxassetid://75317767955270", "rbxassetid://113381649796962" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Siren's Shell Top",
		Render = { "rbxassetid://93775824294943", "rbxassetid://93979221085795" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Butterfly Kiss Heels",
		Render = { "rbxassetid://99061117412179", "rbxassetid://79580401528371" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Nails With Charms",
		Render = { "rbxassetid://79732615818443", "rbxassetid://74655505903983" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Eternal Ballgown",
		Render = { "rbxassetid://139930816329391", "rbxassetid://122811679478727" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Floral Truffle Bag",
		Render = { "rbxassetid://103524170207927", "rbxassetid://103820099869033" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Bags }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Swimsuit Top",
		Render = { "rbxassetid://124787909177214", "rbxassetid://88830092382743" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Swimsuit Bottom",
		Render = { "rbxassetid://104634955489770", "rbxassetid://88750538476498" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Pants }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Crochet Top",
		Render = { "rbxassetid://74272483945417", "rbxassetid://103903884743749" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Butterfly Corset",
		Render = { "rbxassetid://118788042092513", "rbxassetid://119974820988618" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Spiked Hat",
		Aliases = { "Spiked Hat" },
		Render = { "rbxassetid://113567885740472", "rbxassetid://81369845262805" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories },
			Free = true,
			Flag = "LadyGaga"
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Chromatica Heels",
		Aliases = { "Chromatica Heels" },
		Render = { "rbxassetid://86566671309022", "rbxassetid://113290550665310" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes },
			Free = true,
			Flag = "LadyGaga"
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Crystal Glasses",
		Aliases = { "Crystal Glasses" },
		Render = { "rbxassetid://107932480947934", "rbxassetid://132401482283884" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories },
			Free = true,
			Flag = "LadyGaga"
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Disco Dress",
		Aliases = { "Disco Dress" },
		Render = { "rbxassetid://135511067745330", "rbxassetid://140210209376001" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses },
			Free = true,
			Flag = "LadyGaga"
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Golden Lashes",
		Aliases = { "Golden Lashes" },
		Render = { "rbxassetid://80008238997056", "rbxassetid://126941681767607" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories },
			Free = true,
			Flag = "LadyGaga"
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Lady In Red",
		Aliases = { "Lady In Red" },
		Render = { "rbxassetid://122194377312721", "rbxassetid://104811411760511" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses },
			Free = true,
			Flag = "LadyGaga"
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Lady In Red Hat",
		Aliases = { "Lady In Red Hat" },
		Render = { "rbxassetid://121968702329269", "rbxassetid://104387183861546" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories },
			Free = true,
			Flag = "LadyGaga"
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Lady In White",
		Aliases = { "Lady In White" },
		Render = { "rbxassetid://93098347023175", "rbxassetid://92696344998133" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses },
			Free = true,
			Flag = "LadyGaga"
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Latex Heels",
		Aliases = { "Latex Heels" },
		Render = { "rbxassetid://121699789709734", "rbxassetid://73385491486129" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes },
			Free = true,
			Flag = "LadyGaga"
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Meat Dress",
		Aliases = { "Meat Dress" },
		Render = { "rbxassetid://98157420246351", "rbxassetid://78484706015598" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses },
			Free = true,
			Flag = "LadyGaga"
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Meat Shoes",
		Aliases = { "Meat Shoes" },
		Render = { "rbxassetid://125774797342257", "rbxassetid://90894466305580" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes },
			Free = true,
			Flag = "LadyGaga"
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Mugshort Board",
		Aliases = { "Mugshot Board" },
		Render = { "rbxassetid://123561193828130", "rbxassetid://117914831049816" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories },
			Free = true,
			Flag = "LadyGaga"
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Vanity Skirt",
		Aliases = { "Vanity Skirt" },
		Render = { "rbxassetid://87258873506289", "rbxassetid://91507433502307" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Skirts },
			Free = true,
			Flag = "LadyGaga"
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Vanity Top",
		Aliases = { "Vanity Top" },
		Render = { "rbxassetid://83450483556881", "rbxassetid://99661607425056" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops },
			Free = true,
			Flag = "LadyGaga"
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gaga: Paparazzi Suit",
		Aliases = { "Paparazzi Suit" },
		Render = { "rbxassetid://74883932630587", "rbxassetid://78018811447461" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingTypes = {
				Flag = "LadyGaga",
				RequiresOwnership = true,
				clothingTypes.Tops
			}
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Wonderland Top",
		Aliases = { "Wonderland Top" },
		Render = { "rbxassetid://84539236251657", "rbxassetid://95191996060095" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "H25 Wonderland Skirt",
		Aliases = { "Wonderland Skirt" },
		Render = { "rbxassetid://112484675582956", "rbxassetid://119725868035061" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "H25 Wonderland Heels",
		Aliases = { "Wonderland Heels" },
		Render = { "rbxassetid://83260125075162", "rbxassetid://104479312397035" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "H25 Wonderland Cuffs",
		Aliases = { "Wonderland Cuffs" },
		Render = { "rbxassetid://88394244476073", "rbxassetid://120832545604898" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			VIPExclusive = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "H25 Vampire Corset",
		Aliases = { "Vampire Corset" },
		Render = { "rbxassetid://109985889919421", "rbxassetid://85477626501526" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "H25 Uniform Top",
		Aliases = { "Uniform Top" },
		Render = { "rbxassetid://119475192885361", "rbxassetid://102953579558419" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "H25 Uniform Skirt",
		Aliases = { "Uniform Skirt" },
		Render = { "rbxassetid://79147029958985", "rbxassetid://100418932882132" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "H25 Star Top",
		Aliases = { "Star Top" },
		Render = { "rbxassetid://119724404109681", "rbxassetid://115352809262288" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "H25 Rain Hat",
		Aliases = { "Rain Hat" },
		Render = { "rbxassetid://105970360380231", "rbxassetid://108975549777836" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			Free = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "H25 Rain Coat",
		Aliases = { "Rain Coat" },
		Render = { "rbxassetid://116882318714939", "rbxassetid://119029080338594" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "H25 Rain Boots",
		Aliases = { "Rain Boots" },
		Render = { "rbxassetid://83230000928027", "rbxassetid://89319333417243" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			Free = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "H25 Emo Top",
		Aliases = { "Emo Top" },
		Render = { "rbxassetid://129267221821870", "rbxassetid://88070970415688" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "H25 Emo Skirt",
		Aliases = { "Emo Skirt" },
		Render = { "rbxassetid://76138275889762", "rbxassetid://108415323389264" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			Free = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "H25 Biker Shorts",
		Aliases = { "Biker Shorts" },
		Render = { "rbxassetid://84346356556485", "rbxassetid://99713809072228" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			Free = true,
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "H25 Biker Corset",
		Aliases = { "Biker Corset" },
		Render = { "rbxassetid://81854325114010", "rbxassetid://90952461862399" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "H25 Biker Jacket",
		Aliases = { "Biker Jacket" },
		Render = { "rbxassetid://109420196539235", "rbxassetid://134920015896331" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "H25 Banana Boots",
		Aliases = { "Banana Shoes" },
		Render = { "rbxassetid://87192447194513", "rbxassetid://84902031712333" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Halloween25",
			Free = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "H25 Steampunk Mask",
		Aliases = { "Steampunk Mask" },
		Render = { "rbxassetid://78436857456546", "rbxassetid://133695268338589" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Steampunk Corset",
		Aliases = { "Steampunk Corset" },
		Render = { "rbxassetid://71974827293874", "rbxassetid://115014271242678" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Steampunk Skirt",
		Aliases = { "Steampunk Skirt" },
		Render = { "rbxassetid://135825286277639", "rbxassetid://90314174993165" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Skirts }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Rag Corset",
		Aliases = { "Rag Corset" },
		Render = { "rbxassetid://122007670625320", "rbxassetid://116813846452574" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Rag Skirt",
		Aliases = { "Rag Skirt" },
		Render = { "rbxassetid://124923914589492", "rbxassetid://134627127792644" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Skirts }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Jester Plushie",
		Aliases = { "Sheep Plushie" },
		Render = { "rbxassetid://134626465672000", "rbxassetid://124276625939866" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Monster Corset",
		Aliases = { "Monster Corset" },
		Render = { "rbxassetid://129638041486401", "rbxassetid://76032077946005" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Monster Heels",
		Aliases = { "Monster Heels" },
		Render = { "rbxassetid://98717375128514", "rbxassetid://112117402580024" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Bat Wings",
		Aliases = { "Bat Wings" },
		Render = { "rbxassetid://89496879360244", "rbxassetid://87779816172773" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Monster Hands",
		Aliases = { "Monster Hands" },
		Render = { "rbxassetid://118502919655508", "rbxassetid://132911789796666" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Rings",
		Aliases = { "Rings" },
		Render = { "rbxassetid://119862334197544", "rbxassetid://140344084893570" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Corset Dress",
		Aliases = { "Corset Dress" },
		Render = { "rbxassetid://94485894655354", "rbxassetid://114814756568106" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Stained Emo Top",
		Aliases = { "Stained Emo Top" },
		Render = { "rbxassetid://80024027499789", "rbxassetid://74511798743308" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Vampire Heart Dress",
		Aliases = { "Vampire Heart Dress" },
		Render = { "rbxassetid://93057431283166", "rbxassetid://135851987529665" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Ruffle Dress",
		Aliases = { "Ruffle Dress" },
		Render = { "rbxassetid://85115526130481", "rbxassetid://110518425339316" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Mummy Bandaids",
		Aliases = { "Mummy Bandaids" },
		Render = { "rbxassetid://80024521379947", "rbxassetid://81129785908138" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Baddie Boots",
		Aliases = { "Baddie Boots" },
		Render = { "rbxassetid://119039630098084", "rbxassetid://102722380076899" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Sweet Screams Dress",
		Render = { "rbxassetid://140027586318721", "rbxassetid://78330039610886" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Sweet Screams Purse",
		Render = { "rbxassetid://124176537628385", "rbxassetid://110283913464088" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Bags }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Sweet Screams Shoes",
		Render = { "rbxassetid://111067184151929", "rbxassetid://106636058776469" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Jester Bodysuit",
		Render = {
			"rbxassetid://99327479039759",
			"rbxassetid://118258836507572",
			"rbxassetid://98991312255323",
			"rbxassetid://118158508262420"
		},
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Dresses, clothingTypes.Pants }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Jester Mask",
		Render = { "rbxassetid://75152311691185", "rbxassetid://121422161205563" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Jester Ruff",
		Render = { "rbxassetid://100450783716092", "rbxassetid://116969385955595" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Lina Heart Necklace",
		Render = { "rbxassetid://72734948244552", "rbxassetid://114624902806303" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Black Raveness Collar",
		Render = { "rbxassetid://75319468717686", "rbxassetid://87919643858318" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Black Raveness Dress",
		Render = { "rbxassetid://122056713476480", "rbxassetid://86622631279266" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Black Raveness Sleeves",
		Render = { "rbxassetid://118387929872758", "rbxassetid://136181541112811" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "NurseJulieDress",
		Aliases = { "Nurse Julie Dress" },
		Render = { "rbxassetid://109868149189274", "rbxassetid://81188747852569" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "NurseJulieHat",
		Aliases = { "Nurse Julie Hat" },
		Render = { "rbxassetid://80541802817621", "rbxassetid://121067401156953" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "NurseJulieSyringe",
		Aliases = { "Nurse Julie Syringe" },
		Render = { "rbxassetid://98596073163332", "rbxassetid://136333715282211" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "H25 Ghost Dress",
		Aliases = { "Ghost Dress" },
		Render = { "rbxassetid://108706586995017", "rbxassetid://140305495760018" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "WICKED PT Elphaba Hat",
		Aliases = { "PT Elphaba's Hat", "paul tazewell elphaba hat" },
		Render = { "rbxassetid://104933163837341", "rbxassetid://76705738418982" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "WICKED PT Elphaba Sleeves",
		Aliases = { "PT Elphaba's Sleeves" },
		Render = { "rbxassetid://139300872887454", "rbxassetid://95315394889665" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "WICKED PT Elphaba Dress",
		Aliases = { "PT Elphaba's Dress" },
		Render = { "rbxassetid://93397741521373", "rbxassetid://107981031257476" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "WICKED PT Glinda Crown",
		Aliases = { "PT Glinda's Crown" },
		Render = { "rbxassetid://140341618646776", "rbxassetid://77367679003858" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "WICKED PT Glinda Backpiece",
		Aliases = { "PT Glinda's Backpiece" },
		Render = { "rbxassetid://134954305206420", "rbxassetid://94171155702071" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "WICKED PT Glinda Dress",
		Aliases = { "PT Glinda's Dress", "Onion Dress" },
		Render = { "rbxassetid://112033918677059", "rbxassetid://91822880878244" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "WICKED Elphaba Broom",
		Aliases = { "Elphaba's Broom" },
		Render = { "rbxassetid://94037260583928", "rbxassetid://91913134708643" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "WICKED Glinda Bubble",
		Aliases = { "Glinda's Bubble" },
		Render = { "rbxassetid://138267002464334", "rbxassetid://126279558335645" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "WICKED Glinda Shiz",
		Aliases = { "Glinda's Shiz Uniform" },
		Render = { "rbxassetid://118271340544034", "rbxassetid://135772949395045" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "WICKED Glinda Shiz Hat",
		Aliases = { "Glinda's Shiz Hat" },
		Render = { "rbxassetid://130482154613584", "rbxassetid://87917606293129" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "WICKED Grimmerie",
		Aliases = { "Grimmerie", "Grimoire", "Book" },
		Render = { "rbxassetid://78636481920998", "rbxassetid://127162672015119" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "WICKED Dorothy Heels",
		Aliases = { "Dorothy's Heels" },
		Render = { "rbxassetid://110620507692893", "rbxassetid://97446523698870" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "WICKED Elphaba Boots",
		Aliases = { "Elphaba's Boots" },
		Render = { "rbxassetid://113817286178928", "rbxassetid://116494362517216" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "WICKED Elphaba For Good",
		Aliases = { "Elphaba's For Good Outfit" },
		Render = { "rbxassetid://124908619554801", "rbxassetid://130893686845066" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "WICKED Glinda Bubble Dress",
		Aliases = { "Glinda's Bubble Dress" },
		Render = { "rbxassetid://140661469845870", "rbxassetid://116486246812445" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "WICKED Glinda Crown",
		Aliases = { "Glinda's Crown" },
		Render = { "rbxassetid://92007501134197", "rbxassetid://127148087479081" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "WICKED Glinda For Good",
		Aliases = { "Glinda's For Good Dress" },
		Render = { "rbxassetid://82632429653901", "rbxassetid://83752278778025" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "WICKED Glinda Tulip Dress",
		Aliases = { "Glinda's Best Dress" },
		Render = { "rbxassetid://81029742401227", "rbxassetid://132162700869034" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "WICKED Glinda Wand",
		Aliases = { "Glinda's Wand" },
		Render = { "rbxassetid://72274272861399", "rbxassetid://75048402011803" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "WICKED Elphaba Defying Gravity",
		Aliases = { "Elphaba's Defying Gravity Outfit" },
		Render = { "rbxassetid://86947213858487", "rbxassetid://106262224331888" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "WICKED Elphaba Hat",
		Aliases = { "Elphaba's Hat" },
		Render = { "rbxassetid://100217890042114", "rbxassetid://92257918006287" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "WICKED Elphaba Shiz",
		Aliases = { "Elphaba's Shiz Uniform" },
		Render = { "rbxassetid://81268970383242", "rbxassetid://113895755254988" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "WICKED Glinda Oz Dust Dress",
		Aliases = { "Glinda's Ozdust Dress" },
		Render = { "rbxassetid://78789177141742", "rbxassetid://71805868078709" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "WICKED Elphaba Oz Dust Dress",
		Aliases = { "Elphaba's Ozdust Dress" },
		Render = { "rbxassetid://140053371794688", "rbxassetid://103063609942445" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "WICKED Elphaba Wizard And I",
		Aliases = { "Elphaba's Wizard And I Dress" },
		Render = { "rbxassetid://115115584154566", "rbxassetid://127515882282404" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "WICKED Glinda Oz Dust Shoes",
		Aliases = { "Glinda's Ozdust Shoes" },
		Render = { "rbxassetid://86353689792460", "rbxassetid://97482226568887" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Wicked",
			Free = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "W25 Christmas Dress",
		Aliases = { "Christmas Dress" },
		Render = { "rbxassetid://82994421746355", "rbxassetid://137037538770958" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Christmas Shoes",
		Aliases = { "Christmas Shoes" },
		Render = { "rbxassetid://89905101982105", "rbxassetid://82316097407102" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Christmas Cuffs",
		Aliases = { "Christmas Cuffs" },
		Render = { "rbxassetid://93829270295475", "rbxassetid://82963904001347" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Christmas Candycane",
		Aliases = { "Christmas Candycane" },
		Render = { "rbxassetid://130023702024652", "rbxassetid://99822556668465" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Christmas Ribbon Skirt",
		Aliases = { "Christmas Ribbon Skirt" },
		Render = { "rbxassetid://112410059088472", "rbxassetid://139068384702770" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Skirts }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Snowflake Muff",
		Aliases = { "Snowflake Muff" },
		Render = { "rbxassetid://112181899538658", "rbxassetid://78474386014195" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Snowflake Cape",
		Aliases = { "Snowflake Cape" },
		Render = { "rbxassetid://133170541002252", "rbxassetid://73818868673143" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Snowflake Dress",
		Aliases = { "Snowflake Dress" },
		Render = { "rbxassetid://89510756175372", "rbxassetid://137805329333368" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Snowflake Shoes",
		Aliases = { "Snowflake Shoes" },
		Render = { "rbxassetid://128071126600914", "rbxassetid://90543139025826" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Snowflake Earrings",
		Aliases = { "Snowflake Earrings" },
		Render = { "rbxassetid://121834738557027", "rbxassetid://126343348609297" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Snow Witch Necklace",
		Aliases = { "Snow Witch Necklace" },
		Render = { "rbxassetid://87127070613532", "rbxassetid://108520561197461" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Ribbon Dress",
		Aliases = { "Ribbon Dress" },
		Render = { "rbxassetid://113816464191332", "rbxassetid://90146387789148" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Fuzzy Sweater",
		Aliases = { "Fuzzy Sweater" },
		Render = { "rbxassetid://85109283433249", "rbxassetid://89721597294309" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Snow Witch Dress",
		Aliases = { "Snow Witch Dress" },
		Render = { "rbxassetid://131819059227713", "rbxassetid://73096341901035" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Snow Witch Cape",
		Aliases = { "Snow Witch Cape" },
		Render = { "rbxassetid://92408451927709", "rbxassetid://105507347730923" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Snow Witch Sleeves",
		Aliases = { "Snow Witch Sleeves" },
		Render = { "rbxassetid://93401903934222", "rbxassetid://111598931030836" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Gingerbread Tray",
		Aliases = { "Gingerbread Tray" },
		Render = { "rbxassetid://88090914103647", "rbxassetid://138773782940869" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Mirror",
		Aliases = { "Mirror" },
		Render = { "rbxassetid://137714051047650", "rbxassetid://93864695754757" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Ribbon Jacket",
		Aliases = { "Ribbon Jacket" },
		Render = { "rbxassetid://107813358815999", "rbxassetid://93491138892415" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Diamond Heels",
		Aliases = { "Diamond Heels" },
		Render = { "rbxassetid://124971119208781", "rbxassetid://137752063042457" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 Christmas Tree Hair",
		Aliases = { "Christmas Tree Hair" },
		Render = { "rbxassetid://84602933696980", "rbxassetid://87630688134208" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories },
			SubType = parentModule.Type.Hair
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "W25 FW Sweater",
		Render = { "rbxassetid://111038598399784", "rbxassetid://108006671466310" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.Tops },
			VIPExclusive = true
		}
	}),
	parentModule.new({
		Name = "W25 FW Jacket",
		Render = { "rbxassetid://102461755088098", "rbxassetid://94147600943395" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.Tops },
			VIPExclusive = true
		}
	}),
	parentModule.new({
		Name = "W25 FW Boots",
		Render = { "rbxassetid://134027356534778", "rbxassetid://78172455119856" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.Shoes },
			VIPExclusive = true
		}
	}),
	parentModule.new({
		Name = "W25 Penguin Plushie",
		Render = { "rbxassetid://138827677176521", "rbxassetid://106239321366961" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.OtherAccessories },
			Free = true
		}
	}),
	parentModule.new({
		Name = "W25 Sailor Pants",
		Render = { "rbxassetid://121877161258363", "rbxassetid://88015304305293" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.Pants },
			Free = true
		}
	}),
	parentModule.new({
		Name = "W25 Boho Headband",
		Render = { "rbxassetid://96094423054848", "rbxassetid://125241396279028" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.HatsHeadAccessories },
			VIPExclusive = true
		}
	}),
	parentModule.new({
		Name = "W25 Sailor Hat",
		Render = { "rbxassetid://71395491231023", "rbxassetid://86230024593053" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.HatsHeadAccessories },
			Free = true
		}
	}),
	parentModule.new({
		Name = "W25 FW Skirt",
		Render = { "rbxassetid://78608362469190", "rbxassetid://117228578409033" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.Skirts },
			VIPExclusive = true
		}
	}),
	parentModule.new({
		Name = "W25 Shawl",
		Render = { "rbxassetid://133438297158076", "rbxassetid://135849066282469" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.OtherAccessories },
			VIPExclusive = true
		}
	}),
	parentModule.new({
		Name = "W25 Sailor Jacket",
		Render = { "rbxassetid://102141142211058", "rbxassetid://119178869310168" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.Tops },
			Free = true
		}
	}),
	parentModule.new({
		Name = "W25 Boho Pants",
		Render = { "rbxassetid://79331579312471", "rbxassetid://119631094400806" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.Pants },
			VIPExclusive = true
		}
	}),
	parentModule.new({
		Name = "W25 Moth Legwarmers",
		Render = { "rbxassetid://135842557818089", "rbxassetid://82634643645875" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.Shoes, clothingTypes.OtherAccessories },
			VIPExclusive = true
		}
	}),
	parentModule.new({
		Name = "W25 Boho Sweater",
		Render = { "rbxassetid://75126115357710", "rbxassetid://92479889498962" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.Tops },
			VIPExclusive = true
		}
	}),
	parentModule.new({
		Name = "W25 Boho Choker",
		Render = { "rbxassetid://94409858575485", "rbxassetid://138092805977886" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.OtherAccessories },
			VIPExclusive = true
		}
	}),
	parentModule.new({
		Name = "W25 Penguin Hat",
		Render = { "rbxassetid://92029970390260", "rbxassetid://132903782505613" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.HatsHeadAccessories },
			Free = true
		}
	}),
	parentModule.new({
		Name = "W25 Moth Skirt",
		Render = { "rbxassetid://78262252877259", "rbxassetid://101698921208834" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.Skirts },
			VIPExclusive = true
		}
	}),
	parentModule.new({
		Name = "W25 Moth Jacket",
		Render = { "rbxassetid://96994240478749", "rbxassetid://106078061202007" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.Tops },
			VIPExclusive = true
		}
	}),
	parentModule.new({
		Name = "W25 Moths on Head",
		Render = { "rbxassetid://74489493556385", "rbxassetid://114324075799922" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.HatsHeadAccessories },
			VIPExclusive = true
		}
	}),
	parentModule.new({
		Name = "W25 Grunge Hat",
		Render = { "rbxassetid://103697625162848", "rbxassetid://121855123758421" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.HatsHeadAccessories },
			Free = true
		}
	}),
	parentModule.new({
		Name = "Gingerbread Costume",
		Aliases = { "Gingerbread Onesie" },
		Render = { "rbxassetid://125423771377688", "rbxassetid://138410342454963" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Winter25",
			ClothingType = { clothingTypes.HatsHeadAccessories },
			Free = true
		}
	}),
	parentModule.new({
		Name = "Gemstone Dress",
		Aliases = { "Gemstone Dress", "flee the facility ftf" },
		Render = { "rbxassetid://91844444593610", "rbxassetid://120589006016607" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gemstone Sleeves",
		Aliases = { "Gemstone Sleeves", "flee the facility ftf" },
		Render = { "rbxassetid://95705551628755", "rbxassetid://73787729327396" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Gemstone Hammer",
		Aliases = { "Gemstone Hammer", "flee the facility ftf" },
		Render = { "rbxassetid://88936690860093", "rbxassetid://102990551842853" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "V26NeapolitanSwirlSleeves",
		Aliases = { "Neapolitan Swirl Gloves" },
		Render = { "rbxassetid://93483686554458", "rbxassetid://95719234755232" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories },
			LayoutOrder = 16
		}
	}),
	parentModule.new({
		Name = "V26NeapolitanSwirlHat",
		Aliases = { "Neapolitan Swirl Hat" },
		Render = { "rbxassetid://89046293603661", "rbxassetid://104900959382727" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories },
			LayoutOrder = 16
		}
	}),
	parentModule.new({
		Name = "V26NeapolitanSwirlShorts",
		Aliases = { "Neapolitan Swirl Shorts" },
		Render = { "rbxassetid://72584426782228", "rbxassetid://73138700597173" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Pants },
			LayoutOrder = 16
		}
	}),
	parentModule.new({
		Name = "V26NeapolitanSwirlTop",
		Aliases = { "Neapolitan Swirl Top" },
		Render = { "rbxassetid://100087313837731", "rbxassetid://91132480921765" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Tops },
			LayoutOrder = 16
		}
	}),
	parentModule.new({
		Name = "V26NeapolitanSwirlShoes",
		Aliases = { "Neapolitan Swirl Shoes" },
		Render = { "rbxassetid://139592774267733", "rbxassetid://74169418462548" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Shoes },
			LayoutOrder = 16
		}
	}),
	parentModule.new({
		Name = "V26NeapolitanSwirlNecklace",
		Aliases = { "Neapolitan Swirl Necklace" },
		Render = { "rbxassetid://89906930974208", "rbxassetid://120791857700120" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories },
			LayoutOrder = 16
		}
	}),
	parentModule.new({
		Name = "Rococo Reverie Dress",
		Render = { "rbxassetid://94571729272363", "rbxassetid://104228054591439" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Dresses },
			LayoutOrder = 16
		}
	}),
	parentModule.new({
		Name = "Rococo Reverie Perfume",
		Render = { "rbxassetid://106404926161648", "rbxassetid://98494732012778" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories },
			LayoutOrder = 16
		}
	}),
	parentModule.new({
		Name = "Rococo Reverie Shoes",
		Render = { "rbxassetid://106967716774474", "rbxassetid://129202129539234" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Shoes },
			LayoutOrder = 16
		}
	}),
	parentModule.new({
		Name = "Ballet Flats",
		Render = { "rbxassetid://83009133029474", "rbxassetid://99794728335794" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Shoes },
			WeeklyRotation = true,
			Price = 1700
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Glitter Bow Dress",
		Render = { "rbxassetid://109705471821846", "rbxassetid://93053178013626" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Dresses },
			WeeklyRotation = true,
			Price = 2500
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Everlasting Love Dress",
		Render = { "rbxassetid://76656814736801", "rbxassetid://77469392729305" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 2100,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Everlasting Love Shoes",
		Render = { "rbxassetid://89013582727762", "rbxassetid://129474707526320" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1500,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "Everlasting Love Crown",
		Render = { "rbxassetid://83749231129720", "rbxassetid://138327841071063" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 800,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Everlasting Love Necklace",
		Render = { "rbxassetid://70476604970959", "rbxassetid://84076904586485" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 500,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "V26 Carrie Top",
		Render = { "rbxassetid://73039027282916", "rbxassetid://109546898823366" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 2500,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "V26 Carrie Laced Choker",
		Render = { "rbxassetid://80966386719298", "rbxassetid://87304374122481" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 800,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "V26 Carrie Slip Skirt",
		Render = { "rbxassetid://117304211855853", "rbxassetid://82855557177665" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 2000,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "V26 Carrie Sandals",
		Render = { "rbxassetid://109079257524570", "rbxassetid://80532039074335" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1900,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "V26 Sweet Parisienne Shorts",
		Render = { "rbxassetid://134184235621399", "rbxassetid://100029941835671" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1000,
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "V26 Sweet Parisienne Hat",
		Render = { "rbxassetid://76518900539746", "rbxassetid://77617971524952" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1400,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "V26 Sweet Parisienne Ponocho",
		Render = { "rbxassetid://134849220490571", "rbxassetid://89091942952223" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 2900,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "V26 Sweet Parisienne Bag",
		Render = { "rbxassetid://82399520134605", "rbxassetid://134151849188525" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 2000,
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "V26 Sweet Parisienne Shoes",
		Render = { "rbxassetid://83000109961008", "rbxassetid://119097012433285" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1500,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "SP26 School Top",
		Aliases = { "School Top" },
		Render = { "rbxassetid://96750301618714", "rbxassetid://139232745822557" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Spring26",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "SP26 School Skirt",
		Aliases = { "School Skirt" },
		Render = { "rbxassetid://118914758157775", "rbxassetid://121460097487922" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Spring26",
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "SP26 Fair Kei Thin",
		Aliases = { "Fair Kei Thin" },
		Render = { "rbxassetid://139138203959570", "rbxassetid://109112115747696" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Spring26",
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Fair Kei Crown",
		Aliases = { "Fair Kei Crown" },
		Render = { "rbxassetid://75418815305702", "rbxassetid://80236775085833" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Spring26",
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Fair Kei Top",
		Aliases = { "Fair Kei Top" },
		Render = { "rbxassetid://118935463311943", "rbxassetid://115745289824956" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Spring26",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "SP26 Fair Kei Skirt",
		Aliases = { "Fair Kei Skirt" },
		Render = { "rbxassetid://106140165547870", "rbxassetid://127868024328620" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Spring26",
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "SP26 Himekaji Denim Hat",
		Aliases = { "Himekaji Denim Hat" },
		Render = { "rbxassetid://87876909777345", "rbxassetid://133892670858577" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Spring26",
			VIPExclusive = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Himekaji Denim Skirt",
		Aliases = { "Himekaji Denim Skirt" },
		Render = { "rbxassetid://76576184738907", "rbxassetid://113247143475396" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Spring26",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "SP26 Himekaji Ruffle Bag",
		Aliases = { "Himekaji Ruffle Bag" },
		Render = { "rbxassetid://76459513802171", "rbxassetid://130381970103752" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Spring26",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "SP26 Himekaji Ruffle Shoes",
		Aliases = { "Himekaji Ruffle Shoes" },
		Render = { "rbxassetid://116073586386905", "rbxassetid://83144299072591" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Spring26",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "SP26 Himekaji Denim Top",
		Aliases = { "Himekaji Denim Top" },
		Render = { "rbxassetid://100565725674572", "rbxassetid://88540411314716" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Spring26",
			VIPExclusive = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "V26HimekajiShorts",
		Aliases = { "Himekaji Coord Shorts" },
		Render = { "rbxassetid://91727298797106", "rbxassetid://101962154062577" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Valentines26", "Spring26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "V26HimekajiBoots",
		Aliases = { "Himekaji Coord Boots" },
		Render = { "rbxassetid://80659566480168", "rbxassetid://111305974667793" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Valentines26", "Spring26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "V26HimekajiNecklace",
		Aliases = { "Himekaji Coord Necklace" },
		Render = { "rbxassetid://93845559589601", "rbxassetid://140032172946361" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Valentines26", "Spring26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "V26HimekajiJacket",
		Aliases = { "Himekaji Coord Jacket" },
		Render = { "rbxassetid://77595163992560", "rbxassetid://127058458224601" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Valentines26", "Spring26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "V26HimekajiBlouse",
		Aliases = { "Himekaji Coord Blouse" },
		Render = { "rbxassetid://99701114572499", "rbxassetid://137689130956563" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = { "Valentines26", "Spring26" },
			VIPExclusive = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "SP26 Kimono Headpiece",
		Aliases = { "Kimono Headpiece" },
		Render = { "rbxassetid://83092534358363", "rbxassetid://94226705513594" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Kimono",
		Aliases = { "Kimono" },
		Render = { "rbxassetid://112643817836509", "rbxassetid://99470765133744" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "SP26 Babydoll Striped Dress",
		Aliases = { "Babydoll Striped Dress" },
		Render = { "rbxassetid://126489739929933", "rbxassetid://139715688520784" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "SP26 Babydoll Shoes",
		Aliases = { "Babydoll Shoes" },
		Render = { "rbxassetid://105417175621158", "rbxassetid://102693178521366" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "SP26 Harajuku Top",
		Aliases = { "Harajuku Top" },
		Render = { "rbxassetid://80599992138632", "rbxassetid://123246941112752" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "SP26 Harajuku Skirt",
		Aliases = { "Harajuku Skirt" },
		Render = { "rbxassetid://128137360322812", "rbxassetid://87092940102859" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "SP26 Harajuku Shoes",
		Aliases = { "Harajuku Shoes" },
		Render = { "rbxassetid://92972506557912", "rbxassetid://134584495852804" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "SP26 Harajuku Hat",
		Aliases = { "Harajuku Hat" },
		Render = { "rbxassetid://113023625885769", "rbxassetid://78884459231298" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Harajuku Necklace",
		Aliases = { "Harajuku Necklace" },
		Render = { "rbxassetid://129187763861090", "rbxassetid://121031234562266" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Harajuku Earrings",
		Aliases = { "Harajuku Earrings" },
		Render = { "rbxassetid://131480096407037", "rbxassetid://113286186844239" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Idol Staff",
		Aliases = { "Idol Staff" },
		Render = { "rbxassetid://80375169813398", "rbxassetid://103089683761963" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Idol Headband",
		Aliases = { "Idol Headband" },
		Render = { "rbxassetid://71729578065077", "rbxassetid://104879786860846" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Idol Top",
		Aliases = { "Idol Top" },
		Render = { "rbxassetid://86667120312546", "rbxassetid://80741620206468" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "SP26 Idol Skirt",
		Aliases = { "Idol Skirt" },
		Render = { "rbxassetid://100183810541673", "rbxassetid://78448591702309" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "SP26 Idol Leg Warmers",
		Aliases = { "Idol Leg Warmers" },
		Render = { "rbxassetid://119711915358367", "rbxassetid://122730685701281" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes, clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Dango",
		Aliases = { "Dango" },
		Render = { "rbxassetid://135245582563913", "rbxassetid://111732666795729" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Kirameki Pixie",
		Aliases = { "Kirameki Pixie" },
		Render = { "rbxassetid://116576134618565", "rbxassetid://125175039249520" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Kirameki Clove",
		Aliases = { "Kirameki Clove" },
		Render = { "rbxassetid://102281139247192", "rbxassetid://131707521256486" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 900,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Kirameki Rosie",
		Aliases = { "Kirameki Rosie" },
		Render = { "rbxassetid://93175215276353", "rbxassetid://111798789398993" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 900,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Kirameki Flash",
		Aliases = { "Kirameki Flash" },
		Render = { "rbxassetid://80381765184364", "rbxassetid://125744775855694" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 900,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Gyaruo Hat",
		Aliases = { "Gyaruo Hat" },
		Render = { "rbxassetid://103888413792752", "rbxassetid://103417361344399" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Gyaruo Jacket",
		Aliases = { "Gyaruo Jacket" },
		Render = { "rbxassetid://74514346847767", "rbxassetid://131256413514771" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "SP26 Gyaruo Shorts",
		Aliases = { "Gyaruo Shorts" },
		Render = { "rbxassetid://105208113644045", "rbxassetid://101903002514871" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "SP26 Gyaruo Shoes",
		Aliases = { "Gyaruo Shoes" },
		Render = { "rbxassetid://78510084602328", "rbxassetid://93413031431899" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "SP26 Ruffled Lolita Hat",
		Aliases = { "Ruffled Lolita Hat" },
		Render = { "rbxassetid://98283647539234", "rbxassetid://73362118171516" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Ruffled Lolita Dress",
		Aliases = { "Ruffled Lolita Dress" },
		Render = { "rbxassetid://94435635489010", "rbxassetid://76759154323135" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "SP26 Ruffled Lolita Shoes",
		Aliases = { "Ruffled Lolita Shoes" },
		Render = { "rbxassetid://108016669371992", "rbxassetid://121367108890091" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "SP26 Ruffled Lolita Gloves",
		Aliases = { "Ruffled Lolita Gloves" },
		Render = { "rbxassetid://120414896383006", "rbxassetid://83250137530600" },
		Category = parentModule.Category.Currency,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "SheepEars",
		Aliases = { "Sheep Ears" },
		Render = { "rbxassetid://121303754314580", "rbxassetid://71926528727476" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "PetalUpdate",
			Free = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "SheepHorns",
		Aliases = { "Sheep Horns" },
		Render = { "rbxassetid://105600018253474", "rbxassetid://122537198317678" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "PetalUpdate",
			Free = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "SheepLegsAndArms",
		Aliases = { "Sheep Legs & Arms" },
		Render = { "rbxassetid://132728064642382", "rbxassetid://111403315429409" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "PetalUpdate",
			Free = true,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "SparklySkirt",
		Aliases = { "Sparkly Skirt" },
		Render = { "rbxassetid://120436038725971", "rbxassetid://126204190406813" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "PetalUpdate",
			Free = true,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "SparklyTop2",
		Aliases = { "Sparkly Top" },
		Render = { "rbxassetid://99401455828314", "rbxassetid://118840651878201" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "PetalUpdate",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "SpringFlowerBelt",
		Aliases = { "Flower Belt" },
		Render = { "rbxassetid://139550033618046", "rbxassetid://117948793122828" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "PetalUpdate",
			Free = true,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "SpringFlowerCrown",
		Aliases = { "Flower Crown" },
		Render = { "rbxassetid://110017781435859", "rbxassetid://76690052713137" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "PetalUpdate",
			Free = true,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "SpringFlowerTop",
		Aliases = { "Flower Top" },
		Render = { "rbxassetid://135220512971433", "rbxassetid://126909635728593" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "PetalUpdate",
			Free = true,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "SP26 Ginza Glasses",
		Aliases = { "Ginza Glasses" },
		Render = { "rbxassetid://96391258435086", "rbxassetid://120924881567605" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 800,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "SP26 Ginza Bow Heels",
		Aliases = { "Ginza Bow Heels" },
		Render = { "rbxassetid://127032973527072", "rbxassetid://107469450961456" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1300,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "SP26 Ginza Set",
		Aliases = { "Ginza Set" },
		Render = { "rbxassetid://105394816360015", "rbxassetid://107284929488251" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 2500,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "SP26 Genie Shoes",
		Aliases = { "Genie Shoes" },
		Render = { "rbxassetid://100280503706931", "rbxassetid://79528400942755" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1500,
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "SP26 Genie Skirt",
		Aliases = { "Genie Skirt" },
		Render = { "rbxassetid://103416204150239", "rbxassetid://138322069004741" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1300,
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "SP26 Genie Top",
		Aliases = { "Genie Top" },
		Render = { "rbxassetid://114566219804549", "rbxassetid://119818348386931" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1300,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Bunny Girl Top",
		Render = { "rbxassetid://94629306920608", "rbxassetid://110606280369303" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			WeeklyRotation = true,
			Price = 2000,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "Bunny Girl Shorts",
		Render = { "rbxassetid://81104465974373", "rbxassetid://131083345296394" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			WeeklyRotation = true,
			Price = 700,
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "Bunny Girl Ears",
		Render = { "rbxassetid://123983398592472", "rbxassetid://117093057587165" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			WeeklyRotation = true,
			Price = 300,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Easter Bunny Plushie",
		Render = { "rbxassetid://84611649971216", "rbxassetid://138192308482266" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			WeeklyRotation = true,
			Price = 1300,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Bunny Girl Clock",
		Render = { "rbxassetid://124931738202998", "rbxassetid://100366116725731" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Carrot Shoulder Bag",
		Render = { "rbxassetid://124315223706238", "rbxassetid://78616917962661" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "Choco Mint Dress",
		Render = { "rbxassetid://126363939745736", "rbxassetid://73863966719774" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Choco Mint Hat",
		Render = { "rbxassetid://88756535671566", "rbxassetid://114479073862417" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Daniela Boa",
		Render = { "rbxassetid://92210738864019", "rbxassetid://90574558219679" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Daniela Pants",
		Render = { "rbxassetid://119419988198756", "rbxassetid://116369490071479" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Daniela Top",
		Render = { "rbxassetid://127266935621927", "rbxassetid://135068639024133" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Lara Shoes",
		Render = { "rbxassetid://129100044628081", "rbxassetid://76733609571284" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Lara Skirt",
		Render = { "rbxassetid://101385660738182", "rbxassetid://131422575926178" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Lara Top",
		Render = { "rbxassetid://115763471780655", "rbxassetid://96172364377718" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Manon Necklace",
		Render = { "rbxassetid://96270723127069", "rbxassetid://106750079079900" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Manon Shorts",
		Render = { "rbxassetid://73931175772704", "rbxassetid://121543884861921" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Manon Top",
		Render = { "rbxassetid://134318999226338", "rbxassetid://91500308756649" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Megan Shoes",
		Render = { "rbxassetid://86809462545474", "rbxassetid://75688606615388" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Megan Skirt",
		Render = { "rbxassetid://122677638991066", "rbxassetid://97570546072696" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Megan Top",
		Render = { "rbxassetid://111624352750434", "rbxassetid://101997869593071" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Sophia Dress",
		Render = { "rbxassetid://112640932751875", "rbxassetid://129590264531432" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Sophia Top",
		Render = { "rbxassetid://84939305822461", "rbxassetid://83549196312291" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Yoonchae Skirt",
		Render = { "rbxassetid://83720951040844", "rbxassetid://86433412363586" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Yoonchae Top",
		Render = { "rbxassetid://74359023235043", "rbxassetid://124053709607160" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Flag = "Katseye",
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Charm Chain",
		Render = { "rbxassetid://126099123400346", "rbxassetid://119907978278714" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Charm Nails",
		Render = { "rbxassetid://109199219955954", "rbxassetid://126406937873563" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Charm Necklace",
		Render = { "rbxassetid://101317987447424", "rbxassetid://70729615954337" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Pinky Up Corset",
		Render = { "rbxassetid://82124684086080", "rbxassetid://83393845363510" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Pinky Up Skirt",
		Render = { "rbxassetid://133267387495143", "rbxassetid://115095702905182" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Skirts }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Pinky Up Legwarmers",
		Render = { "rbxassetid://71486931050253", "rbxassetid://131949295613001" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Pinky Up Boots",
		Render = { "rbxassetid://125142878884031", "rbxassetid://80712113659102" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "KATSEYE Lightstick",
		Render = { "rbxassetid://80022084715260", "rbxassetid://116797834672868" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Pride Dress",
		Aliases = { "Rainbow Dress" },
		Render = { "rbxassetid://96315467038544", "rbxassetid://87002153228127" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Pride Flag",
		Aliases = { "Rainbow Flag" },
		Render = { "rbxassetid://88546491711001", "rbxassetid://140439462501251" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "DL Buckle Glam Boots",
		Aliases = { "Buckle Glam Boots" },
		Render = { "rbxassetid://140281596639058", "rbxassetid://124091398364759" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "DL Buckle Glam Dress",
		Aliases = { "Buckle Glam Dress" },
		Render = { "rbxassetid://131287983501074", "rbxassetid://111444057205603" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "DL Cyber Bodysuit",
		Aliases = { "Cyber Bodysuit" },
		Render = { "rbxassetid://78034331280482", "rbxassetid://92928401842787" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "DL Cyber Bodysuit Bottoms",
		Aliases = { "Cyber Bodysuit Bottoms" },
		Render = { "rbxassetid://80477807769158", "rbxassetid://123109993256131" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "DL DTI Bag",
		Aliases = { "DTI Bag" },
		Render = { "rbxassetid://102084492827422", "rbxassetid://127628547528885" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "DL Long Wavy Hair",
		Aliases = { "Long Wavy Hair" },
		Render = { "rbxassetid://129004515366874", "rbxassetid://102367221088475" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			Subtype = parentModule.Type.Hair,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "DL Midnight Muse Dress",
		Aliases = { "Midnight Muse Dress" },
		Render = { "rbxassetid://76409357111489", "rbxassetid://98308651101999" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "DL Midnight Muse Headband",
		Aliases = { "Midnight Muse Headband" },
		Render = { "rbxassetid://95287740220808", "rbxassetid://135941851489884" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "DL Midnight Muse Scarf",
		Aliases = { "Midnight Muse Scarf" },
		Render = { "rbxassetid://125619267050325", "rbxassetid://131262511829521" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "DL Midnight Muse Shoes",
		Aliases = { "Midnight Muse Shoes" },
		Render = { "rbxassetid://110553618362250", "rbxassetid://82555984989621" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "DL Nocturnal Gala Corsage",
		Aliases = { "Nocturnal Gala Corsage" },
		Render = { "rbxassetid://74578347393140", "rbxassetid://82533060791386" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "DL Nocturnal Gala Dress",
		Aliases = { "Nocturnal Gala Dress" },
		Render = { "rbxassetid://116170833677023", "rbxassetid://90049674678448" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "DL Nocturnal Gala Necklace",
		Aliases = { "Nocturnal Gala Necklace" },
		Render = { "rbxassetid://74143113651714", "rbxassetid://94548630019693" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "DL Golden Bloom Nails",
		Aliases = { "Golden Bloom Nails" },
		Render = { "rbxassetid://110200850226346", "rbxassetid://130184284408501" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "S26 Octopus Squishy",
		Aliases = { "Octopus Squishy" },
		Render = { "rbxassetid://98562622614798", "rbxassetid://91129248159306" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "S26 Music Player",
		Aliases = { "Music Player" },
		Render = { "rbxassetid://78513748992274", "rbxassetid://129651737826907" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "S26 Boombox",
		Aliases = { "Boombox" },
		Render = { "rbxassetid://95214672764445", "rbxassetid://105430502383715" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "S26 Racer Bodysuit",
		Aliases = { "Racer Bodysuit" },
		Render = { "rbxassetid://95902542466490", "rbxassetid://76185922939760" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "S26 Racer Shoes",
		Aliases = { "Racer Shoes" },
		Render = { "rbxassetid://88783695732568", "rbxassetid://117294601734258" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "S26 Floral Crochet Top",
		Aliases = { "Floral Crochet Top" },
		Render = { "rbxassetid://87583385217117", "rbxassetid://128200439073719" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "S26 Fringe Necklace",
		Aliases = { "Romantic Fringe Necklace" },
		Render = { "rbxassetid://118439091267853", "rbxassetid://131860889498699" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "S26 Fringe Pants",
		Aliases = { "Romantic Fringe Pants" },
		Render = { "rbxassetid://119113532341428", "rbxassetid://111030542217362" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "S26 Fringe Top",
		Aliases = { "Romantic Fringe Top" },
		Render = { "rbxassetid://82119767168572", "rbxassetid://105248195029426" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "S26 Fringe Heels",
		Aliases = { "Romantic Fringe Heels" },
		Render = { "rbxassetid://136951788815001", "rbxassetid://96249455468666" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Shoes }
		}
	}),
	parentModule.new({
		Name = "S26 Surfer Studded Jorts",
		Aliases = { "Surfer Studded Jorts" },
		Render = { "rbxassetid://100206781583241", "rbxassetid://132365780281909" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "S26 Surfer Torn Tank",
		Aliases = { "Surfer Torn Tank" },
		Render = { "rbxassetid://121123655829027", "rbxassetid://99006453166977" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "S26 Nights Earrings",
		Aliases = { "Summer Nights Earrings" },
		Render = { "rbxassetid://123916924611186", "rbxassetid://108749632112509" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "S26 Nights Necklace",
		Aliases = { "Summer Nights Necklace" },
		Render = { "rbxassetid://130502587416804", "rbxassetid://90474725893078" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "S26 Carnival Headpieace",
		Aliases = { "Carnival Headpieace" },
		Render = { "rbxassetid://113809084362779", "rbxassetid://126208858865251" },
		Category = parentModule.Category.Currency,
		Metadata = {
			LayoutOrder = 101,
			ClothingType = { clothingTypes.HatsHeadAccessories },
			Currency = "Flowers",
			Price = 2000
		}
	}),
	parentModule.new({
		Name = "S26 Carnival Top",
		Aliases = { "Carnival Top" },
		Render = { "rbxassetid://110143373738824", "rbxassetid://113184531399085" },
		Category = parentModule.Category.Currency,
		Metadata = {
			LayoutOrder = 101,
			ClothingType = { clothingTypes.Tops },
			Currency = "Flowers",
			Price = 2000
		}
	}),
	parentModule.new({
		Name = "S26 Carnival Shorts",
		Aliases = { "Carnival Shorts" },
		Render = { "rbxassetid://74001641022230", "rbxassetid://117931268293232" },
		Category = parentModule.Category.Currency,
		Metadata = {
			LayoutOrder = 101,
			ClothingType = { clothingTypes.Pants },
			Currency = "Flowers",
			Price = 1800
		}
	}),
	parentModule.new({
		Name = "S26 Carnival Heels",
		Aliases = { "Carnival Heels" },
		Render = { "rbxassetid://89295826320479", "rbxassetid://84593649095735" },
		Category = parentModule.Category.Currency,
		Metadata = {
			LayoutOrder = 101,
			ClothingType = { clothingTypes.Shoes },
			Currency = "Flowers",
			Price = 1500
		}
	}),
	parentModule.new({
		Name = "S26 Nomad Sandals",
		Aliases = { "Nomad Sandals" },
		Render = { "rbxassetid://98165236059859", "rbxassetid://81130200601615" },
		Category = parentModule.Category.Currency,
		Metadata = {
			LayoutOrder = 100,
			ClothingType = { clothingTypes.Shoes },
			Currency = "Flowers",
			Price = 1000
		}
	}),
	parentModule.new({
		Name = "S26 Nomad Necklace",
		Aliases = { "Nomad Necklace" },
		Render = { "rbxassetid://81522203470929", "rbxassetid://106490456528989" },
		Category = parentModule.Category.Currency,
		Metadata = {
			LayoutOrder = 100,
			ClothingType = { clothingTypes.OtherAccessories },
			Currency = "Flowers",
			Price = 300
		}
	}),
	parentModule.new({
		Name = "S26 Nomad Fury Top",
		Aliases = { "Nomad Fury Top" },
		Render = { "rbxassetid://77036045197049", "rbxassetid://75138714127813" },
		Category = parentModule.Category.Currency,
		Metadata = {
			LayoutOrder = 100,
			ClothingType = { clothingTypes.Tops },
			Currency = "Flowers",
			Price = 1500
		}
	}),
	parentModule.new({
		Name = "S26 Nomad Jeans",
		Aliases = { "Nomad Jeans" },
		Render = { "rbxassetid://82399486192651", "rbxassetid://129327315553941" },
		Category = parentModule.Category.Currency,
		Metadata = {
			LayoutOrder = 100,
			ClothingType = { clothingTypes.Pants },
			Currency = "Flowers",
			Price = 2000
		}
	}),
	parentModule.new({
		Name = "Tropical Shoes",
		Render = { "rbxassetid://98007408125824", "rbxassetid://81016815638199" },
		Category = parentModule.Category.Currency,
		Metadata = {
			LayoutOrder = 99,
			ClothingType = { clothingTypes.Shoes },
			Currency = "Flowers",
			Price = 250
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Tropical Skirt",
		Render = { "rbxassetid://131376556255484", "rbxassetid://92079860167935" },
		Category = parentModule.Category.Currency,
		Metadata = {
			LayoutOrder = 99,
			ClothingType = { clothingTypes.Skirts },
			Currency = "Flowers",
			Price = 250
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "Tropical Top",
		Render = { "rbxassetid://135207296687148", "rbxassetid://116721441962902" },
		Category = parentModule.Category.Currency,
		Metadata = {
			LayoutOrder = 99,
			ClothingType = { clothingTypes.Tops },
			Currency = "Flowers",
			Price = 400
		},
		Type = parentModule.Type.Clothing
	}),
	parentModule.new({
		Name = "S26 Summer Sun Top",
		Aliases = { "Summer Sun Top" },
		Render = { "rbxassetid://115618241986680", "rbxassetid://100073530119301" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 2500,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "S26 Summer Sun Shorts",
		Aliases = { "Summer Sun Shorts" },
		Render = { "rbxassetid://73879177424904", "rbxassetid://128848374715713" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1300,
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "S26 Summer Sun Bandana",
		Aliases = { "Summer Sun Bandana" },
		Render = { "rbxassetid://123758789037568", "rbxassetid://113274567993537" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 900,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "S26 Summer Sun Glasses",
		Aliases = { "Summer Sun Glasses" },
		Render = { "rbxassetid://134357996606163", "rbxassetid://130554564180802" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 900,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "S26 Luxury Resort Dress",
		Aliases = { "Luxury Resort Dress" },
		Render = { "rbxassetid://140682139474587", "rbxassetid://137721309490762" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 3200,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "S26 Luxury Resort Necklace",
		Aliases = { "Luxury Resort Necklace" },
		Render = { "rbxassetid://114607576944405", "rbxassetid://125810382512738" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 800,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "S26 Luxury Resort Earrings",
		Aliases = { "Luxury Resort Earrings" },
		Render = { "rbxassetid://120520787747041", "rbxassetid://136494175570164" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1200,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "S26 Luxury Resort Bag",
		Aliases = { "Luxury Resort Bag" },
		Render = { "rbxassetid://123865122294386", "rbxassetid://133282666104294" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1800,
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "S26 Flouncy Top",
		Aliases = { "Fringe n Flouncy Top" },
		Render = { "rbxassetid://100787066972967", "rbxassetid://139443892957969" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 2250,
			ClothingType = { clothingTypes.Tops }
		}
	}),
	parentModule.new({
		Name = "S26 Flouncy Pants",
		Aliases = { "Fringe n Flouncy Pants" },
		Render = { "rbxassetid://85071067529041", "rbxassetid://130049731113133" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1900,
			ClothingType = { clothingTypes.Pants }
		}
	}),
	parentModule.new({
		Name = "S26 Flouncy Bandana",
		Aliases = { "Fringe n Flouncy Bandana" },
		Render = { "rbxassetid://120513704242501", "rbxassetid://92590580438376" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 450,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "S26 Flouncy Bag",
		Aliases = { "Fringe n Flouncy Bag" },
		Render = { "rbxassetid://73216985645096", "rbxassetid://122935670174072" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1500,
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "S26 Racer Bag",
		Aliases = { "Racer Bag" },
		Render = { "rbxassetid://117055764915655", "rbxassetid://135865423390810" },
		Category = parentModule.Category.Currency,
		Metadata = {
			WeeklyRotation = true,
			Price = 1500,
			ClothingType = { clothingTypes.Bags }
		}
	}),
	parentModule.new({
		Name = "Moonlight Necklace",
		Aliases = { "Moonlight Necklace" },
		Render = { "rbxassetid://137716438005040", "rbxassetid://74579246768626" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.LuxuryDress.GamepassId,
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Moonlight Earrings",
		Aliases = { "Moonlight Earrings" },
		Render = { "rbxassetid://135079876398491", "rbxassetid://139908317288217" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.LuxuryDress.GamepassId,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Moonlight Butterfly",
		Aliases = { "Moonlight Butterfly" },
		Render = { "rbxassetid://100671512810051", "rbxassetid://102204704875477" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.LuxuryDress.GamepassId,
			ClothingType = { clothingTypes.HatsHeadAccessories }
		}
	}),
	parentModule.new({
		Name = "Moonlight Dress",
		Aliases = { "Moonlight Dress" },
		Render = { "rbxassetid://129492023318891", "rbxassetid://111119111104084" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.LuxuryDress.GamepassId,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Moonlight Armlet",
		Aliases = { "Moonlight Armlet" },
		Render = { "rbxassetid://91366868058826", "rbxassetid://112036588960513" },
		Category = parentModule.Category.Robux,
		Metadata = {
			Gamepass = RobuxSets.LuxuryDress.GamepassId,
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "Trident",
		Aliases = { "Trident of the Shells" },
		Render = { "rbxassetid://104630121957107", "rbxassetid://105613194753158" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "10B Cake Dress",
		Aliases = { "Cake Dress" },
		Render = { "rbxassetid://111685896184913", "rbxassetid://79080734059178" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.Dresses }
		}
	}),
	parentModule.new({
		Name = "10B Heart Fork",
		Aliases = { "Heart Fork" },
		Render = { "rbxassetid://74299037637527", "rbxassetid://129049241698075" },
		Category = parentModule.Category.Codes,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "10B Cake",
		Aliases = { "Cake" },
		Render = { "rbxassetid://114989439210602", "rbxassetid://108766815560893" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Pearly Top",
		Aliases = { "Pearly Top", "RDC Pearly Top" },
		Render = { "rbxassetid://93410559567975", "rbxassetid://140471607250783" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	}),
	parentModule.new({
		Name = "Lana's Nail Polish",
		Aliases = { "Lana's Nail Polish", "Lots of Nail Polish" },
		Render = { "rbxassetid://107084779532605", "rbxassetid://85837704919509" },
		Category = parentModule.Category.Rewards,
		Metadata = {
			ClothingType = { clothingTypes.OtherAccessories }
		}
	})
}

for _, v in Clothing do
	v.Type = parentModule.Type.Clothing
end

return Clothing