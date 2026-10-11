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

local ReverseGravityWeatherData = {
	DisplayName = "ReverseGravity",
	Description = "Gravity inverts and the sky tears open — players drift upward into a cold, starlit void.",
	Priority = 7,
	AtmosphereData = {
		Color = Color3.fromRGB(10, 35, 75),
		Decay = Color3.fromRGB(0, 8, 25),
		Density = 0.05,
		Glare = 0,
		Haze = 0.15
	},
	CloudsData = { Color = Color3.fromRGB(0, 10, 30), Cover = 0, Density = 0 },
	ColorCorrectionData = {
		Brightness = 0.15,
		Contrast = 0.2,
		Saturation = -0.25,
		TintColor = Color3.fromRGB(175, 215, 255)
	},
	LightingData = {
		Ambient = Color3.fromRGB(35, 60, 110),
		Brightness = 1.8,
		ClockTime = 22.8,
		ColorShift_Bottom = Color3.fromRGB(10, 30, 75),
		ColorShift_Top = Color3.fromRGB(20, 45, 100),
		EnvironmentDiffuseScale = 0.5,
		EnvironmentSpecularScale = 0.55,
		OutdoorAmbient = Color3.fromRGB(50, 95, 170)
	},
	BloomData = { Intensity = 0.4, Size = 20, Threshold = 0.85 },
	OnStart = OnServerStart,
	OnStop = OnClientStop
}
table.freeze(ReverseGravityWeatherData)
return ReverseGravityWeatherData