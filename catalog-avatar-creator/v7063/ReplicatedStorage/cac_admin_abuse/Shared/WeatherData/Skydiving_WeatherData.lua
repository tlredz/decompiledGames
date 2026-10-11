local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
require("@Shared/Types")

local function OnServerStart(_) end

local function OnServerStop(_) end

local function OnClientStart(_) end

local function OnClientStop(_) end

local RunService = game:GetService("RunService")
local isServer = RunService:IsServer()

if not isServer then
	OnServerStart = OnClientStart
end

if isServer then
	OnClientStop = OnServerStop
end

local SkydivingWeatherData = {
	DisplayName = "Skydiving",
	Description = "A clear sunny day with scattered clouds — perfect skydiving weather.",
	Priority = 3,
	LightingData = {
		ClockTime = 13,
		Brightness = 2,
		Ambient = Color3.fromRGB(60, 60, 80),
		OutdoorAmbient = Color3.fromRGB(120, 130, 150),
		EnvironmentDiffuseScale = 1,
		EnvironmentSpecularScale = 0.8
	},
	AtmosphereData = {
		Color = Color3.fromRGB(199, 220, 255),
		Decay = Color3.fromRGB(100, 140, 200),
		Density = 0.1,
		Glare = 0.15,
		Haze = 0
	},
	CloudsData = { Color = Color3.fromRGB(240, 240, 255), Cover = 0.8, Density = 1 },
	ColorCorrectionData = {
		Brightness = 0.05,
		Contrast = 0.1,
		Saturation = 0.1,
		TintColor = Color3.fromRGB(255, 250, 240)
	},
	SunRaysData = { Intensity = 0.25, Spread = 1 },
	OnStart = OnServerStart,
	OnStop = OnClientStop
}
table.freeze(SkydivingWeatherData)
return SkydivingWeatherData