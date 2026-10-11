local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
assert(RunService:IsServer(), "WeatherServer can only be required on the server")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local parent = script.Parent.Parent.Parent
local module = require("@Packages/T")
local module2 = require("@Packages/Janitor")
local WeatherUtil = require(parent.WeatherManager.Shared.WeatherUtil)
local RemoteProperty = require(parent.WeatherManager.Networking.RemoteProperty)
local ValidateWeatherData = WeatherUtil.ValidateWeatherData
local RegisteredWeather = WeatherUtil.RegisteredWeather
local WeatherStarted = WeatherUtil.WeatherStarted
local WeatherStopped = WeatherUtil.WeatherStopped
local v = {}
local v2 = {}
local v3 = {}
local flag = false
local thread = nil
local v4 = nil
local thread2 = nil

local function fn(p)
	local v5 = {}
	local result = {}

	for k in pairs(v2) do
		v5[k] = true
		table.insert(result, k)
	end

	local v6 = v3[p]

	if not v6 then
		return result
	end

	for k in pairs(v6) do
		if v5[k] then
			continue
		end

		v5[k] = true
		table.insert(result, k)
	end

	return result
end

local weatherSystem_ActiveWeather = RemoteProperty.new("WeatherSystem_ActiveWeather", {})
local WeatherServer = {}

local function getWeatherModulesFolder() -- 1 equivalent call inferred from this helper
	local v5 = script:FindFirstChild("WeatherModules")

	if not v5 then
		v5 = Instance.new("Folder")
		v5.Name = "WeatherModules"
		v5.Parent = script
	end

	return v5
end

local function pushWeatherToPlayers(items)
	for _, item in items do
		weatherSystem_ActiveWeather:SetFor(item, (fn(item)))
	end
end

local function pushWeatherToAllPlayers() -- 2 equivalent calls inferred from this helper
	pushWeatherToPlayers(Players:GetPlayers())
end

local function StartExpirationLoop()
	if thread2 then
		return
	end

	thread2 = task.spawn(function()
		while true do
			local serverTimeNow = workspace:GetServerTimeNow()
			local v5 = {}
			local v6 = false

			for k, v7 in pairs(v2) do
				v6 = true

				if v7.EndTime and v7.EndTime <= serverTimeNow then
					table.insert(v5, k)
				end
			end

			for _, v7 in v5 do
				WeatherServer.StopWeather(v7)
			end

			for k, v7 in pairs(v3) do
				local v8 = {}

				for k2, v9 in pairs(v7) do
					v6 = true

					if v9.EndTime and v9.EndTime <= serverTimeNow then
						table.insert(v8, k2)
					end
				end

				for _, v9 in v8 do
					WeatherServer.StopWeather(v9, { k })
				end
			end

			if not v6 then
				break
			end

			task.wait(1)
		end

		thread2 = nil
	end)
end

WeatherServer.RegisteredWeather = RegisteredWeather
WeatherServer.WeatherStarted = WeatherStarted
WeatherServer.WeatherStopped = WeatherStopped

function WeatherServer.RegisterWeather(p: string, p2)
	assert(module.string(p), "Weather type must be a string")
	assert(not v[p], "Weather type already registered: " .. p)
	assert(ValidateWeatherData(p2))
	v[p] = p2
	RegisteredWeather:Fire(p, p2)
end

function WeatherServer.RegisterWeatherFromModule(moduleScript, name: string?)
	local v5 = typeof(moduleScript) == "Instance" and moduleScript:IsA("ModuleScript")
	assert(v5, "weatherModule must be a ModuleScript")
	local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
	local isDescendant = moduleScript:IsDescendantOf(ReplicatedStorage2)
	local isDescendant2 = moduleScript:IsDescendantOf(workspace)

	if not (isDescendant or isDescendant2) then
		error("WeatherModule must be located in ReplicatedStorage or Workspace for client access. Current location: " .. moduleScript:GetFullName())
	end

	local module3 = require(moduleScript)
	assert(type(module3) == "table", "WeatherModule must return a weather configuration table")
	assert(ValidateWeatherData(module3))

	if name == nil or name == "" then
		name = moduleScript.Name
	end

	local fullName = moduleScript:GetFullName()
	WeatherServer.RegisterWeather(name, module3)
	local weatherModulesFolder = getWeatherModulesFolder() -- inferred equivalent call
	local objectValue = Instance.new("ObjectValue")
	objectValue.Name = name
	objectValue.Value = moduleScript
	objectValue.Parent = weatherModulesFolder
	return fullName
end

function WeatherServer.GetWeatherTypes()
	local result = {}

	for k in pairs(v) do
		table.insert(result, k)
	end

	return result
end

function WeatherServer.GetActiveWeather()
	local result = {}

	for k in pairs(v2) do
		table.insert(result, k)
	end

	return result
end

function WeatherServer.GetWeatherData(p: string)
	assert(module.string(p), "Weather type must be a string")
	return v[p]
end

