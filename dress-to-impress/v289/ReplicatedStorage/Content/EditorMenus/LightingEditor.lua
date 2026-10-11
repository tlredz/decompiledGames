local _ = { Slider = "Slider", ColorPicker = "ColorPicker", Toggle = "Toggle" }
return {
	Lighting = {
		IconSize = UDim2.fromScale(0.694, 0.75),
		Default = true,
		LayoutOrder = 1,
		Icon = "rbxassetid://79558835508321",
		Properties = {
			Ambient = {
				LayoutOrder = 1,
				Type = "ColorPicker",
				Default = Color3.fromRGB(255, 246, 240)
			},
			Brightness = {
				LayoutOrder = 2,
				Alias = "Sun Brightness",
				Type = "Slider",
				Default = 1,
				Decimals = 2,
				Range = NumberRange.new(-0.5, 4)
			},
			ColorShift_Bottom = {
				Alias = "Color Shift (Bottom)",
				LayoutOrder = 3,
				Type = "ColorPicker",
				Default = Color3.fromRGB(255, 246, 240)
			},
			ColorShift_Top = {
				Alias = "Color Shift (Top)",
				LayoutOrder = 4,
				Type = "ColorPicker",
				Default = Color3.fromRGB(255, 246, 240)
			},
			GlobalShadows = {
				Alias = "Global Shadows",
				Type = "Toggle",
				LayoutOrder = 5,
				Default = true
			},
			OutdoorAmbient = {
				Alias = "Outdoor Ambient",
				LayoutOrder = 6,
				Type = "ColorPicker",
				Default = Color3.fromRGB(255, 246, 240)
			},
			ClockTime = {
				LayoutOrder = 7,
				Alias = "Time of Day",
				Type = "Slider",
				Default = 0,
				Range = NumberRange.new(0, 24)
			},
			GeographicLatitude = {
				LayoutOrder = 8,
				Alias = "Latitude",
				Type = "Slider",
				Decimals = 0,
				Default = 100,
				Range = NumberRange.new(0, 360)
			},
			ExposureCompensation = {
				LayoutOrder = 9,
				Alias = "Exposure",
				Type = "Slider",
				Default = 0.16,
				Decimals = 2,
				Range = NumberRange.new(-3, 3)
			}
		}
	},
	ColorCorrection = {
		IconSize = UDim2.fromScale(0.648, 0.606),
		LayoutOrder = 2,
		Alias = "Color Correction",
		Icon = "rbxassetid://85136825491620",
		Properties = {
			Enabled = { Type = "Toggle", LayoutOrder = 1, Default = true },
			Brightness = {
				LayoutOrder = 2,
				Type = "Slider",
				Default = 1,
				Decimals = 2,
				Range = NumberRange.new(-0.5, 0.5),
				Requirement = "Enabled"
			},
			Contrast = {
				LayoutOrder = 3,
				Type = "Slider",
				Default = 0.1,
				Decimals = 2,
				Range = NumberRange.new(-1, 1),
				Requirement = "Enabled"
			},
			Saturation = {
				LayoutOrder = 4,
				Type = "Slider",
				Default = 0.25,
				Decimals = 2,
				Range = NumberRange.new(-1, 1),
				Requirement = "Enabled"
			},
			TintColor = {
				LayoutOrder = 5,
				Alias = "Tint Color",
				Type = "ColorPicker",
				Default = Color3.fromRGB(255, 246, 240),
				Requirement = "Enabled"
			}
		}
	},
	Bloom = {
		IconSize = UDim2.fromScale(0.722, 0.731),
		LayoutOrder = 3,
		Icon = "rbxassetid://81574527445033",
		Properties = {
			Enabled = { Type = "Toggle", LayoutOrder = 1, Default = false },
			Intensity = {
				LayoutOrder = 2,
				Type = "Slider",
				Default = 0.15,
				Decimals = 2,
				Range = NumberRange.new(0, 1),
				Requirement = "Enabled"
			},
			Size = {
				LayoutOrder = 3,
				Type = "Slider",
				Default = 9,
				Decimals = 0,
				Range = NumberRange.new(0, 41),
				Requirement = "Enabled"
			},
			Threshold = {
				LayoutOrder = 4,
				Type = "Slider",
				Default = 1,
				Decimals = 2,
				Range = NumberRange.new(0.8, 4),
				Requirement = "Enabled"
			}
		}
	},
	DepthOfField = {
		IconSize = UDim2.fromScale(0.565, 0.577),
		LayoutOrder = 4,
		Alias = "Depth Of Field",
		Icon = "rbxassetid://94035290958406",
		Properties = {
			Enabled = { Type = "Toggle", LayoutOrder = 1, Default = false },
			FarIntensity = {
				Alias = "Intensity (Far)",
				LayoutOrder = 2,
				Type = "Slider",
				Default = 0.75,
				Decimals = 2,
				Range = NumberRange.new(0, 1),
				Requirement = "Enabled"
			},
			FocusDistance = {
				Alias = "Focus Distance",
				LayoutOrder = 3,
				Type = "Slider",
				Default = 0.05,
				Decimals = 2,
				Range = NumberRange.new(0, 7.5),
				Requirement = "Enabled"
			},
			InFocusRadius = {
				Alias = "Focus Radius",
				LayoutOrder = 4,
				Type = "Slider",
				Default = 10,
				Range = NumberRange.new(0, 25),
				Requirement = "Enabled"
			},
			NearIntensity = {
				Alias = "Intensity (Near)",
				LayoutOrder = 5,
				Type = "Slider",
				Default = 0.75,
				Decimals = 2,
				Range = NumberRange.new(0, 1),
				Requirement = "Enabled"
			}
		}
	},
	Atmosphere = {
		IconSize = UDim2.fromScale(0.787, 0.452),
		LayoutOrder = 5,
		Alias = "Atmosphere",
		Icon = "rbxassetid://107458894283829",
		Properties = {
			Density = {
				LayoutOrder = 1,
				Type = "Slider",
				Default = 0.352,
				Decimals = 2,
				Range = NumberRange.new(0, 1)
			},
			Offset = {
				LayoutOrder = 2,
				Type = "Slider",
				Default = 0,
				Decimals = 2,
				Range = NumberRange.new(0, 1)
			},
			Color = {
				LayoutOrder = 3,
				Type = "ColorPicker",
				Default = Color3.fromRGB(255, 246, 240)
			},
			Decay = {
				LayoutOrder = 4,
				Type = "ColorPicker",
				Default = Color3.fromRGB(255, 246, 240)
			},
			Glare = {
				LayoutOrder = 5,
				Type = "Slider",
				Default = 0,
				Decimals = 2,
				Range = NumberRange.new(0, 3)
			},
			Haze = { LayoutOrder = 6, Type = "Slider", Default = 0, Range = NumberRange.new(0, 10) }
		}
	}
}