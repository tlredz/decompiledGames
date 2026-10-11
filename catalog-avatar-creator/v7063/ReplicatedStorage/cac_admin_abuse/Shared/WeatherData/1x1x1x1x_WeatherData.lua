local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
require("@Assets")
require("@Shared/Types")
local isServer = RunService:IsServer()

local function OnServerStart(_)
	print("Server started weather effect")
end

local function OnServerStop(_)
	print("Server stopped weather effect")
end

local function OnClientStart(_)
	print("Client started weather effect")
end

local function OnClientStop(_)
	print("Client stopped weather effect")
end

if not isServer then
	OnServerStart = OnClientStart
end

if isServer then
	OnClientStop = OnServerStop
end

local _1x1x1x1xWeatherData = {
	DisplayName = "1x1x1x1x",
	Description = "A surreal weather effect that distorts reality and confuses players.",
	WeatherCycleData = { SelectionWeight = 5, Duration = NumberRange.new(120, 300) },
	Priority = 1,
	SkyboxData = {
		Priority = 1,
		MoonAngularSize = 11,
		MoonTextureId = "rbxasset://sky/moon.jpg",
		SkyboxBk = "rbxassetid://13107325341",
		SkyboxDn = "rbxassetid://13107329809",
		SkyboxFt = "rbxassetid://13107334845",
		SkyboxLf = "rbxassetid://13107337703",
		SkyboxRt = "rbxassetid://13107340396",
		SkyboxUp = "rbxassetid://13107344387",
		SkyboxOrientation = vector.create(0, 0, 0),
		StarCount = 3000,
		SunAngularSize = 21,
		SunTextureId = "rbxasset://sky/sun.jpg"
	},
	AtmosphereData = {
		Color = Color3.fromRGB(214, 69, 69),
		Decay = Color3.fromRGB(238, 108, 114),
		Density = 0.45,
		Glare = 0.6,
		Haze = 2.17
	},
	CloudsData = { Color = Color3.fromRGB(223, 82, 187), Cover = 0.8, Density = 1 },
	ColorCorrectionData = {
		Brightness = 0.03,
		Contrast = 0.12,
		Saturation = 0.4,
		TintColor = Color3.fromRGB(255, 149, 149)
	},
	LightingData = {
		Ambient = Color3.fromRGB(0, 0, 0),
		Brightness = 2,
		ClockTime = 0,
		ColorShift_Bottom = Color3.fromRGB(255, 188, 188),
		ColorShift_Top = Color3.fromRGB(209, 209, 209),
		EnvironmentDiffuseScale = 0,
		EnvironmentSpecularScale = 1,
		OutdoorAmbient = Color3.fromRGB(89, 57, 57)
	},
	OnStart = OnServerStart,
	OnStop = OnClientStop
}
table.freeze(_1x1x1x1xWeatherData)
return _1x1x1x1xWeatherData