function WeatherServer.IsWeatherActive(p: string)
	assert(module.string(p), "Weather type must be a string")

	if v[p] then
		return v2[p] ~= nil
	end

	warn("Weather type not registered: " .. p)
	return false
end

function WeatherServer.StartWeather(p: string, options)
	local v5 = v[p]

	if not v5 then
		warn("Weather type not registered: " .. p)
		return
	end

	local clone = options or {}
	assert(module.interface({
		Duration = module.optional(module.union(module.numberPositive, module.typeof("NumberRange"))),
		Players = module.optional(module.array(module.instanceIsA("Player")))
	})(clone))

	if typeof(clone.Duration) == "NumberRange" then
		clone = table.clone(clone)
		clone.Duration = math.random(clone.Duration.Min, clone.Duration.Max)
	end

	if clone.Players then
		local flag2 = false

		for _, player in clone.Players do
			if not v3[player] then
				v3[player] = {}
			end

			local v6 = v3[player][p]

			if v6 then
				if clone.Duration then
					v6.EndTime = workspace:GetServerTimeNow() + clone.Duration
				else
					v6.EndTime = nil
				end
			else
				local maid = module2.new()
				local v7 = v3[player]
				local endTime

				if clone.Duration then
					endTime = workspace:GetServerTimeNow() + clone.Duration
				end

				v7[p] = { Janitor = maid, EndTime = endTime }

				if v5.OnStart then
					maid:Add(task.spawn(v5.OnStart, maid))
				end

				flag2 = true
			end
		end

		if clone.Duration and not thread2 then
			thread2 = task.spawn(function()
				while true do
					local serverTimeNow = workspace:GetServerTimeNow()
					local v6 = {}
					local v7 = false

					for k, v8 in pairs(v2) do
						v7 = true

						if v8.EndTime and v8.EndTime <= serverTimeNow then
							table.insert(v6, k)
						end
					end

					for _, v8 in v6 do
						WeatherServer.StopWeather(v8)
					end

					for k, v8 in pairs(v3) do
						local v9 = {}

						for k2, v10 in pairs(v8) do
							v7 = true

							if v10.EndTime and v10.EndTime <= serverTimeNow then
								table.insert(v9, k2)
							end
						end

						for _, v10 in v9 do
							WeatherServer.StopWeather(v10, { k })
						end
					end

					if not v7 then
						break
					end

					task.wait(1)
				end

				thread2 = nil
			end)
		end

		pushWeatherToPlayers(clone.Players)

		if flag2 then
			WeatherStarted:Fire(p)
		end
	else
		local v6 = v2[p]

		if v6 then
			if clone.Duration then
				v6.EndTime = workspace:GetServerTimeNow() + clone.Duration
			else
				v6.EndTime = nil
			end
		else
			local maid = module2.new()
			local v7 = v2
			local endTime

			if clone.Duration then
				endTime = workspace:GetServerTimeNow() + clone.Duration
			end

			v7[p] = { Janitor = maid, EndTime = endTime }
			pushWeatherToAllPlayers() -- inferred equivalent call

			if clone.Duration and not thread2 then
				thread2 = task.spawn(function()
					while true do
						local serverTimeNow = workspace:GetServerTimeNow()
						local v8 = {}
						local v9 = false

						for k, v10 in pairs(v2) do
							v9 = true

							if v10.EndTime and v10.EndTime <= serverTimeNow then
								table.insert(v8, k)
							end
						end

						for _, v10 in v8 do
							WeatherServer.StopWeather(v10)
						end

						for k, v10 in pairs(v3) do
							local v11 = {}

							for k2, v12 in pairs(v10) do
								v9 = true

								if v12.EndTime and v12.EndTime <= serverTimeNow then
									table.insert(v11, k2)
								end
							end

							for _, v12 in v11 do
								WeatherServer.StopWeather(v12, { k })
							end
						end

						if not v9 then
							break
						end

						task.wait(1)
					end

					thread2 = nil
				end)
			end

			if v5.OnStart then
				maid:Add(task.spawn(v5.OnStart, maid))
			end

			WeatherStarted:Fire(p)
		end
	end
end

function WeatherServer.StopWeather(p: string, items)
	local v5 = v[p]

	if not v5 then
		warn("Weather type not registered: " .. p)
	elseif items then
		local v6 = {}

		for _, item in items do
			local v7 = v3[item]

			if not (v7 and v7[p]) then
				continue
			end

			local v8 = v7[p]
			v7[p] = nil

			if next(v7) == nil then
				v3[item] = nil
			end

			local janitor = v8.Janitor

			if v5.OnStop then
				janitor:Add(task.spawn(v5.OnStop, janitor))
			end

			janitor:Destroy()
			table.insert(v6, item)
		end

		if #v6 > 0 then
			pushWeatherToPlayers(v6)
			WeatherStopped:Fire(p)
		end
	else
		local v6 = v2[p]
		local v7

		if v6 then
			v2[p] = nil
			local janitor = v6.Janitor

			if v5.OnStop then
				janitor:Add(task.spawn(v5.OnStop, janitor))
			end

			janitor:Destroy()
			v7 = true
		else
			v7 = false
		end

		for k, v8 in pairs(v3) do
			if not v8[p] then
				continue
			end

			local v9 = v8[p]
			v8[p] = nil

			if next(v8) == nil then
				v3[k] = nil
			end

			local janitor = v9.Janitor

			if v5.OnStop then
				janitor:Add(task.spawn(v5.OnStop, janitor))
			end

			janitor:Destroy()
			v7 = true
		end

		if not v7 then
			warn(p .. " is not currently active.")
			return
		end

		pushWeatherToAllPlayers() -- inferred equivalent call
		WeatherStopped:Fire(p)
	end
