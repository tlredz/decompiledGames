return {
	Lighting = {
		ClockTime = 11.5,
		ColorShift_Bottom = Color3.fromRGB(10, 42, 75),
		FogColor = Color3.fromRGB(192, 192, 192),
		FogEnd = 100000,
		FogStart = 0,
		EnvironmentDiffuseScale = 1,
		EnvironmentSpecularScale = 1,
		ExposureCompensation = -0.029999999329447746,
		GeographicLatitude = 200,
		Ambient = Color3.fromRGB(33, 114, 200),
		OutdoorAmbient = Color3.fromRGB(120, 84, 63),
		ShadowSoftness = 1,
		Brightness = 2.4000000953674316,
		ColorShift_Top = Color3.fromRGB(151, 215, 255),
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
		Density = 0.6544200000166893,
		Offset = 0,
		Name = "Atmosphere",
		Color = Color3.fromRGB(165, 211, 255),
		Decay = Color3.fromRGB(46, 47, 90),
		Glare = 3.549999952316284,
		Haze = 6.759999990463257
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
				Contrast = 0.125,
				Enabled = true,
				Saturation = 0.25,
				TintColor = Color3.fromRGB(251, 255, 255)
			}
		},
		Camera = {}
	}
}