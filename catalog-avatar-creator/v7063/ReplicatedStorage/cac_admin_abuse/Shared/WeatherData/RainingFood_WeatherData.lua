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

local RainingFoodWeatherData = {
	DisplayName = "Raining Food",
	Description = "Food of all kinds rains down from a perfectly sunny cartoon sky.",
	Priority = 4,
	AtmosphereData = {
		Color = Color3.fromRGB(120, 210, 255),
		Decay = Color3.fromRGB(255, 200, 100),
		Density = 0.05,
		Glare = 0.3,
		Haze = 0
	},
	CloudsData = { Color = Color3.fromRGB(255, 252, 240), Cover = 0.55, Density = 0.75 },
	ColorCorrectionData = {
		Brightness = 0.02,
		Contrast = 0.2,
		Saturation = 0.75,
		TintColor = Color3.fromRGB(255, 248, 220)
	},
	LightingData = {
		Ambient = Color3.fromRGB(140, 120, 70),
		Brightness = 2,
		ClockTime = 13,
		ColorShift_Bottom = Color3.fromRGB(80, 180, 55),
		ColorShift_Top = Color3.fromRGB(220, 190, 70),
		EnvironmentDiffuseScale = 0.85,
		EnvironmentSpecularScale = 0.6,
		OutdoorAmbient = Color3.fromRGB(90, 150, 220)
	},
	SunRaysData = { Intensity = 0.15, Spread = 0.8 },
	OnStart = OnServerStart,
	OnStop = OnClientStop
}
table.freeze(RainingFoodWeatherData)
return RainingFoodWeatherData