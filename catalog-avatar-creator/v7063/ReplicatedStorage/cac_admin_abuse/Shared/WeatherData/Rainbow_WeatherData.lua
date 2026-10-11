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

local RainbowWeatherData = {
	DisplayName = "Rainbow",
	Description = "Vibrant rainbows arch across the sky, turning the world into a cartoon wonderland.",
	Priority = 5,
	AtmosphereData = {
		Color = Color3.fromRGB(150, 210, 255),
		Decay = Color3.fromRGB(255, 150, 200),
		Density = 0.08,
		Glare = 0.4,
		Haze = 0
	},
	CloudsData = { Color = Color3.fromRGB(255, 248, 255), Cover = 0.35, Density = 0.65 },
	ColorCorrectionData = {
		Brightness = 0.12,
		Contrast = 0.25,
		Saturation = 1,
		TintColor = Color3.fromRGB(255, 245, 230)
	},
	LightingData = {
		Ambient = Color3.fromRGB(180, 140, 90),
		Brightness = 3.5,
		ClockTime = 13,
		ColorShift_Bottom = Color3.fromRGB(110, 230, 80),
		ColorShift_Top = Color3.fromRGB(255, 215, 90),
		EnvironmentDiffuseScale = 1,
		EnvironmentSpecularScale = 0.9,
		OutdoorAmbient = Color3.fromRGB(90, 155, 255)
	},
	SunRaysData = { Intensity = 0.35, Spread = 1 },
	OnStart = OnServerStart,
	OnStop = OnClientStop
}
table.freeze(RainbowWeatherData)
return RainbowWeatherData