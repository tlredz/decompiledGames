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

local ChocolateRainWeatherData = {
	DisplayName = "Chocolate Rain",
	Description = "Sticky chocolate milk pours from the sky, covering the map.",
	Priority = 4,
	AtmosphereData = {
		Color = Color3.fromRGB(255, 210, 140),
		Decay = Color3.fromRGB(255, 180, 100),
		Density = 0.1,
		Glare = 0.5,
		Haze = 0.5
	},
	CloudsData = { Color = Color3.fromRGB(255, 220, 160), Cover = 0.5, Density = 0.6 },
	ColorCorrectionData = {
		Brightness = 0.04,
		Contrast = 0.2,
		Saturation = 0.8,
		TintColor = Color3.fromRGB(255, 235, 200)
	},
	LightingData = {
		Ambient = Color3.fromRGB(170, 130, 70),
		Brightness = 2.2,
		ClockTime = 13,
		ColorShift_Bottom = Color3.fromRGB(180, 120, 50),
		ColorShift_Top = Color3.fromRGB(230, 195, 100),
		EnvironmentDiffuseScale = 0.85,
		EnvironmentSpecularScale = 0.6,
		OutdoorAmbient = Color3.fromRGB(170, 140, 80)
	},
	OnStart = OnServerStart,
	OnStop = OnClientStop
}
table.freeze(ChocolateRainWeatherData)
return ChocolateRainWeatherData