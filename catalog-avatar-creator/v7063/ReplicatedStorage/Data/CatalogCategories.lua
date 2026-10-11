local CatalogCategories = {
	Inventory = {
		LayoutOrder = -1003,
		Subcategories = {
			{
				DisplayName = "All",
				ItemsList = "InventoryAll",
				LoadedViaOtherSubCategories = true,
				AssetTypes = Enum.AvatarAssetType:GetEnumItems()
			},
			{
				DisplayName = "Accessories (All)",
				ItemsList = "InventoryAccessories",
				LoadedViaOtherSubCategories = true,
				AssetTypes = {
					Enum.AvatarAssetType.Hat,
					Enum.AvatarAssetType.BackAccessory,
					Enum.AvatarAssetType.NeckAccessory,
					Enum.AvatarAssetType.FrontAccessory,
					Enum.AvatarAssetType.FaceAccessory,
					Enum.AvatarAssetType.WaistAccessory,
					Enum.AvatarAssetType.ShoulderAccessory,
					Enum.AvatarAssetType.Gear
				}
			},
			{
				DisplayName = "Clothing (Classic)",
				ItemsList = "InventoryClassicClothing",
				LoadedViaOtherSubCategories = true,
				AssetTypes = { Enum.AvatarAssetType.Shirt, Enum.AvatarAssetType.Pants, Enum.AvatarAssetType.TShirt }
			},
			{
				DisplayName = "Clothing (Layered)",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				ItemsList = "InventoryLayeredClothing",
				LoadedViaOtherSubCategories = true,
				AssetTypes = {
					Enum.AvatarAssetType.TShirtAccessory,
					Enum.AvatarAssetType.ShirtAccessory,
					Enum.AvatarAssetType.PantsAccessory,
					Enum.AvatarAssetType.JacketAccessory,
					Enum.AvatarAssetType.SweaterAccessory,
					Enum.AvatarAssetType.ShortsAccessory,
					Enum.AvatarAssetType.LeftShoeAccessory,
					Enum.AvatarAssetType.RightShoeAccessory,
					Enum.AvatarAssetType.DressSkirtAccessory
				}
			},
			{
				DisplayName = "Hair",
				ItemsList = "InventoryHair",
				AssetTypes = { Enum.AvatarAssetType.HairAccessory }
			},
			{
				DisplayName = "Faces",
				ItemsList = "InventoryFaces",
				ExtraButtons = { "ToggleStaticFacialAnimation" },
				AssetTypes = {
					Enum.AvatarAssetType.Face,
					Enum.AvatarAssetType.Head,
					Enum.AvatarAssetType.DynamicHead,
					Enum.AvatarAssetType.MoodAnimation
				}
			},
			{
				DisplayName = "Shirt",
				ItemsList = "InventoryShirt",
				AssetTypes = { Enum.AvatarAssetType.Shirt }
			},
			{
				DisplayName = "Pants",
				ItemsList = "InventoryPants",
				AssetTypes = { Enum.AvatarAssetType.Pants }
			},
			{
				DisplayName = "T-Shirt",
				ItemsList = "InventoryTShirt",
				AssetTypes = { Enum.AvatarAssetType.TShirt }
			},
			{
				DisplayName = "Hat",
				ItemsList = "InventoryHat",
				AssetTypes = { Enum.AvatarAssetType.Hat }
			},
			{
				DisplayName = "Back",
				ItemsList = "InventoryBackAccessory",
				AssetTypes = { Enum.AvatarAssetType.BackAccessory }
			},
			{
				DisplayName = "Neck",
				ItemsList = "InventoryNeckAccessory",
				AssetTypes = { Enum.AvatarAssetType.NeckAccessory }
			},
			{
				DisplayName = "Front",
				ItemsList = "InventoryFrontAccessory",
				AssetTypes = { Enum.AvatarAssetType.FrontAccessory }
			},
			{
				DisplayName = "Face",
				ItemsList = "InventoryFaceAccessory",
				AssetTypes = { Enum.AvatarAssetType.FaceAccessory }
			},
			{
				DisplayName = "Waist",
				ItemsList = "InventoryWaistAccessory",
				AssetTypes = { Enum.AvatarAssetType.WaistAccessory }
			},
			{
				DisplayName = "Shoulder",
				ItemsList = "InventoryShoulderAccessory",
				AssetTypes = { Enum.AvatarAssetType.ShoulderAccessory }
			},
			{
				DisplayName = "Gear",
				ItemsList = "InventoryGears",
				AssetTypes = { Enum.AvatarAssetType.Gear }
			},
			{
				DisplayName = "Shirts",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				ItemsList = "InventoryShirtAccessory",
				AssetTypes = { Enum.AvatarAssetType.ShirtAccessory }
			},
			{
				DisplayName = "Pants",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				ItemsList = "InventoryPantsAccessory",
				AssetTypes = { Enum.AvatarAssetType.PantsAccessory }
			},
			{
				DisplayName = "Jackets",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				ItemsList = "InventoryJacketAccessory",
				AssetTypes = { Enum.AvatarAssetType.JacketAccessory }
			},
			{
				DisplayName = "Sweaters",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				ItemsList = "InventorySweaterAccessory",
				AssetTypes = { Enum.AvatarAssetType.SweaterAccessory }
			},
			{
				DisplayName = "Shorts",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				ItemsList = "InventoryShortsAccessory",
				AssetTypes = { Enum.AvatarAssetType.ShortsAccessory }
			},
			{
				DisplayName = "Shoes",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				ItemsList = "InventoryShoeAccessories",
				AssetTypes = { Enum.AvatarAssetType.LeftShoeAccessory, Enum.AvatarAssetType.RightShoeAccessory }
			},
			{
				DisplayName = "Skirts",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				ItemsList = "InventoryDressSkirtAccessory",
				AssetTypes = { Enum.AvatarAssetType.DressSkirtAccessory }
			},
			{
				DisplayName = "Body Parts",
				ItemsList = "InventoryBodyParts",
				AssetTypes = {
					Enum.AvatarAssetType.Torso,
					Enum.AvatarAssetType.LeftArm,
					Enum.AvatarAssetType.LeftLeg,
					Enum.AvatarAssetType.RightArm,
					Enum.AvatarAssetType.RightLeg,
					Enum.AvatarAssetType.Head
				}
			},
			{
				DisplayName = "Animations",
				ItemsList = "InventoryAnimations",
				AssetTypes = {
					Enum.AvatarAssetType.RunAnimation,
					Enum.AvatarAssetType.FallAnimation,
					Enum.AvatarAssetType.IdleAnimation,
					Enum.AvatarAssetType.JumpAnimation,
					Enum.AvatarAssetType.SwimAnimation,
					Enum.AvatarAssetType.WalkAnimation,
					Enum.AvatarAssetType.ClimbAnimation
				}
			},
			{
				DisplayName = "Emotes",
				ItemsList = "InventoryEmotes",
				AssetTypes = { Enum.AvatarAssetType.EmoteAnimation }
			}
		},
		FirstSelection = "All",
		Color = Color3.fromRGB(170, 255, 255)
	},
	Recent = {
		LayoutOrder = -1002,
		Subcategories = {
			{ DisplayName = "All", ItemsList = "RecentItems" }
		},
		FirstSelection = "All"
	},
	Combos = {
		LayoutOrder = -1001,
		Subcategories = {
			{ DisplayName = "All", TargetFrame = "Combos" }
		},
		FirstSelection = "All"
	},
	Favorites = {
		LayoutOrder = -1000,
		Subcategories = {
			{
				DisplayName = "All",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "AllFavorites",
				AssetTypes = Enum.AvatarAssetType:GetEnumItems(),
				BundleTypes = Enum.BundleType:GetEnumItems()
			},
			{
				DisplayName = "Accessories (All)",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteAccessories",
				AssetTypes = {
					Enum.AvatarAssetType.Hat,
					Enum.AvatarAssetType.BackAccessory,
					Enum.AvatarAssetType.NeckAccessory,
					Enum.AvatarAssetType.FrontAccessory,
					Enum.AvatarAssetType.FaceAccessory,
					Enum.AvatarAssetType.WaistAccessory,
					Enum.AvatarAssetType.ShoulderAccessory,
					Enum.AvatarAssetType.Gear
				}
			},
			{
				DisplayName = "Clothing (Classic)",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteClassicClothing",
				AssetTypes = { Enum.AvatarAssetType.Shirt, Enum.AvatarAssetType.Pants, Enum.AvatarAssetType.TShirt }
			},
			{
				DisplayName = "Clothing (Layered)",
				ExtraButtons = { "ImportRobloxFavorites", "ChangeLayeredItemsOrder" },
				ItemsList = "FavoriteLayeredClothing",
				AssetTypes = {
					Enum.AvatarAssetType.TShirtAccessory,
					Enum.AvatarAssetType.ShirtAccessory,
					Enum.AvatarAssetType.PantsAccessory,
					Enum.AvatarAssetType.JacketAccessory,
					Enum.AvatarAssetType.SweaterAccessory,
					Enum.AvatarAssetType.ShortsAccessory,
					Enum.AvatarAssetType.LeftShoeAccessory,
					Enum.AvatarAssetType.RightShoeAccessory,
					Enum.AvatarAssetType.DressSkirtAccessory
				}
			},
			{
				DisplayName = "Hair",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteHair",
				AssetTypes = { Enum.AvatarAssetType.HairAccessory }
			},
			{
				DisplayName = "Faces",
				ExtraButtons = { "ImportRobloxFavorites", "ToggleStaticFacialAnimation" },
				ItemsList = "FavoriteFaces",
				AssetTypes = {
					Enum.AvatarAssetType.Head,
					Enum.AvatarAssetType.DynamicHead,
					Enum.AvatarAssetType.MoodAnimation,
					Enum.AvatarAssetType.Face
				},
				BundleTypes = { Enum.BundleType.DynamicHead }
			},
			{
				DisplayName = "Shirt",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteShirt",
				AssetTypes = { Enum.AvatarAssetType.Shirt }
			},
			{
				DisplayName = "Pants",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoritePants",
				AssetTypes = { Enum.AvatarAssetType.Pants }
			},
			{
				DisplayName = "T-Shirt",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteTShirt",
				AssetTypes = { Enum.AvatarAssetType.TShirt }
			},
			{
				DisplayName = "Hat",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteHat",
				AssetTypes = { Enum.AvatarAssetType.Hat }
			},
			{
				DisplayName = "Back",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteBackAccessory",
				AssetTypes = { Enum.AvatarAssetType.BackAccessory }
			},
			{
				DisplayName = "Neck",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteNeckAccessory",
				AssetTypes = { Enum.AvatarAssetType.NeckAccessory }
			},
			{
				DisplayName = "Front",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteFrontAccessory",
				AssetTypes = { Enum.AvatarAssetType.FrontAccessory }
			},
			{
				DisplayName = "Face",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteFaceAccessory",
				AssetTypes = { Enum.AvatarAssetType.FaceAccessory }
			},
			{
				DisplayName = "Waist",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteWaistAccessory",
				AssetTypes = { Enum.AvatarAssetType.WaistAccessory }
			},
			{
				DisplayName = "Shoulder",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteShoulderAccessory",
				AssetTypes = { Enum.AvatarAssetType.ShoulderAccessory }
			},
			{
				DisplayName = "Gear",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteGears",
				AssetTypes = { Enum.AvatarAssetType.Gear }
			},
			{
				DisplayName = "Shirts",
				ExtraButtons = { "ImportRobloxFavorites", "ChangeLayeredItemsOrder" },
				ItemsList = "FavoriteShirtAccessory",
				AssetTypes = { Enum.AvatarAssetType.ShirtAccessory }
			},
			{
				DisplayName = "Pants",
				ExtraButtons = { "ImportRobloxFavorites", "ChangeLayeredItemsOrder" },
				ItemsList = "FavoritePantsAccessory",
				AssetTypes = { Enum.AvatarAssetType.PantsAccessory }
			},
			{
				DisplayName = "Jackets",
				ExtraButtons = { "ImportRobloxFavorites", "ChangeLayeredItemsOrder" },
				ItemsList = "FavoriteJacketAccessory",
				AssetTypes = { Enum.AvatarAssetType.JacketAccessory }
			},
			{
				DisplayName = "Sweaters",
				ExtraButtons = { "ImportRobloxFavorites", "ChangeLayeredItemsOrder" },
				ItemsList = "FavoriteSweaterAccessory",
				AssetTypes = { Enum.AvatarAssetType.SweaterAccessory }
			},
			{
				DisplayName = "Shorts",
				ExtraButtons = { "ImportRobloxFavorites", "ChangeLayeredItemsOrder" },
				ItemsList = "FavoriteShortsAccessory",
				AssetTypes = { Enum.AvatarAssetType.ShortsAccessory }
			},
			{
				DisplayName = "Shoes",
				ExtraButtons = { "ImportRobloxFavorites", "ChangeLayeredItemsOrder" },
				ItemsList = "FavoriteShoeAccessories",
				AssetTypes = { Enum.AvatarAssetType.LeftShoeAccessory, Enum.AvatarAssetType.RightShoeAccessory },
				BundleTypes = { Enum.BundleType.Shoes }
			},
			{
				DisplayName = "Skirts",
				ExtraButtons = { "ImportRobloxFavorites", "ChangeLayeredItemsOrder" },
				ItemsList = "FavoriteDressSkirtAccessory",
				AssetTypes = { Enum.AvatarAssetType.DressSkirtAccessory }
			},
			{
				DisplayName = "Body Parts",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteBodyParts",
				AssetTypes = {
					Enum.AvatarAssetType.Torso,
					Enum.AvatarAssetType.LeftArm,
					Enum.AvatarAssetType.LeftLeg,
					Enum.AvatarAssetType.RightArm,
					Enum.AvatarAssetType.RightLeg,
					Enum.AvatarAssetType.Head
				},
				BundleTypes = {
					Enum.BundleType.BodyParts,
					Enum.BundleType.DynamicHeadAvatar,
					Enum.BundleType.DynamicHead
				}
			},
			{
				DisplayName = "Animations",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteAnimations",
				AssetTypes = {
					Enum.AvatarAssetType.RunAnimation,
					Enum.AvatarAssetType.FallAnimation,
					Enum.AvatarAssetType.IdleAnimation,
					Enum.AvatarAssetType.JumpAnimation,
					Enum.AvatarAssetType.SwimAnimation,
					Enum.AvatarAssetType.WalkAnimation,
					Enum.AvatarAssetType.ClimbAnimation
				},
				BundleTypes = { Enum.BundleType.Animations }
			},
			{
				DisplayName = "Emotes",
				ExtraButtons = { "ImportRobloxFavorites" },
				ItemsList = "FavoriteEmotes",
				AssetTypes = { Enum.AvatarAssetType.EmoteAnimation }
			}
		},
		FirstSelection = "All",
		Color = Color3.fromRGB(246, 183, 2)
	},
	Halloween = {
		LayoutOrder = -10,
		Subcategories = {
			{
				DisplayName = "All",
				SearchParams = { SearchKeyword = ",Halloween" }
			},
			{
				DisplayName = "Accessories",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.Hat,
						Enum.AvatarAssetType.FaceAccessory,
						Enum.AvatarAssetType.NeckAccessory,
						Enum.AvatarAssetType.ShoulderAccessory,
						Enum.AvatarAssetType.FrontAccessory,
						Enum.AvatarAssetType.BackAccessory,
						Enum.AvatarAssetType.WaistAccessory,
						Enum.AvatarAssetType.EyebrowAccessory,
						Enum.AvatarAssetType.EyelashAccessory
					},
					SearchKeyword = ",Halloween"
				}
			},
			{
				DisplayName = "Hair",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.HairAccessory },
					SearchKeyword = ",Halloween"
				}
			},
			{
				DisplayName = "2D Clothing",
				SearchParams = {
					IncludeOffSale = false,
					AssetTypes = { Enum.AvatarAssetType.Shirt, Enum.AvatarAssetType.Pants },
					SearchKeyword = ",Halloween"
				}
			},
			{
				DisplayName = "3D Clothing",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.TShirtAccessory,
						Enum.AvatarAssetType.ShirtAccessory,
						Enum.AvatarAssetType.PantsAccessory,
						Enum.AvatarAssetType.JacketAccessory,
						Enum.AvatarAssetType.SweaterAccessory,
						Enum.AvatarAssetType.ShortsAccessory,
						Enum.AvatarAssetType.LeftShoeAccessory,
						Enum.AvatarAssetType.RightShoeAccessory,
						Enum.AvatarAssetType.DressSkirtAccessory
					},
					SearchKeyword = ",Halloween"
				}
			}
		},
		FirstSelection = "All",
		Color = Color3.fromRGB(255, 103, 38),
		SubColor = Color3.fromRGB(167, 108, 255),
		VisibilityCriteria = function()
			local v = os.date("*t")
			return v.month == 10 and v.day >= 7 or v.month == 11 and v.day <= 1
		end,
		AssetButtonStyle = "Halloween"
	},
	Christmas = {
		LayoutOrder = -10,
		Subcategories = {
			{
				DisplayName = "All",
				SearchParams = { SearchKeyword = ",Christmas" }
			},
			{
				DisplayName = "Accessories",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.Hat,
						Enum.AvatarAssetType.FaceAccessory,
						Enum.AvatarAssetType.NeckAccessory,
						Enum.AvatarAssetType.ShoulderAccessory,
						Enum.AvatarAssetType.FrontAccessory,
						Enum.AvatarAssetType.BackAccessory,
						Enum.AvatarAssetType.WaistAccessory,
						Enum.AvatarAssetType.EyebrowAccessory,
						Enum.AvatarAssetType.EyelashAccessory
					},
					SearchKeyword = ",Christmas"
				}
			},
			{
				DisplayName = "2D Clothing",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.Shirt, Enum.AvatarAssetType.Pants },
					SearchKeyword = ",Christmas"
				}
			},
			{
				DisplayName = "3D Clothing",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.TShirtAccessory,
						Enum.AvatarAssetType.ShirtAccessory,
						Enum.AvatarAssetType.PantsAccessory,
						Enum.AvatarAssetType.JacketAccessory,
						Enum.AvatarAssetType.SweaterAccessory,
						Enum.AvatarAssetType.ShortsAccessory,
						Enum.AvatarAssetType.LeftShoeAccessory,
						Enum.AvatarAssetType.RightShoeAccessory,
						Enum.AvatarAssetType.DressSkirtAccessory
					},
					SearchKeyword = ",Christmas"
				}
			},
			{
				DisplayName = "Hair",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.HairAccessory },
					SearchKeyword = ",Christmas"
				}
			}
		},
		FirstSelection = "All",
		Color = Color3.fromRGB(0, 170, 0),
		SubColor = Color3.fromRGB(255, 60, 60),
		VisibilityCriteria = function()
			if os.time() >= 1701386264 and os.time() <= 1701472664 then
				return true
			end

			local v = os.date("*t")
			return v.month == 12 and v.day >= 7
		end,
		AssetButtonStyle = "Christmas"
	},
	["New Year"] = {
		LayoutOrder = -10,
		Subcategories = {
			{
				DisplayName = "All",
				SearchParams = { SearchKeyword = ",New Year,<YEAR>" }
			},
			{
				DisplayName = "Accessories",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.Hat,
						Enum.AvatarAssetType.FaceAccessory,
						Enum.AvatarAssetType.NeckAccessory,
						Enum.AvatarAssetType.ShoulderAccessory,
						Enum.AvatarAssetType.FrontAccessory,
						Enum.AvatarAssetType.BackAccessory,
						Enum.AvatarAssetType.WaistAccessory,
						Enum.AvatarAssetType.EyebrowAccessory,
						Enum.AvatarAssetType.EyelashAccessory
					},
					SearchKeyword = ",New Year,<YEAR>"
				}
			},
			{
				DisplayName = "Clothing",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.Shirt, Enum.AvatarAssetType.Pants },
					SearchKeyword = ",New Year,<YEAR>"
				}
			}
		},
		FirstSelection = "All",
		Color = Color3.fromRGB(255, 215, 0),
		VisibilityCriteria = function()
			local v = os.date("*t")
			return v.month == 12 and v.day >= 29 or v.month == 1 and v.day <= 2
		end,
		AssetButtonStyle = "NewYear"
	},
	Valentines = {
		LayoutOrder = -10,
		Subcategories = {
			{
				DisplayName = "All",
				SearchParams = { SearchKeyword = ",Valentines" }
			},
			{
				DisplayName = "Accessories",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.Hat,
						Enum.AvatarAssetType.FaceAccessory,
						Enum.AvatarAssetType.NeckAccessory,
						Enum.AvatarAssetType.ShoulderAccessory,
						Enum.AvatarAssetType.FrontAccessory,
						Enum.AvatarAssetType.BackAccessory,
						Enum.AvatarAssetType.WaistAccessory,
						Enum.AvatarAssetType.EyebrowAccessory,
						Enum.AvatarAssetType.EyelashAccessory
					},
					SearchKeyword = ",Valentines"
				}
			},
			{
				DisplayName = "2D Clothing",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.Shirt, Enum.AvatarAssetType.Pants },
					SearchKeyword = ",Valentines"
				}
			},
			{
				DisplayName = "3D Clothing",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.TShirtAccessory,
						Enum.AvatarAssetType.ShirtAccessory,
						Enum.AvatarAssetType.PantsAccessory,
						Enum.AvatarAssetType.JacketAccessory,
						Enum.AvatarAssetType.SweaterAccessory,
						Enum.AvatarAssetType.ShortsAccessory,
						Enum.AvatarAssetType.LeftShoeAccessory,
						Enum.AvatarAssetType.RightShoeAccessory,
						Enum.AvatarAssetType.DressSkirtAccessory
					},
					SearchKeyword = ",Valentines"
				}
			},
			{
				DisplayName = "Hair",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.HairAccessory },
					SearchKeyword = ",Valentines"
				}
			}
		},
		FirstSelection = "All",
		Color = Color3.fromRGB(255, 30, 30),
		VisibilityCriteria = function()
			local v = os.date("*t")
			return v.month == 2 and v.day <= 17
		end,
		AssetButtonStyle = "Valentines"
	},
	["St. Patricks"] = {
		LayoutOrder = -10,
		Subcategories = {
			{
				DisplayName = "All",
				SearchParams = { SearchKeyword = ",St Patricks" }
			},
			{
				DisplayName = "Accessories",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.Hat,
						Enum.AvatarAssetType.FaceAccessory,
						Enum.AvatarAssetType.NeckAccessory,
						Enum.AvatarAssetType.ShoulderAccessory,
						Enum.AvatarAssetType.FrontAccessory,
						Enum.AvatarAssetType.BackAccessory,
						Enum.AvatarAssetType.WaistAccessory,
						Enum.AvatarAssetType.EyebrowAccessory,
						Enum.AvatarAssetType.EyelashAccessory
					},
					SearchKeyword = ",St Patricks"
				}
			},
			{
				DisplayName = "2D Clothing",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.Shirt, Enum.AvatarAssetType.Pants },
					SearchKeyword = ",St Patricks"
				}
			},
			{
				DisplayName = "3D Clothing",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.TShirtAccessory,
						Enum.AvatarAssetType.ShirtAccessory,
						Enum.AvatarAssetType.PantsAccessory,
						Enum.AvatarAssetType.JacketAccessory,
						Enum.AvatarAssetType.SweaterAccessory,
						Enum.AvatarAssetType.ShortsAccessory,
						Enum.AvatarAssetType.LeftShoeAccessory,
						Enum.AvatarAssetType.RightShoeAccessory,
						Enum.AvatarAssetType.DressSkirtAccessory
					},
					SearchKeyword = ",St Patricks"
				}
			},
			{
				DisplayName = "Hair",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.HairAccessory },
					IncludeOffSale = false,
					SearchKeyword = ",St Patricks"
				}
			}
		},
		FirstSelection = "All",
		Color = Color3.fromRGB(0, 170, 0),
		AssetButtonStyle = "StPatricks",
		VisibilityCriteria = function()
			local v = os.date("*t")
			return v.month == 3 and v.day >= 13 and v.day <= 19
		end
	},
	Easter = {
		LayoutOrder = -10,
		Subcategories = {
			{
				DisplayName = "All",
				SearchParams = { SearchKeyword = ",Easter" }
			},
			{
				DisplayName = "Accessories",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.Hat,
						Enum.AvatarAssetType.FaceAccessory,
						Enum.AvatarAssetType.NeckAccessory,
						Enum.AvatarAssetType.ShoulderAccessory,
						Enum.AvatarAssetType.FrontAccessory,
						Enum.AvatarAssetType.BackAccessory,
						Enum.AvatarAssetType.WaistAccessory,
						Enum.AvatarAssetType.EyebrowAccessory,
						Enum.AvatarAssetType.EyelashAccessory
					},
					SearchKeyword = ",Easter"
				}
			},
			{
				DisplayName = "Clothing",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.Shirt,
						Enum.AvatarAssetType.Pants,
						Enum.AvatarAssetType.TShirtAccessory,
						Enum.AvatarAssetType.ShirtAccessory,
						Enum.AvatarAssetType.PantsAccessory,
						Enum.AvatarAssetType.JacketAccessory,
						Enum.AvatarAssetType.SweaterAccessory,
						Enum.AvatarAssetType.ShortsAccessory,
						Enum.AvatarAssetType.LeftShoeAccessory,
						Enum.AvatarAssetType.RightShoeAccessory,
						Enum.AvatarAssetType.DressSkirtAccessory
					},
					SearchKeyword = ",Easter"
				}
			}
		},
		FirstSelection = "All",
		Color = Color3.fromRGB(255, 152, 254),
		SubColor = Color3.fromRGB(149, 219, 231),
		AssetButtonStyle = "Easter",
		VisibilityCriteria = function()
			local v = os.date("*t")
			return v.month == 3 and v.day >= 28 or v.month == 4 and v.day <= 7
		end
	},
	Summer = {
		LayoutOrder = -10,
		Subcategories = {
			{
				DisplayName = "Accessories",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.Hat,
						Enum.AvatarAssetType.FaceAccessory,
						Enum.AvatarAssetType.NeckAccessory,
						Enum.AvatarAssetType.ShoulderAccessory,
						Enum.AvatarAssetType.FrontAccessory,
						Enum.AvatarAssetType.BackAccessory,
						Enum.AvatarAssetType.WaistAccessory,
						Enum.AvatarAssetType.EyebrowAccessory,
						Enum.AvatarAssetType.EyelashAccessory
					},
					SearchKeyword = ",Summer,Beach"
				}
			},
			{
				DisplayName = "2D Clothing",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.Shirt, Enum.AvatarAssetType.Pants },
					SearchKeyword = "Summer"
				}
			},
			{
				DisplayName = "3D Clothing",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.TShirtAccessory,
						Enum.AvatarAssetType.ShirtAccessory,
						Enum.AvatarAssetType.PantsAccessory,
						Enum.AvatarAssetType.JacketAccessory,
						Enum.AvatarAssetType.SweaterAccessory,
						Enum.AvatarAssetType.ShortsAccessory,
						Enum.AvatarAssetType.LeftShoeAccessory,
						Enum.AvatarAssetType.RightShoeAccessory,
						Enum.AvatarAssetType.DressSkirtAccessory
					},
					SearchKeyword = "Summer"
				}
			},
			{
				DisplayName = "Hair",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.HairAccessory },
					SearchKeyword = "Summer"
				}
			}
		},
		FirstSelection = "Accessories",
		Color = Color3.fromRGB(250, 222, 86),
		SubColor = Color3.fromRGB(156, 221, 249),
		AssetButtonStyle = "Summer",
		Invisible = true
	},
	["Unicorn Academy"] = {
		LayoutOrder = -5,
		Subcategories = {
			{
				DisplayName = "All",
				ExtraButtons = { "PaidAdLabel" },
				SearchParams = {
					CreatorName = "Unicorn Academy | UGC",
					IncludeOffSale = false,
					SortType = Enum.CatalogSortType.Bestselling,
					SortAggregation = Enum.CatalogSortAggregation.PastDay
				}
			}
		},
		FirstSelection = "All",
		Color = Color3.fromRGB(167, 116, 255),
		Invisible = false,
		VisibilityCriteria = function()
			if os.time() >= 1725210000 and os.time() <= 1730480400 then
				return true
			end
		end,
		AssetButtonStyle = "UnicornAcademy"
	},
	adidas = {
		LayoutOrder = -1,
		Subcategories = {
			{ DisplayName = "All" }
		},
		FirstSelection = "All",
		VisibilityCriteria = function()
			return false
		end,
		NonFunctionalButton = true
	},
	Featured = {
		LayoutOrder = 0,
		Subcategories = {
			{
				DisplayName = "All",
				SearchParams = { CategoryFilter = Enum.CatalogCategoryFilter.Featured }
			},
			{
				DisplayName = "Free",
				SearchParams = {
					CategoryFilter = Enum.CatalogCategoryFilter.Featured,
					MaxPrice = 0
				}
			}
		},
		FirstSelection = "All"
	},
	Accessories = {
		LayoutOrder = 10,
		Subcategories = {
			{
				DisplayName = "All",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.Hat,
						Enum.AvatarAssetType.FaceAccessory,
						Enum.AvatarAssetType.NeckAccessory,
						Enum.AvatarAssetType.ShoulderAccessory,
						Enum.AvatarAssetType.FrontAccessory,
						Enum.AvatarAssetType.BackAccessory,
						Enum.AvatarAssetType.WaistAccessory,
						Enum.AvatarAssetType.Gear
					}
				}
			},
			{
				DisplayName = "Free",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.Hat,
						Enum.AvatarAssetType.FaceAccessory,
						Enum.AvatarAssetType.NeckAccessory,
						Enum.AvatarAssetType.ShoulderAccessory,
						Enum.AvatarAssetType.FrontAccessory,
						Enum.AvatarAssetType.BackAccessory,
						Enum.AvatarAssetType.WaistAccessory,
						Enum.AvatarAssetType.Gear
					},
					MaxPrice = 0
				}
			},
			{
				DisplayName = "Hat",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.Hat }
				}
			},
			{
				DisplayName = "Face",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.FaceAccessory }
				}
			},
			{
				DisplayName = "Neck",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.NeckAccessory }
				}
			},
			{
				DisplayName = "Shoulder",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.ShoulderAccessory }
				}
			},
			{
				DisplayName = "Front",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.FrontAccessory }
				}
			},
			{
				DisplayName = "Back",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.BackAccessory }
				}
			},
			{
				DisplayName = "Waist",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.WaistAccessory }
				}
			},
			{
				DisplayName = "Handheld",
				SearchParams = {
					SearchKeyword = ",Handheld,Holdable",
					AssetTypes = {
						Enum.AvatarAssetType.ShoulderAccessory,
						Enum.AvatarAssetType.TShirtAccessory,
						Enum.AvatarAssetType.ShirtAccessory,
						Enum.AvatarAssetType.PantsAccessory,
						Enum.AvatarAssetType.JacketAccessory,
						Enum.AvatarAssetType.SweaterAccessory,
						Enum.AvatarAssetType.ShortsAccessory,
						Enum.AvatarAssetType.LeftShoeAccessory,
						Enum.AvatarAssetType.RightShoeAccessory,
						Enum.AvatarAssetType.DressSkirtAccessory
					}
				}
			},
			{
				DisplayName = "Effects",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.FaceAccessory,
						Enum.AvatarAssetType.Hat,
						Enum.AvatarAssetType.FrontAccessory,
						Enum.AvatarAssetType.BackAccessory,
						Enum.AvatarAssetType.NeckAccessory,
						Enum.AvatarAssetType.ShoulderAccessory,
						Enum.AvatarAssetType.WaistAccessory
					},
					SearchKeyword = ",Filter,Aura,Confetti,Sparkles"
				}
			}
		},
		FirstSelection = "All"
	},
	Hair = {
		LayoutOrder = 11,
		Subcategories = {
			{
				DisplayName = "All Hair",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.HairAccessory }
				}
			},
			{
				DisplayName = "Free",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.HairAccessory },
					MaxPrice = 0
				}
			},
			{
				DisplayName = "Bangs",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.FaceAccessory },
					SearchKeyword = "Hair Bangs"
				}
			},
			{
				DisplayName = "Extensions",
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.Hat,
						Enum.AvatarAssetType.FaceAccessory,
						Enum.AvatarAssetType.FrontAccessory,
						Enum.AvatarAssetType.BackAccessory,
						Enum.AvatarAssetType.NeckAccessory,
						Enum.AvatarAssetType.ShoulderAccessory,
						Enum.AvatarAssetType.WaistAccessory
					},
					SearchKeyword = ",Extensions"
				}
			}
		},
		FirstSelection = "All Hair"
	},
	Clothing = {
		LayoutOrder = 20,
		Subcategories = {
			{
				DisplayName = "Classic T-Shirts",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.TShirt }
				}
			},
			{
				DisplayName = "Classic Shirts",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.Shirt }
				}
			},
			{
				DisplayName = "Classic Pants",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.Pants }
				}
			},
			{
				DisplayName = "Classic",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.Shirt, Enum.AvatarAssetType.Pants, Enum.AvatarAssetType.TShirt }
				}
			},
			{
				DisplayName = "All",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.TShirtAccessory,
						Enum.AvatarAssetType.ShirtAccessory,
						Enum.AvatarAssetType.PantsAccessory,
						Enum.AvatarAssetType.JacketAccessory,
						Enum.AvatarAssetType.SweaterAccessory,
						Enum.AvatarAssetType.ShortsAccessory,
						Enum.AvatarAssetType.LeftShoeAccessory,
						Enum.AvatarAssetType.RightShoeAccessory,
						Enum.AvatarAssetType.DressSkirtAccessory,
						Enum.AvatarAssetType.Shirt,
						Enum.AvatarAssetType.Pants,
						Enum.AvatarAssetType.TShirt
					}
				}
			},
			{
				DisplayName = "Free",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.TShirtAccessory,
						Enum.AvatarAssetType.ShirtAccessory,
						Enum.AvatarAssetType.PantsAccessory,
						Enum.AvatarAssetType.JacketAccessory,
						Enum.AvatarAssetType.SweaterAccessory,
						Enum.AvatarAssetType.ShortsAccessory,
						Enum.AvatarAssetType.LeftShoeAccessory,
						Enum.AvatarAssetType.RightShoeAccessory,
						Enum.AvatarAssetType.DressSkirtAccessory,
						Enum.AvatarAssetType.Shirt,
						Enum.AvatarAssetType.Pants,
						Enum.AvatarAssetType.TShirt
					},
					MaxPrice = 0
				}
			},
			{
				DisplayName = "Layered",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.TShirtAccessory,
						Enum.AvatarAssetType.ShirtAccessory,
						Enum.AvatarAssetType.PantsAccessory,
						Enum.AvatarAssetType.JacketAccessory,
						Enum.AvatarAssetType.SweaterAccessory,
						Enum.AvatarAssetType.ShortsAccessory,
						Enum.AvatarAssetType.LeftShoeAccessory,
						Enum.AvatarAssetType.RightShoeAccessory,
						Enum.AvatarAssetType.DressSkirtAccessory
					}
				}
			},
			{
				DisplayName = "T-Shirts",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.TShirtAccessory }
				}
			},
			{
				DisplayName = "Pants",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.PantsAccessory }
				}
			},
			{
				DisplayName = "Jackets",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.JacketAccessory }
				}
			},
			{
				DisplayName = "Shirts",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.ShirtAccessory }
				}
			},
			{
				DisplayName = "Sweaters",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.SweaterAccessory }
				}
			},
			{
				DisplayName = "Shorts",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.ShortsAccessory }
				}
			},
			{
				DisplayName = "Dress/Skirts",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.DressSkirtAccessory }
				}
			},
			{
				DisplayName = "Shoes",
				ExtraButtons = { "ChangeLayeredItemsOrder" },
				SearchParams = {
					BundleTypes = { Enum.BundleType.Shoes }
				}
			}
		},
		FirstSelection = "All"
	},
	Faces = {
		LayoutOrder = 30,
		Subcategories = {
			{
				DisplayName = "All",
				SearchParams = {
					BundleTypes = { Enum.BundleType.DynamicHead }
				},
				ExtraButtons = { "ToggleStaticFacialAnimation" }
			},
			{
				DisplayName = "Free",
				SearchParams = {
					BundleTypes = { Enum.BundleType.DynamicHead },
					MaxPrice = 0
				},
				ExtraButtons = { "ToggleStaticFacialAnimation" }
			},
			{
				DisplayName = "Head Shapes",
				TargetFrame = "HeadShapes",
				ExtraButtons = { "ShowUnownedHeadShapesToggle" }
			}
		},
		FirstSelection = "All"
	},
	Animations = {
		LayoutOrder = 50,
		Subcategories = {
			{
				DisplayName = "All",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.EmoteAnimation },
					BundleTypes = { Enum.BundleType.Animations }
				}
			},
			{
				DisplayName = "Anim Packs",
				SearchParams = {
					BundleTypes = { Enum.BundleType.Animations }
				}
			},
			{
				DisplayName = "Emotes",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.EmoteAnimation }
				}
			}
		},
		FirstSelection = "All"
	},
	Body = {
		LayoutOrder = 60,
		Subcategories = {
			{ DisplayName = "Colors", TargetFrame = "BodyColors" },
			{ DisplayName = "Scale", TargetFrame = "BodyScale" },
			{
				DisplayName = "Faces",
				ExtraButtons = { "ToggleStaticFacialAnimation" },
				SearchParams = {
					BundleTypes = { Enum.BundleType.DynamicHead }
				}
			},
			{
				DisplayName = "Head Shapes",
				TargetFrame = "HeadShapes",
				ExtraButtons = { "ShowUnownedHeadShapesToggle" }
			},
			{
				DisplayName = "Torso",
				SearchParams = {
					SortType = Enum.CatalogSortType.MostFavorited,
					AssetTypes = { Enum.AvatarAssetType.Torso }
				}
			},
			{
				DisplayName = "Arms",
				SearchParams = {
					SortType = Enum.CatalogSortType.MostFavorited,
					AssetTypes = { Enum.AvatarAssetType.LeftArm, Enum.AvatarAssetType.RightArm }
				}
			},
			{
				DisplayName = "Legs",
				SearchParams = {
					SortType = Enum.CatalogSortType.MostFavorited,
					AssetTypes = { Enum.AvatarAssetType.LeftLeg, Enum.AvatarAssetType.RightLeg }
				}
			}
		},
		FirstSelection = "Colors"
	},
	Characters = {
		LayoutOrder = 70,
		Subcategories = {
			{
				DisplayName = "All",
				SearchParams = {
					BundleTypes = { Enum.BundleType.BodyParts }
				}
			},
			{
				DisplayName = "Free",
				SearchParams = {
					BundleTypes = { Enum.BundleType.BodyParts },
					MaxPrice = 0
				}
			}
		},
		FirstSelection = "All"
	},
	Backgrounds = {
		LayoutOrder = 72,
		Subcategories = {
			{
				DisplayName = "All",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.AvatarBackground }
				}
			}
		}
	},
	Makeup = {
		LayoutOrder = 75,
		Subcategories = {
			{
				DisplayName = "All",
				ExtraButtons = { "ChangeMakeupOrder" },
				SearchParams = {
					AssetTypes = {
						Enum.AvatarAssetType.EyeMakeup,
						Enum.AvatarAssetType.LipMakeup,
						Enum.AvatarAssetType.FaceMakeup,
						Enum.AvatarAssetType.EyebrowAccessory,
						Enum.AvatarAssetType.EyebrowAccessory
					}
				}
			},
			{
				DisplayName = "Eyes",
				ExtraButtons = { "ChangeMakeupOrder" },
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.EyeMakeup }
				}
			},
			{
				DisplayName = "Lips",
				ExtraButtons = { "ChangeMakeupOrder" },
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.LipMakeup }
				}
			},
			{
				DisplayName = "Face",
				ExtraButtons = { "ChangeMakeupOrder" },
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.FaceMakeup }
				}
			},
			{
				DisplayName = "Eyelashes",
				ExtraButtons = { "ChangeMakeupOrder" },
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.EyelashAccessory }
				}
			},
			{
				DisplayName = "Eyebrows",
				ExtraButtons = { "ChangeMakeupOrder" },
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.EyebrowAccessory }
				}
			}
		},
		FirstSelection = "All"
	},
	Collectibles = {
		LayoutOrder = 80,
		Subcategories = {
			{
				DisplayName = "All",
				SearchParams = { SalesTypeFilter = Enum.SalesTypeFilter.Collectibles }
			},
			{
				DisplayName = "Accessories",
				SearchParams = {
					SalesTypeFilter = Enum.SalesTypeFilter.Collectibles,
					AssetTypes = {
						Enum.AvatarAssetType.Hat,
						Enum.AvatarAssetType.HairAccessory,
						Enum.AvatarAssetType.FaceAccessory,
						Enum.AvatarAssetType.NeckAccessory,
						Enum.AvatarAssetType.ShoulderAccessory,
						Enum.AvatarAssetType.FrontAccessory,
						Enum.AvatarAssetType.BackAccessory,
						Enum.AvatarAssetType.WaistAccessory,
						Enum.AvatarAssetType.EyebrowAccessory,
						Enum.AvatarAssetType.EyelashAccessory
					}
				}
			},
			{
				DisplayName = "Faces",
				SearchParams = {
					SalesTypeFilter = Enum.SalesTypeFilter.Collectibles,
					AssetTypes = { Enum.AvatarAssetType.Face },
					BundleTypes = { Enum.BundleType.DynamicHead }
				}
			}
		},
		FirstSelection = "All"
	},
	Gear = {
		LayoutOrder = 90,
		Subcategories = {
			{
				DisplayName = "All",
				SearchParams = {
					AssetTypes = { Enum.AvatarAssetType.Gear }
				}
			},
			{ DisplayName = "In-Game", TargetFrame = "InGameTools" }
		},
		FirstSelection = "All"
	}
}
local v = os.date("%Y", os.time() + 2592000)

for _, v2 in pairs(CatalogCategories) do
	for _, subcategory in pairs(v2.Subcategories) do
		if not (subcategory.SearchParams and subcategory.SearchParams.SearchKeyword and string.match(
			subcategory.SearchParams.SearchKeyword,
			"<YEAR>"
		)) then
			continue
		end

		subcategory.SearchParams.SearchKeyword = string.gsub(subcategory.SearchParams.SearchKeyword, "<YEAR>", v)
	end
end

return CatalogCategories