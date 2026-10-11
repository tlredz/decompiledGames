local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
assert(RunService:IsClient(), "WeatherClient can only be required on the client")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local parent = script.Parent.Parent.Parent
local module = require("@Packages/Janitor")
local module2 = require("@Packages/T")
local module3 = require("@Packages/Fusion")
local WeatherUtil = require(parent.WeatherManager.Shared.WeatherUtil)
local RemoteProperty = require(parent.WeatherManager.Networking.RemoteProperty)
local ValidateWeatherData = WeatherUtil.ValidateWeatherData
local RegisteredWeather = WeatherUtil.RegisteredWeather
local WeatherStarted = WeatherUtil.WeatherStarted
local WeatherStopped = WeatherUtil.WeatherStopped
local v = {}
local v2 = {}
local v3 = RemoteProperty.fromServer("WeatherSystem_ActiveWeather")
local v4 = {
	SkyboxData = { parent = Lighting, className = "Sky" },
	AtmosphereData = { parent = Lighting, className = "Atmosphere" },
	BloomData = { parent = Lighting, className = "BloomEffect" },
	BlurData = { parent = Lighting, className = "BlurEffect" },
	ColorCorrectionData = { parent = Lighting, className = "ColorCorrectionEffect" },
	DepthOfFieldData = { parent = Lighting, className = "DepthOfFieldEffect" },
	SunRaysData = { parent = Lighting, className = "SunRaysEffect" },
	CloudsData = { parent = workspace.Terrain, className = "Clouds" }
}
local v5 = {}
local v6 = {}
local v7 = {}
local v8 = {}
local v9 = {}
local v10 = {}
local v11 = {}
local v12 = {}
local v13 = {}
local WeatherClient = {
	RegisteredWeather = RegisteredWeather,
	WeatherStarted = WeatherStarted,
	WeatherStopped = WeatherStopped
}
local v14 = {}

local function trackProperty(object, p, p2)
	local value = object:Value(p[p2])
	table.insert(v14, function()
		value:set(p[p2])
	end)
	return value
end

local function RefreshBaselines() -- 1 equivalent call inferred from this helper
	for _, v15 in v14 do
		v15()
	end
end

local function GenerateDataCategory(scope, items, p)
	local value = scope:Value({})

	local function sortWeatherEffects()
		local v15 = {}

		for k in pairs(v2) do
			table.insert(v15, k)
		end

		table.sort(v15, function(a, b)
			local v16 = v[a]
			local v17 = v[b]
			return (not v16 and 1 or v16[p] and v16[p].Priority or v16.Priority or 1) > (not v17 and 1 or v17[p] and v17[p].Priority or v17.Priority or 1)
		end)
		value:set(v15)
	end

	WeatherStarted:Connect(sortWeatherEffects)
	WeatherStopped:Connect(sortWeatherEffects)
	sortWeatherEffects()

	local function getHighestPriorityProperty(k: string)
		local computed = scope:Computed(function(use)
			local v15 = use(value)
			local item = items[k]

			for _, v16 in v15 do
				local v17 = v[v16]

				if not (v17 and v17[p] and v17[p][k]) then
					continue
				end

				item = v17[p][k]
				break
			end

			return use(item)
		end)
		local computed2 = scope:Computed(function(use)
			local v15 = use(value)

			for _, v16 in v15 do
				local v17 = v[v16]

				if v17 and v17[p] and v17[p][k] then
					return v17.BlendingSpeed or v17[p].BlendingSpeed or 0.5
				end
			end

			return 0.5
		end)
		local typeName = typeof(module3.peek(items[k]))

		if typeName == "number" or typeName == "Color3" or typeName == "Vector3" then
			return scope:Spring(computed, computed2, 1)
		end

		return computed
	end

	local result = {}

	for k in items do
		result[k] = getHighestPriorityProperty(k)
	end

	return result
end

