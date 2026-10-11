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

local IceAgeWeatherData = {
	DisplayName = "Ice Age",
	Description = "A raging blizzard blankets the world in snow and ice.",
	Priority = 5,
	AtmosphereData = {
		Color = Color3.fromRGB(185, 210, 235),
		Decay = Color3.fromRGB(100, 130, 165),
		Density = 0.55,
		Glare = 0,
		Haze = 3.8
	},
	CloudsData = { Color = Color3.fromRGB(160, 170, 180), Cover = 0.98, Density = 1 },
	ColorCorrectionData = {
		Brightness = -0.05,
		Contrast = 0.2,
		Saturation = -0.5,
		TintColor = Color3.fromRGB(210, 225, 255)
	},
	LightingData = {
		Ambient = Color3.fromRGB(130, 145, 165),
		Brightness = 1.5,
		ClockTime = 13,
		ColorShift_Bottom = Color3.fromRGB(140, 165, 200),
		ColorShift_Top = Color3.fromRGB(200, 215, 235),
		EnvironmentDiffuseScale = 1,
		EnvironmentSpecularScale = 0,
		OutdoorAmbient = Color3.fromRGB(130, 145, 175)
	},
	OnStart = OnServerStart,
	OnStop = OnClientStop
}
table.freeze(IceAgeWeatherData)
return IceAgeWeatherData