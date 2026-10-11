local RunService = game:GetService("RunService")
assert(RunService:IsClient(), "ClientWeatherBootstrapper must run on the client")
local WeatherClientModule = script:WaitForChild("WeatherClientModule", 10)

if not (WeatherClientModule and WeatherClientModule.Value) then
	error("ClientWeatherBootstrapper: WeatherClientModule reference not found")
end

local value = WeatherClientModule.Value

if not value:IsA("ModuleScript") then
	error("ClientWeatherBootstrapper: WeatherClientModule is not a ModuleScript")
end

local success, result = pcall(require, value)

if not success then
	error("ClientWeatherBootstrapper: Failed to require WeatherClient: " .. tostring(result))
end

print("ClientWeatherBootstrapper: WeatherClient initialized")