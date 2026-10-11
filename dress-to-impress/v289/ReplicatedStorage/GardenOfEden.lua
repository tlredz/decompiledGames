return {
	Lighting = {
		ClockTime = 0,
		ColorShift_Bottom = Color3.fromRGB(75, 49, 31),
		FogColor = Color3.fromRGB(192, 192, 192),
		FogEnd = 100000,
		FogStart = 0,
		EnvironmentDiffuseScale = 0.2070000022649765,
		EnvironmentSpecularScale = 1,
		ExposureCompensation = -0.75,
		GeographicLatitude = -46.03200149536133,
		Ambient = Color3.fromRGB(107, 139, 89),
		OutdoorAmbient = Color3.fromRGB(34, 95, 17),
		ShadowSoftness = 1,
		Brightness = 2.4000000953674316,
		ColorShift_Top = Color3.fromRGB(23, 112, 48),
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
		Density = 0.7680000066757202,
		Offset = 0,
		Name = "Atmosphere",
		Color = Color3.fromRGB(96, 132, 85),
		Decay = Color3.fromRGB(90, 54, 46),
		Glare = 5,
		Haze = 4.460000038146973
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