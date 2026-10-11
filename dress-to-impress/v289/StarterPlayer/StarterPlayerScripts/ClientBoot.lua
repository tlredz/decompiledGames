local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Promise = require(Packages.Promise)
local SmartBone = require(Packages.SmartBone)
local v = { ReplicatedStorage.Client.Controllers }
local v2 = { "Init", "Start" }

local function fetchControllers(list) -- 2 equivalent calls inferred from this helper
	return Promise.new(function(callback)
		local modulesByName = {}

		for _, v3 in ipairs(list) do
			for _, moduleScript in ipairs(v3:GetChildren()) do
				if not (moduleScript.Name:match("Controller$") and moduleScript:IsA("ModuleScript")) then
					continue
				end

				local module = require(moduleScript)
				modulesByName[module.Name] = module
			end
		end

		callback(modulesByName)
	end)
end

local function loadClient()
	return fetchControllers(v):andThen(function(items) -- inferred equivalent call
		for _, v3 in v2 do
			for k, item in items do
				local v4 = item[v3]

				if type(v4) ~= "function" then
					continue
				end

				debug.setmemorycategory(k)
				local v5 = item
				task.spawn(function()
					v4(v5)
				end)
			end
		end

		return items
	end)
end

fetchControllers(v):andThen(function(items) -- inferred equivalent call
	for _, v3 in v2 do
		for k, item in items do
			local v4 = item[v3]

			if type(v4) ~= "function" then
				continue
			end

			debug.setmemorycategory(k)
			local v5 = item
			task.spawn(function()
				v4(v5)
			end)
		end
	end

	return items
end):andThen(function()
	SmartBone.Start()
end):catch(function(p)
	warn("Error loading client: ", (tostring(p)))
end)