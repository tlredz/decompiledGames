local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local parent = script.Parent.Parent.Parent
require("@Packages/Janitor")
local module = require("@Packages/Signal")
local module2 = require("@Packages/T")
local registeredWeather = module.new()
local weatherStarted = module.new()
local weatherStopped = module.new()
local interface = module2.interface({
	Priority = module2.optional(module2.number),
	BlendingSpeed = module2.optional(module2.numberPositive),
	Ambient = module2.optional(module2.Color3),
	Brightness = module2.optional(module2.number),
	ColorShift_Bottom = module2.optional(module2.Color3),
	ColorShift_Top = module2.optional(module2.Color3),
	EnvironmentDiffuseScale = module2.optional(module2.number),
	EnvironmentSpecularScale = module2.optional(module2.number),
	OutdoorAmbient = module2.optional(module2.Color3),
	ShadowSoftness = module2.optional(module2.number),
	ClockTime = module2.optional(module2.number),
	GeographicLatitude = module2.optional(module2.number),
	ExposureCompensation = module2.optional(module2.number)
})
local interface2 = module2.interface({
	Priority = module2.optional(module2.number),
	BlendingSpeed = module2.optional(module2.numberPositive),
	MoonAngularSize = module2.optional(module2.number),
	MoonTextureId = module2.optional(module2.string),
	SkyboxBk = module2.optional(module2.string),
	SkyboxDn = module2.optional(module2.string),
	SkyboxFt = module2.optional(module2.string),
	SkyboxLf = module2.optional(module2.string),
	SkyboxRt = module2.optional(module2.string),
	SkyboxUp = module2.optional(module2.string),
	SkyboxOrientation = module2.optional(module2.Vector3),
	StarCount = module2.optional(module2.number),
	SunAngularSize = module2.optional(module2.number),
	SunTextureId = module2.optional(module2.string)
})
local interface3 = module2.interface({
	Priority = module2.optional(module2.number),
	BlendingSpeed = module2.optional(module2.numberPositive),
	Color = module2.optional(module2.Color3),
	Decay = module2.optional(module2.Color3),
	Density = module2.optional(module2.number),
	Offset = module2.optional(module2.number),
	Glare = module2.optional(module2.number),
	Haze = module2.optional(module2.number)
})
local interface4 = module2.interface({
	Priority = module2.optional(module2.number),
	BlendingSpeed = module2.optional(module2.numberPositive),
	Color = module2.optional(module2.Color3),
	Cover = module2.optional(module2.number),
	Density = module2.optional(module2.number)
})
local interface5 = module2.interface({
	Priority = module2.optional(module2.number),
	BlendingSpeed = module2.optional(module2.numberPositive),
	Intensity = module2.optional(module2.number),
	Size = module2.optional(module2.number),
	Threshold = module2.optional(module2.number)
})
local interface6 = module2.interface({
	Priority = module2.optional(module2.number),
	BlendingSpeed = module2.optional(module2.numberPositive),
	Size = module2.optional(module2.number)
})
local interface7 = module2.interface({
	Priority = module2.optional(module2.number),
	BlendingSpeed = module2.optional(module2.numberPositive),
	Brightness = module2.optional(module2.number),
	Contrast = module2.optional(module2.number),
	Saturation = module2.optional(module2.number),
	TintColor = module2.optional(module2.Color3)
})
local interface8 = module2.interface({
	Priority = module2.optional(module2.number),
	BlendingSpeed = module2.optional(module2.numberPositive),
	FarIntensity = module2.optional(module2.number),
	FocusDistance = module2.optional(module2.number),
	NearIntensity = module2.optional(module2.number),
	InFocusRadius = module2.optional(module2.number)
})
local interface9 = module2.interface({
	Priority = module2.optional(module2.number),
	BlendingSpeed = module2.optional(module2.numberPositive),
	Intensity = module2.optional(module2.number),
	Spread = module2.optional(module2.number)
})
local interface10 = module2.interface({
	SelectionWeight = module2.optional(module2.numberPositive),
	Duration = module2.optional(module2.some(module2.numberPositive, module2.typeof("NumberRange")))
})
return {
	ValidateWeatherData = module2.interface({
		DisplayName = module2.string,
		Description = module2.optional(module2.string),
		BlendingSpeed = module2.optional(module2.numberPositive),
		WeatherCycleData = module2.optional(interface10),
		Priority = module2.optional(module2.number),
		SkyboxData = module2.optional(interface2),
		AtmosphereData = module2.optional(interface3),
		CloudsData = module2.optional(interface4),
		BloomData = module2.optional(interface5),
		BlurData = module2.optional(interface6),
		ColorCorrectionData = module2.optional(interface7),
		DepthOfFieldData = module2.optional(interface8),
		SunRaysData = module2.optional(interface9),
		LightingData = module2.optional(interface),
		OnStart = module2.optional(module2.callback),
		OnStop = module2.optional(module2.callback)
	}),
	RegisteredWeather = registeredWeather,
	WeatherStarted = weatherStarted,
	WeatherStopped = weatherStopped,
	LoadLightingDataFromFolder = function(instance)
		local attributesByAttributeName = {}

		for _, attributeName in pairs(instance:GetAttributes()) do
			attributesByAttributeName[attributeName] = instance:GetAttribute(attributeName)
		end

		return attributesByAttributeName
	end
}