local function SetupSkybox(data)
	local scope = module3.scoped(module3)
	local moonAngularSize = scope:Value(data.MoonAngularSize)
	local v16 = "MoonAngularSize"
	table.insert(v14, function()
		moonAngularSize:set(data[v16])
	end)
	local v15 = {
		MoonAngularSize = moonAngularSize,
		MoonTextureId = 0,
		SkyboxBk = 0,
		SkyboxDn = 0,
		SkyboxFt = 0,
		SkyboxLf = 0,
		SkyboxRt = 0,
		SkyboxUp = 0,
		SkyboxOrientation = 0,
		StarCount = 0,
		SunAngularSize = 0,
		SunTextureId = 0
	}
	local moonTextureId = scope:Value(data.MoonTextureId)
	local v17 = "MoonTextureId"
	table.insert(v14, function()
		moonTextureId:set(data[v17])
	end)
	v15.MoonTextureId = moonTextureId
	local skyboxBk = scope:Value(data.SkyboxBk)
	local v18 = "SkyboxBk"
	table.insert(v14, function()
		skyboxBk:set(data[v18])
	end)
	v15.SkyboxBk = skyboxBk
	local skyboxDn = scope:Value(data.SkyboxDn)
	local v19 = "SkyboxDn"
	table.insert(v14, function()
		skyboxDn:set(data[v19])
	end)
	v15.SkyboxDn = skyboxDn
	local skyboxFt = scope:Value(data.SkyboxFt)
	local v20 = "SkyboxFt"
	table.insert(v14, function()
		skyboxFt:set(data[v20])
	end)
	v15.SkyboxFt = skyboxFt
	local skyboxLf = scope:Value(data.SkyboxLf)
	local v21 = "SkyboxLf"
	table.insert(v14, function()
		skyboxLf:set(data[v21])
	end)
	v15.SkyboxLf = skyboxLf
	local skyboxRt = scope:Value(data.SkyboxRt)
	local v22 = "SkyboxRt"
	table.insert(v14, function()
		skyboxRt:set(data[v22])
	end)
	v15.SkyboxRt = skyboxRt
	local skyboxUp = scope:Value(data.SkyboxUp)
	local v23 = "SkyboxUp"
	table.insert(v14, function()
		skyboxUp:set(data[v23])
	end)
	v15.SkyboxUp = skyboxUp
	local skyboxOrientation = scope:Value(data.SkyboxOrientation)
	local v24 = "SkyboxOrientation"
	table.insert(v14, function()
		skyboxOrientation:set(data[v24])
	end)
	v15.SkyboxOrientation = skyboxOrientation
	local starCount = scope:Value(data.StarCount)
	local v25 = "StarCount"
	table.insert(v14, function()
		starCount:set(data[v25])
	end)
	v15.StarCount = starCount
	local sunAngularSize = scope:Value(data.SunAngularSize)
	local v26 = "SunAngularSize"
	table.insert(v14, function()
		sunAngularSize:set(data[v26])
	end)
	v15.SunAngularSize = sunAngularSize
	local sunTextureId = scope:Value(data.SunTextureId)
	local v27 = "SunTextureId"
	table.insert(v14, function()
		sunTextureId:set(data[v27])
	end)
	v15.SunTextureId = sunTextureId
	v8 = v15
	local generateDataCategory = GenerateDataCategory(scope, v8, "SkyboxData")
	scope:Hydrate(data)(generateDataCategory)
end

local function SetupBloom(data)
	local scope = module3.scoped(module3)
	local intensity = scope:Value(data.Intensity)
	local v16 = "Intensity"
	table.insert(v14, function()
		intensity:set(data[v16])
	end)
	local v15 = { Intensity = intensity, Size = 0, Threshold = 0 }
	local size = scope:Value(data.Size)
	local v17 = "Size"
	table.insert(v14, function()
		size:set(data[v17])
	end)
	v15.Size = size
	local threshold = scope:Value(data.Threshold)
	local v18 = "Threshold"
	table.insert(v14, function()
		threshold:set(data[v18])
	end)
	v15.Threshold = threshold
	v9 = v15
	local generateDataCategory = GenerateDataCategory(scope, v9, "BloomData")
	scope:Hydrate(data)(generateDataCategory)
