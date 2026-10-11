local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
require("@Shared/Types")
local isServer = RunService:IsServer()

local function OnServerStart(_) end

local function OnServerStop(_) end

local function OnClientStart(_) end

local function OnClientStop(_) end

if not isServer then
	OnServerStart = OnClientStart
end

if isServer then
	OnClientStop = OnServerStop
end

local SolarflareWeatherData = {
	DisplayName = "Solarflare",
	Description = "Solar radiation scorches the sky amber-red as fireballs rain down from above.",
	Priority = 7,
	AtmosphereData = {
		Color = Color3.fromRGB(200, 80, 15),
		Decay = Color3.fromRGB(100, 30, 5),
		Density = 0.45,
		Glare = 0.25,
		Haze = 1.8
	},
	CloudsData = { Color = Color3.fromRGB(70, 30, 10), Cover = 0.8, Density = 0.9 },
	ColorCorrectionData = {
		Brightness = -0.2,
		Contrast = 0.3,
		Saturation = 0.3,
		TintColor = Color3.fromRGB(255, 160, 60)
	},
	LightingData = {
		Ambient = Color3.fromRGB(40, 18, 6),
		Brightness = 0.8,
		ClockTime = 14,
		ColorShift_Bottom = Color3.fromRGB(100, 40, 8),
		ColorShift_Top = Color3.fromRGB(180, 80, 20),
		EnvironmentDiffuseScale = 0.5,
		EnvironmentSpecularScale = 0.7,
		OutdoorAmbient = Color3.fromRGB(50, 22, 8)
	},
	SunRaysData = { Intensity = 0.4, Spread = 0.9 },
	OnStart = OnServerStart,
	OnStop = OnClientStop
}
table.freeze(SolarflareWeatherData)
return SolarflareWeatherData