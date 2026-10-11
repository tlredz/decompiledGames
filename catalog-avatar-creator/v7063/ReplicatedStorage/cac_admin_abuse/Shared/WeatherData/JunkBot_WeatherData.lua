local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local JunkBotWeatherData = {
	DisplayName = "Wasteland",
	Description = "A scorching post-apocalyptic desert choked with dust and heat.",
	Priority = 6,
	AtmosphereData = {
		Color = Color3.fromRGB(195, 145, 80),
		Decay = Color3.fromRGB(120, 80, 40),
		Density = 0.45,
		Offset = 0.1,
		Glare = 1.5,
		Haze = 2.8
	},
	CloudsData = { Color = Color3.fromRGB(185, 135, 70), Cover = 0.25, Density = 0.4 },
	ColorCorrectionData = {
		Brightness = 0.04,
		Contrast = 0.3,
		Saturation = -0.25,
		TintColor = Color3.fromRGB(255, 215, 160)
	},
	LightingData = {
		Ambient = Color3.fromRGB(135, 100, 65),
		Brightness = 3.5,
		ClockTime = 12,
		ColorShift_Bottom = Color3.fromRGB(165, 115, 60),
		ColorShift_Top = Color3.fromRGB(210, 155, 80),
		EnvironmentDiffuseScale = 0.55,
		EnvironmentSpecularScale = 0.85,
		OutdoorAmbient = Color3.fromRGB(155, 115, 70)
	},
	SunRaysData = { Intensity = 0.35, Spread = 0.45 }
}
table.freeze(JunkBotWeatherData)
return JunkBotWeatherData