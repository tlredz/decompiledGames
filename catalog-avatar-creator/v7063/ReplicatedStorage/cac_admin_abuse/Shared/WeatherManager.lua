local RunService = game:GetService("RunService")
local WeatherManager = {}

if RunService:IsServer() then
	WeatherManager.Server = require(script.Server.WeatherServer)
end

if RunService:IsClient() then
	WeatherManager.Client = require(script.Client.WeatherClient)
end

WeatherManager.WeatherUtil = require(script.Shared.WeatherUtil)
return WeatherManager