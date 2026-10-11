local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local NukeWeatherData = {
	DisplayName = "Nuke",
	Description = "A grey, hazy post-nuclear warzone atmosphere.",
	Priority = 8,
	AtmosphereData = {
		Color = Color3.fromRGB(130, 110, 90),
		Decay = Color3.fromRGB(80, 65, 50),
		Density = 0.28,
		Offset = 0.05,
		Glare = 0.1,
		Haze = 1.4
	},
	CloudsData = { Color = Color3.fromRGB(100, 90, 80), Cover = 0.9, Density = 0.85 },
	ColorCorrectionData = {
		Brightness = -0.02,
		Contrast = 0.15,
		Saturation = -0.55,
		TintColor = Color3.fromRGB(220, 205, 185)
	},
	LightingData = {
		Ambient = Color3.fromRGB(80, 70, 60),
		Brightness = 2,
		ClockTime = 10,
		ColorShift_Bottom = Color3.fromRGB(90, 75, 55),
		ColorShift_Top = Color3.fromRGB(140, 120, 95),
		EnvironmentDiffuseScale = 0.7,
		EnvironmentSpecularScale = 0.3,
		OutdoorAmbient = Color3.fromRGB(100, 85, 65)
	}
}
table.freeze(NukeWeatherData)
return NukeWeatherData