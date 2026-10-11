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

local FakeBanWeatherData = {
	DisplayName = "FakeBan",
	Description = "A dark reddish dusk with crimson haze blanketing the sky.",
	Priority = 9,
	AtmosphereData = {
		Color = Color3.fromRGB(210, 90, 70),
		Decay = Color3.fromRGB(170, 65, 50),
		Density = 0.25,
		Glare = 0.25,
		Haze = 1
	},
	CloudsData = { Color = Color3.fromRGB(160, 55, 45), Cover = 0.7, Density = 0.75 },
	ColorCorrectionData = {
		Brightness = 0.02,
		Contrast = 0.1,
		Saturation = -0.1,
		TintColor = Color3.fromRGB(255, 175, 165)
	},
	LightingData = {
		Ambient = Color3.fromRGB(130, 55, 45),
		Brightness = 1.8,
		ClockTime = 18,
		ColorShift_Bottom = Color3.fromRGB(160, 60, 50),
		ColorShift_Top = Color3.fromRGB(200, 80, 65),
		EnvironmentDiffuseScale = 0.7,
		EnvironmentSpecularScale = 0.45,
		OutdoorAmbient = Color3.fromRGB(150, 60, 50)
	},
	OnStart = OnServerStart,
	OnStop = OnClientStop
}
table.freeze(FakeBanWeatherData)
return FakeBanWeatherData