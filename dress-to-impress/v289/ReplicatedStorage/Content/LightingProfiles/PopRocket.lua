return {
	DepthOfField = {
		Enabled = true,
		FarIntensity = 0.05,
		FocusDistance = 0,
		InFocusRadius = 30,
		NearIntensity = 0.4
	},
	ColorCorrection = {
		Enabled = true,
		Saturation = 0.65,
		Contrast = 0.2,
		TintColor = Color3.fromRGB(210, 170, 255),
		Brightness = 0.05
	},
	Atmosphere = {
		Density = 0.35,
		Offset = 0.1,
		Color = Color3.fromRGB(180, 100, 255),
		Glare = 3.5,
		Haze = 0.9,
		Decay = Color3.fromRGB(80, 40, 140)
	},
	Lighting = {
		ExposureCompensation = 0.35,
		ColorShift_Bottom = Color3.fromRGB(255, 80, 180),
		GlobalShadows = true,
		GeographicLatitude = 195,
		Ambient = Color3.fromRGB(130, 60, 200),
		OutdoorAmbient = Color3.fromRGB(30, 10, 60),
		Brightness = 1.5,
		ColorShift_Top = Color3.fromRGB(200, 80, 255),
		ClockTime = 21.5
	},
	Bloom = { Enabled = true, Threshold = 0.9, Intensity = 0.85, Size = 24 }
}