end

local function SetupBlur(p)
	local scope = module3.scoped(module3)
	local size = scope:Value(p.Size)
	local v15 = "Size"
	table.insert(v14, function()
		size:set(p[v15])
	end)
	v10 = { Size = size }
	local generateDataCategory = GenerateDataCategory(scope, v10, "BlurData")
	scope:Hydrate(p)(generateDataCategory)
end

local function SetupColorCorrection(data)
	local scope = module3.scoped(module3)
	local brightness = scope:Value(data.Brightness)
	local v16 = "Brightness"
	table.insert(v14, function()
		brightness:set(data[v16])
	end)
	local v15 = { Brightness = brightness, Contrast = 0, Saturation = 0, TintColor = 0 }
	local contrast = scope:Value(data.Contrast)
	local v17 = "Contrast"
	table.insert(v14, function()
		contrast:set(data[v17])
	end)
	v15.Contrast = contrast
	local saturation = scope:Value(data.Saturation)
	local v18 = "Saturation"
	table.insert(v14, function()
		saturation:set(data[v18])
	end)
	v15.Saturation = saturation
	local tintColor = scope:Value(data.TintColor)
	local v19 = "TintColor"
	table.insert(v14, function()
		tintColor:set(data[v19])
	end)
	v15.TintColor = tintColor
	v11 = v15
	local generateDataCategory = GenerateDataCategory(scope, v11, "ColorCorrectionData")
	scope:Hydrate(data)(generateDataCategory)
end

local function SetupDepthOfField(data)
	local scope = module3.scoped(module3)
	local farIntensity = scope:Value(data.FarIntensity)
	local v16 = "FarIntensity"
	table.insert(v14, function()
		farIntensity:set(data[v16])
	end)
	local v15 = {
		FarIntensity = farIntensity,
		FocusDistance = 0,
		NearIntensity = 0,
		InFocusRadius = 0
	}
	local focusDistance = scope:Value(data.FocusDistance)
	local v17 = "FocusDistance"
	table.insert(v14, function()
		focusDistance:set(data[v17])
	end)
	v15.FocusDistance = focusDistance
	local nearIntensity = scope:Value(data.NearIntensity)
	local v18 = "NearIntensity"
	table.insert(v14, function()
		nearIntensity:set(data[v18])
	end)
	v15.NearIntensity = nearIntensity
	local inFocusRadius = scope:Value(data.InFocusRadius)
	local v19 = "InFocusRadius"
	table.insert(v14, function()
		inFocusRadius:set(data[v19])
	end)
	v15.InFocusRadius = inFocusRadius
	v12 = v15
	local generateDataCategory = GenerateDataCategory(scope, v12, "DepthOfFieldData")
	scope:Hydrate(data)(generateDataCategory)
end

local function SetupSunRays(p)
	local scope = module3.scoped(module3)
	local intensity = scope:Value(p.Intensity)
	local v16 = "Intensity"
	table.insert(v14, function()
		intensity:set(p[v16])
	end)
	local v15 = { Intensity = intensity, Spread = 0 }
	local spread = scope:Value(p.Spread)
	local v17 = "Spread"
	table.insert(v14, function()
		spread:set(p[v17])
	end)
	v15.Spread = spread
	v13 = v15
	local generateDataCategory = GenerateDataCategory(scope, v13, "SunRaysData")
	scope:Hydrate(p)(generateDataCategory)
end

