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

local TsunamiWeatherData = {
	DisplayName = "Tsunami",
	Description = "A catastrophic tidal surge: dense sea fog, heavy overcast skies, and a cold blue-grey light that drains the world of warmth.",
	Priority = 5,
	AtmosphereData = {
		Color = Color3.fromRGB(45, 65, 95),
		Decay = Color3.fromRGB(25, 40, 65),
		Density = 0.25,
		Glare = 0,
		Haze = 1.5
	},
	CloudsData = { Color = Color3.fromRGB(55, 65, 80), Cover = 1, Density = 1 },
	ColorCorrectionData = {
		Brightness = -0.05,
		Contrast = 0.08,
		Saturation = -0.35,
		TintColor = Color3.fromRGB(190, 215, 240)
	},
	LightingData = {
		Ambient = Color3.fromRGB(10, 18, 35),
		Brightness = 1.5,
		ClockTime = 9.5,
		ColorShift_Bottom = Color3.fromRGB(60, 90, 130),
		ColorShift_Top = Color3.fromRGB(130, 155, 185),
		EnvironmentDiffuseScale = 0.5,
		EnvironmentSpecularScale = 0.3,
		OutdoorAmbient = Color3.fromRGB(40, 55, 85)
	},
	OnStart = OnServerStart,
	OnStop = OnClientStop
}
table.freeze(TsunamiWeatherData)
return TsunamiWeatherData