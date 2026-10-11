return {
	Lighting = {
		ClockTime = 0,
		ColorShift_Bottom = Color3.fromRGB(75, 72, 61),
		FogColor = Color3.fromRGB(192, 192, 192),
		FogEnd = 100000,
		FogStart = 0,
		EnvironmentDiffuseScale = 0.6489999890327454,
		EnvironmentSpecularScale = 1,
		ExposureCompensation = 0.17000000178813934,
		GeographicLatitude = 360,
		Ambient = Color3.fromRGB(103, 0, 0),
		OutdoorAmbient = Color3.fromRGB(48, 46, 45),
		ShadowSoftness = 1,
		Brightness = 2.859999895095825,
		ColorShift_Top = Color3.fromRGB(112, 96, 93),
		GlobalShadows = true
	},
	Sky = {
		CelestialBodiesShown = true,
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
		Color = Color3.fromRGB(77, 67, 60),
		Decay = Color3.fromRGB(0, 0, 0),
		Glare = 2.380000114440918,
		Haze = 2.259999990463257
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