local function SetupAtmosphere(data)
	local scope = module3.scoped(module3)
	local color = scope:Value(data.Color)
	local v16 = "Color"
	table.insert(v14, function()
		color:set(data[v16])
	end)
	local v15 = {
		Color = color,
		Decay = 0,
		Density = 0,
		Offset = 0,
		Glare = 0,
		Haze = 0
	}
	local decay = scope:Value(data.Decay)
	local v17 = "Decay"
	table.insert(v14, function()
		decay:set(data[v17])
	end)
	v15.Decay = decay
	local density = scope:Value(data.Density)
	local v18 = "Density"
	table.insert(v14, function()
		density:set(data[v18])
	end)
	v15.Density = density
	local offset = scope:Value(data.Offset)
	local v19 = "Offset"
	table.insert(v14, function()
		offset:set(data[v19])
	end)
	v15.Offset = offset
	local glare = scope:Value(data.Glare)
	local v20 = "Glare"
	table.insert(v14, function()
		glare:set(data[v20])
	end)
	v15.Glare = glare
	local haze = scope:Value(data.Haze)
	local v21 = "Haze"
	table.insert(v14, function()
		haze:set(data[v21])
	end)
	v15.Haze = haze
	v5 = v15
	local generateDataCategory = GenerateDataCategory(scope, v5, "AtmosphereData")
	scope:Hydrate(data)(generateDataCategory)
end

local function SetupClouds(clouds)
	local scope = module3.scoped(module3)
	local color = scope:Value(clouds.Color)
	local v16 = "Color"
	table.insert(v14, function()
		color:set(clouds[v16])
	end)
	local v15 = { Color = color, Cover = 0, Density = 0 }
	local cover = scope:Value(clouds.Cover)
	local v17 = "Cover"
	table.insert(v14, function()
		cover:set(clouds[v17])
	end)
	v15.Cover = cover
	local density = scope:Value(clouds.Density)
	local v18 = "Density"
	table.insert(v14, function()
		density:set(clouds[v18])
	end)
	v15.Density = density
	v6 = v15
	local generateDataCategory = GenerateDataCategory(scope, v6, "CloudsData")
	scope:Hydrate(clouds)(generateDataCategory)
end

local function SetupLighting()
	local scope = module3.scoped(module3)
	local parent2 = Lighting
	local ambient = scope:Value(parent2.Ambient)
	local v16 = "Ambient"
	table.insert(v14, function()
		ambient:set(parent2[v16])
	end)
	local v15 = {
		Ambient = ambient,
		Brightness = 0,
		ColorShift_Bottom = 0,
		ColorShift_Top = 0,
		EnvironmentDiffuseScale = 0,
		EnvironmentSpecularScale = 0,
		OutdoorAmbient = 0,
		ShadowSoftness = 0,
		ClockTime = 0,
		GeographicLatitude = 0,
		ExposureCompensation = 0
	}
	local parent3 = Lighting
	local brightness = scope:Value(parent3.Brightness)
	local v17 = "Brightness"
	table.insert(v14, function()
		brightness:set(parent3[v17])
	end)
	v15.Brightness = brightness
	local parent4 = Lighting
	local colorShift_Bottom = scope:Value(parent4.ColorShift_Bottom)
	local v18 = "ColorShift_Bottom"
	table.insert(v14, function()
		colorShift_Bottom:set(parent4[v18])
	end)
	v15.ColorShift_Bottom = colorShift_Bottom
	local parent5 = Lighting
	local colorShift_Top = scope:Value(parent5.ColorShift_Top)
	local v19 = "ColorShift_Top"
	table.insert(v14, function()
		colorShift_Top:set(parent5[v19])
	end)
	v15.ColorShift_Top = colorShift_Top
	local parent6 = Lighting
	local environmentDiffuseScale = scope:Value(parent6.EnvironmentDiffuseScale)
	local v20 = "EnvironmentDiffuseScale"
	table.insert(v14, function()
		environmentDiffuseScale:set(parent6[v20])
	end)
	v15.EnvironmentDiffuseScale = environmentDiffuseScale
	local parent7 = Lighting
	local environmentSpecularScale = scope:Value(parent7.EnvironmentSpecularScale)
	local v21 = "EnvironmentSpecularScale"
	table.insert(v14, function()
		environmentSpecularScale:set(parent7[v21])
	end)
	v15.EnvironmentSpecularScale = environmentSpecularScale
	local parent8 = Lighting
	local outdoorAmbient = scope:Value(parent8.OutdoorAmbient)
	local v22 = "OutdoorAmbient"
	table.insert(v14, function()
		outdoorAmbient:set(parent8[v22])
	end)
	v15.OutdoorAmbient = outdoorAmbient
	local parent9 = Lighting
	local shadowSoftness = scope:Value(parent9.ShadowSoftness)
	local v23 = "ShadowSoftness"
	table.insert(v14, function()
		shadowSoftness:set(parent9[v23])
	end)
	v15.ShadowSoftness = shadowSoftness
	local parent10 = Lighting
	local clockTime = scope:Value(parent10.ClockTime)
	local v24 = "ClockTime"
	table.insert(v14, function()
		clockTime:set(parent10[v24])
	end)
	v15.ClockTime = clockTime
	local parent11 = Lighting
	local geographicLatitude = scope:Value(parent11.GeographicLatitude)
	local v25 = "GeographicLatitude"
	table.insert(v14, function()
		geographicLatitude:set(parent11[v25])
	end)
	v15.GeographicLatitude = geographicLatitude
	local parent12 = Lighting
	local exposureCompensation = scope:Value(parent12.ExposureCompensation)
	local v26 = "ExposureCompensation"
	table.insert(v14, function()
		exposureCompensation:set(parent12[v26])
	end)
	v15.ExposureCompensation = exposureCompensation
	v7 = v15
	local generateDataCategory = GenerateDataCategory(scope, v7, "LightingData")
	scope:Hydrate(Lighting)(generateDataCategory)
