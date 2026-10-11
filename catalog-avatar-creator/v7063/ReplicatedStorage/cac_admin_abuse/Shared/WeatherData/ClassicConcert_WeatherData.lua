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

local ClassicConcertWeatherData = {
	DisplayName = "ClassicConcert",
	Description = "ClassicConcert description goes here.",
	Priority = 1,
	AtmosphereData = {
		Color = Color3.fromRGB(50, 135, 175),
		Decay = Color3.fromRGB(27, 58, 76),
		Density = 0.2,
		Glare = 0.5,
		Haze = 2
	},
	CloudsData = { Color = Color3.fromRGB(255, 255, 255), Cover = 0, Density = 0 },
	ColorCorrectionData = {
		Brightness = -0.2,
		Contrast = 0.3,
		Saturation = 0.3,
		TintColor = Color3.fromRGB(255, 160, 60)
	},
	SkyboxData = {
		Priority = 1,
		MoonAngularSize = 11,
		CelestialBodiesShown = false,
		MoonTextureId = "",
		SkyboxBk = "http://www.roblox.com/asset/?id=10799637340",
		SkyboxDn = "http://www.roblox.com/asset/?id=10799641199",
		SkyboxFt = "http://www.roblox.com/asset/?id=10799637340",
		SkyboxLf = "http://www.roblox.com/asset/?id=10799637340",
		SkyboxRt = "http://www.roblox.com/asset/?id=10799637340",
		SkyboxUp = "http://www.roblox.com/asset/?id=10799639107",
		SkyboxOrientation = vector.create(0, 0, 0),
		StarCount = 3000,
		SunAngularSize = 21,
		SunTextureId = ""
	},
	LightingData = {
		Ambient = Color3.fromRGB(235, 235, 235),
		Brightness = 3,
		ClockTime = 5,
		ColorShift_Bottom = Color3.fromRGB(76, 83, 212),
		ColorShift_Top = Color3.fromRGB(133, 46, 255),
		EnvironmentDiffuseScale = 1,
		EnvironmentSpecularScale = 0,
		OutdoorAmbient = Color3.fromRGB(62, 18, 194)
	},
	SunRaysData = { Intensity = 0.01, Spread = 0.1 },
	OnStart = OnServerStart,
	OnStop = OnClientStop
}
table.freeze(ClassicConcertWeatherData)
return ClassicConcertWeatherData