end

function WeatherServer.GetActiveWeatherForPlayer(p)
	return weatherSystem_ActiveWeather:GetFor(p)
end

function WeatherServer.IsWeatherActiveForPlayer(p, p2: string)
	return table.find(weatherSystem_ActiveWeather:GetFor(p), p2) ~= nil
end

function WeatherServer.StopAllWeatherForPlayer(p)
	local v5 = v3[p]

	if not v5 then
		return
	end

	local v6 = {}

	for k in pairs(v5) do
		table.insert(v6, k)
	end

	for _, v7 in v6 do
		WeatherServer.StopWeather(v7, { p })
	end
end

local function RunWeatherCycle()
	local v5 = {}
	local total = 0

	for k, v6 in v do
		local selectionWeight = v6.WeatherCycleData and v6.WeatherCycleData.SelectionWeight or 1

		if k == v4 then
			selectionWeight *= 0.1
		end

		table.insert(v5, { WeatherType = k, Weight = selectionWeight })
		total += selectionWeight
	end

	local v6 = math.random() * total
	local total2 = 0
	local weatherType = nil

	for _, v7 in v5 do
		total2 += v7.Weight

		if not (v6 <= total2) then
			continue
		end

		weatherType = v7.WeatherType
		break
	end

	if not weatherType then
		return
	end

	local duration = (WeatherServer.GetWeatherData(weatherType).WeatherCycleData or {}).Duration or 60

	if typeof(duration) == "NumberRange" then
		duration = math.random(duration.Min, duration.Max) or duration
	end

	local v7 = math.floor(duration / 60)
	local v8 = math.floor(duration % 60)
	print("WeatherServer: Starting weather:", weatherType)
	print("Duration:", string.format("%02d:%02d", v7, v8))
	WeatherServer.StartWeather(weatherType, { Duration = duration })
	v4 = weatherType
end

function WeatherServer.EnableWeatherCycle(options)
	if flag then
		warn("Weather cycle already enabled")
		return
	end

	flag = true
	local delayBetweenCycles = (options or {}).DelayBetweenCycles or NumberRange.new(300, 900)
	thread = task.spawn(function()
		while flag do
			RunWeatherCycle()
			local v5 = math.random(delayBetweenCycles.Min, delayBetweenCycles.Max)
			local v6 = math.floor(v5 / 60)
			local v7 = math.floor(v5 % 60)
			print("WeatherServer: Next weather cycle in:", string.format("%02d:%02d", v6, v7))
			task.wait(v5)
		end
	end)
end

function WeatherServer.DisableWeatherCycle()
	flag = false

	if thread then
		task.cancel(thread)
		thread = nil
	end
end

local function SetupClientBootstrapper()
	local Players2 = game:GetService("Players")
	local StarterPlayer = game:GetService("StarterPlayer")
	local starterPlayerScripts = StarterPlayer:WaitForChild("StarterPlayerScripts")
	local clientWeatherBootstrapper = script.Parent:FindFirstChild("ClientWeatherBootstrapper")

	if not clientWeatherBootstrapper then
		error("WeatherServer: ClientWeatherBootstrapper script not found")
	end

	if not clientWeatherBootstrapper:FindFirstChild("WeatherClientModule") then
		local objectValue = Instance.new("ObjectValue")
		objectValue.Name = "WeatherClientModule"
		objectValue.Value = script.Parent.Parent.Client.WeatherClient
		objectValue.Parent = clientWeatherBootstrapper
	end

	if not starterPlayerScripts:FindFirstChild("ClientWeatherBootstrapper") then
		local clone = clientWeatherBootstrapper:Clone()
		clone.Parent = starterPlayerScripts
	end

	for _, v5 in Players2:GetPlayers() do
		local playerScripts = v5:FindFirstChild("PlayerScripts")

		if not playerScripts or playerScripts:FindFirstChild("ClientWeatherBootstrapper") then
			continue
		end

		local clone = clientWeatherBootstrapper:Clone()
		clone.Parent = playerScripts
	end
end

Players.PlayerAdded:Connect(function(player)
	weatherSystem_ActiveWeather:SetFor(player, (fn(player)))
end)
Players.PlayerRemoving:Connect(function(player)
	local v5 = v3[player]

	if v5 then
		for _, v6 in pairs(v5) do
			v6.Janitor:Destroy()
		end

		v3[player] = nil
	end
end)
task.defer(SetupClientBootstrapper)
return WeatherServer