end

function WeatherClient.RegisterWeather(p: string, p2)
	assert(module2.string(p), "Weather type must be a string")
	assert(not v[p], "Weather type already registered: " .. p)
	assert(ValidateWeatherData(p2))
	v[p] = p2
	RegisteredWeather:Fire(p, p2)
end

function WeatherClient.GetWeatherTypes()
	local result = {}

	for k in pairs(v) do
		table.insert(result, k)
	end

	return result
end

function WeatherClient.GetActiveWeather()
	local result = {}

	for k in pairs(v2) do
		table.insert(result, k)
	end

	return result
end

function WeatherClient.IsWeatherActive(p: string)
	assert(module2.string(p), "Weather type must be a string")

	if v[p] then
		return v2[p] ~= nil
	end

	warn("Weather type not registered: " .. p)
	return false
end

function WeatherClient.GetWeatherData(p: string)
	assert(module2.string(p), "Weather type must be a string")
	return v[p]
end

local function StartWeather(p: string)
	local v15 = v[p]

	if not v15 then
		warn("Weather type not registered: " .. p)
		return
	end

	if v2[p] then
		warn("Weather type already active: " .. p)
		return
	end

	if next(v2) == nil then
		RefreshBaselines() -- inferred equivalent call
	end

	for k, v16 in v4 do
		if not v15[k] or v16.parent:FindFirstChildWhichIsA(v16.className) then
			continue
		end

		local instance = Instance.new(v16.className)
		instance.Parent = v16.parent
	end

	local maid = module.new()
	v2[p] = { Janitor = maid }

	if v15.OnStart then
		maid:Add(task.spawn(v15.OnStart, maid))
	end

	WeatherStarted:Fire(p)
end

local function StopWeather(p: string)
	local v15 = v[p]

	if not v15 then
		warn("Weather type not registered: " .. p)
		return
	end

	local v16 = v2[p]

	if not v16 then
		warn("Weather type not active: " .. p)
		return
	end

	v2[p] = nil
	local janitor = v16.Janitor

	if v15.OnStop then
		janitor:Add(task.spawn(v15.OnStop, janitor))
	end

	janitor:Destroy()
	WeatherStopped:Fire(p)
