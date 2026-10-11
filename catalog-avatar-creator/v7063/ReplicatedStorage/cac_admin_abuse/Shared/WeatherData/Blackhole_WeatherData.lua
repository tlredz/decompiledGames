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

local BlackholeWeatherData = {
	DisplayName = "Blackhole",
	Description = "A gravitational singularity has opened in the sky — the universe goes dark.",
	Priority = 10,
	AtmosphereData = {
		Color = Color3.fromRGB(55, 10, 80),
		Decay = Color3.fromRGB(10, 0, 20),
		Density = 0.08,
		Glare = 0,
		Haze = 0.5
	},
	CloudsData = { Color = Color3.fromRGB(10, 0, 20), Cover = 0, Density = 0 },
	ColorCorrectionData = {
		Brightness = 0.1,
		Contrast = 0.35,
		Saturation = -0.35,
		TintColor = Color3.fromRGB(185, 155, 255)
	},
	LightingData = {
		Ambient = Color3.fromRGB(0, 0, 0),
		Brightness = 1,
		ClockTime = 6.3,
		ColorShift_Bottom = Color3.fromRGB(30, 5, 55),
		ColorShift_Top = Color3.fromRGB(65, 20, 110),
		EnvironmentDiffuseScale = 0.15,
		EnvironmentSpecularScale = 0.6,
		OutdoorAmbient = Color3.fromRGB(108, 28, 214)
	},
	OnStart = OnServerStart,
	OnStop = OnClientStop
}
table.freeze(BlackholeWeatherData)
return BlackholeWeatherData