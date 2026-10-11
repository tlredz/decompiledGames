local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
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

local HeatwaveWeatherData = {
	DisplayName = "Heatwave",
	Description = "Scorching air and dancing mirages sweep across the map.",
	Priority = 6,
	AtmosphereData = {
		Color = Color3.fromRGB(255, 198, 132),
		Decay = Color3.fromRGB(255, 130, 72),
		Density = 0.2,
		Glare = 1.2,
		Haze = 1.8
	},
	CloudsData = { Color = Color3.fromRGB(255, 213, 168), Cover = 0.12, Density = 0.25 },
	ColorCorrectionData = {
		Brightness = 0.05,
		Contrast = 0.08,
		Saturation = 0.22,
		TintColor = Color3.fromRGB(255, 225, 189)
	},
	SunRaysData = { Intensity = 0.15, Spread = 0.2 },
	LightingData = {
		Ambient = Color3.fromRGB(120, 80, 55),
		Brightness = 3.4,
		ClockTime = 14,
		ColorShift_Bottom = Color3.fromRGB(255, 155, 90),
		ColorShift_Top = Color3.fromRGB(255, 218, 176),
		EnvironmentDiffuseScale = 0.3,
		EnvironmentSpecularScale = 0.7,
		OutdoorAmbient = Color3.fromRGB(140, 95, 70)
	},
	OnStart = OnServerStart,
	OnStop = OnClientStop
}
table.freeze(HeatwaveWeatherData)
return HeatwaveWeatherData