end

SetupLighting()

local function trySetup(p, callback) -- 8 equivalent calls inferred from this helper
	if p then
		callback(p)
	end
end

trySetup(Lighting:FindFirstChildWhichIsA("Sky"), SetupSkybox) -- inferred equivalent call
trySetup(Lighting:FindFirstChildWhichIsA("Atmosphere"), SetupAtmosphere) -- inferred equivalent call
trySetup(Lighting:FindFirstChildWhichIsA("BloomEffect"), SetupBloom) -- inferred equivalent call
trySetup(Lighting:FindFirstChildWhichIsA("BlurEffect"), SetupBlur) -- inferred equivalent call
trySetup(Lighting:FindFirstChildWhichIsA("ColorCorrectionEffect"), SetupColorCorrection) -- inferred equivalent call
trySetup(Lighting:FindFirstChildWhichIsA("DepthOfFieldEffect"), SetupDepthOfField) -- inferred equivalent call
trySetup(Lighting:FindFirstChildWhichIsA("SunRaysEffect"), SetupSunRays) -- inferred equivalent call
trySetup(workspace.Terrain:FindFirstChildWhichIsA("Clouds"), SetupClouds) -- inferred equivalent call
local v15 = {
	Sky = SetupSkybox,
	Atmosphere = SetupAtmosphere,
	BloomEffect = SetupBloom,
	BlurEffect = SetupBlur,
	ColorCorrectionEffect = SetupColorCorrection,
	DepthOfFieldEffect = SetupDepthOfField,
	SunRaysEffect = SetupSunRays
}
Lighting.ChildAdded:Connect(function(child)
	local v16 = v15[child.ClassName]

	if v16 then
		v16(child)
	end
end)
workspace.Terrain.ChildAdded:Connect(function(clouds)
	if clouds:IsA("Clouds") then
		SetupClouds(clouds)
	end
end)
v3:Observe(function(list)
	for _, v16 in list do
		if not WeatherClient.IsWeatherActive(v16) then
			StartWeather(v16)
		end
	end

	local v16 = {}

	for k in v2 do
		if not table.find(list, k) then
			table.insert(v16, k)
		end
	end

	for _, v17 in v16 do
		StopWeather(v17)
	end
end)
local WeatherModules = script.Parent.Parent.Server.WeatherServer:WaitForChild("WeatherModules", 10)

if WeatherModules then
	for _, objectValue in WeatherModules:GetChildren() do
		if not (objectValue:IsA("ObjectValue") and objectValue.Value and objectValue.Value:IsA("ModuleScript")) then
			continue
		end

		local value = objectValue.Value
		local name = objectValue.Name
		local success, result = pcall(require, value)

		if success and type(result) == "table" then
			local success2, result2 = pcall(function()
				WeatherClient.RegisterWeather(name, result)
			end)

			if not success2 then
				warn("WeatherClient: Failed to register weather type '" .. name .. "':", result2)
			end
		else
			warn("WeatherClient: Failed to require weather module for '" .. name .. "':", result)
		end
	end

	WeatherModules.ChildAdded:Connect(function(objectValue)
		if not objectValue:IsA("ObjectValue") then
			return
		end

		if not objectValue.Value then
			objectValue:GetPropertyChangedSignal("Value"):Wait()
		end

		if objectValue.Value and objectValue.Value:IsA("ModuleScript") then
			local value = objectValue.Value
			local name = objectValue.Name
			local success, result = pcall(require, value)

			if success and type(result) == "table" then
				local success2, result2 = pcall(function()
					WeatherClient.RegisterWeather(name, result)
				end)

				if success2 then
					return
				end

				warn("WeatherClient: Failed to register weather type '" .. name .. "':", result2)
			else
				warn("WeatherClient: Failed to require weather module for '" .. name .. "':", result)
			end
		end
	end)
else
	warn("WeatherClient: Could not find WeatherModules folder")
end

return WeatherClient