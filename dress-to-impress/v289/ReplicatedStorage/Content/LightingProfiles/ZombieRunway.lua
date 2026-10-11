return {
	Lighting = {
		ClockTime = 0,
		ColorShift_Bottom = Color3.fromRGB(53, 44, 75),
		FogColor = Color3.fromRGB(192, 192, 192),
		FogEnd = 100000,
		FogStart = 0,
		EnvironmentDiffuseScale = 1,
		EnvironmentSpecularScale = 1,
		ExposureCompensation = -0.75,
		GeographicLatitude = 41,
		Ambient = Color3.fromRGB(74, 47, 85),
		OutdoorAmbient = Color3.fromRGB(84, 52, 95),
		ShadowSoftness = 1,
		Brightness = 2.4000000953674316,
		ColorShift_Top = Color3.fromRGB(145, 92, 138),
		GlobalShadows = true
	},
	Sky = {
		CelestialBodiesShown = false,
		MoonAngularSize = 15,
		MoonTextureId = "rbxassetid://6994847603",
		SkyboxBk = "rbxassetid://591058823",
		SkyboxDn = "rbxassetid://591059876",
		SkyboxFt = "rbxassetid://591058104",
		SkyboxLf = "rbxassetid://591057861",
		SkyboxRt = "rbxassetid://591057625",
		SkyboxUp = "rbxassetid://591059642",
		StarCount = 3000,
		SunAngularSize = 19,
		SunTextureId = "rbxasset://sky/sun.jpg",
		Name = "Sky"
	},
	Atmosphere = {
		Density = 0.4880000054836273,
		Offset = 0,
		Name = "Atmosphere",
		Color = Color3.fromRGB(122, 90, 132),
		Decay = Color3.fromRGB(88, 74, 90),
		Glare = 2.5299999713897705,
		Haze = 2.299999952316284
	},
	PostEffects = {
		Lighting = {
			BloomEffect = {
				Name = "Bloom",
				Enabled = true,
				Intensity = 0.15000000596046448,
				Size = 9,
				Threshold = 1
			},
			BlurEffect = { Name = "Blur", Enabled = true, Size = 0.5 },
			ColorCorrectionEffect = {
				Name = "ColorCorrection",
				Brightness = 0,
				Contrast = 0.10000000149011612,
				Enabled = true,
				Saturation = 0.25,
				TintColor = Color3.fromRGB(255, 246, 240)
			}
		},
		Camera = {}
	}
}