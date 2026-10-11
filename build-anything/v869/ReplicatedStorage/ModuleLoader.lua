game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ActorForServer = script.ActorForServer
local ActorForClient = script.ActorForClient
local isClient = RunService:IsClient()
local require = require
local v

if isClient then
	v = script:WaitForChild("LoadedEvent")
else
	v = Instance.new("RemoteEvent")
	v.Name = "LoadedEvent"
	v.Parent = script
end

local v2 = { Load = {}, Init = {}, Start = {} }
local v3 = { Load = {}, Init = {}, Start = {} }
local v4 = {
	FOLDER_SEARCH_DEPTH = 1,
	YIELD_THRESHOLD = 10,
	VERBOSE_LOADING = false,
	WAIT_FOR_SERVER = true,
	USE_COLLECTION_SERVICE = true
}
local v5 = isClient and "[C]" or "[S]"
local v6 = isClient and "Client" or "Server"
local playerScripts

if isClient then
	local Players = game:GetService("Players")
	playerScripts = Players.LocalPlayer.PlayerScripts
else
	playerScripts = game:GetService("ServerScriptService")
end

local loaderTag = script:GetAttribute("LoaderTag")

local function waitForEither(attributeChangedSignal, propertyChangedSignal)
	local thread = coroutine.running()
	local connection = nil
	local connection2 = nil
	connection = attributeChangedSignal:Once(function(...)
		if connection == nil then
			return
		end

		connection:Disconnect()
		connection2:Disconnect()
		connection = nil
		connection2 = nil

		if coroutine.status(thread) == "suspended" then
			task.spawn(thread, true, ...)
		end
	end)
	connection2 = propertyChangedSignal:Once(function(...)
		if connection2 == nil then
			return
		end

		connection:Disconnect()
		connection2:Disconnect()
		connection = nil
		connection2 = nil

		if coroutine.status(thread) == "suspended" then
			task.spawn(thread, false, ...)
		end
	end)
	return coroutine.yield()
end

local function copy(p, flag: boolean?) -- 2 equivalent calls inferred from this helper
	if not flag then
		return (table.clone(p))
	end

	local function deepCopy(items)
		assert(typeof(items) == "table", "Expected table for deepCopy!")
		local self = setmetatable({}, (getmetatable(items)))

		for k, item in items do
			if typeof(item) == "table" then
				self[k] = deepCopy(item)
			else
				self[k] = item
			end
		end

		return self
	end

	return (deepCopy(p))
end

local function reconcile(p, items)
	assert(type(p) == "table", "First argument must be a table")
	assert(type(items) == "table", "Second argument must be a table")
	local clone = table.clone(p)

	for k, item in items do
		local v7 = p[k]

		if v7 == nil then
			if type(item) == "table" then
				clone[k] = copy(item, true) -- inferred equivalent call
			else
				clone[k] = item
			end
		elseif type(v7) == "table" then
			if type(item) == "table" then
				clone[k] = reconcile(v7, item)
			else
				clone[k] = copy(v7, true) -- inferred equivalent call
			end
		end
	end

	return clone
end

local function mergeArrays(moduleScripts, list) -- 1 equivalent call inferred from this helper
	local v7 = #list
	local clone = table.clone(list)

	for i, v8 in ipairs(moduleScripts) do
		clone[v7 + i] = v8
	end

	return clone
end

local function filter(moduleScripts, fn)
	assert(type(moduleScripts) == "table", "First argument must be a table")
	assert(type(fn) == "function", "Second argument must be a function")
	local result = table.create(#moduleScripts)

	if #moduleScripts > 0 then
		local count = 0

		for k, v7 in moduleScripts do
			if not fn(v7, k, moduleScripts) then
				continue
			end

			count += 1
			result[count] = v7
		end

		return result
	else
		for k, v7 in moduleScripts do
			if fn(v7, k, moduleScripts) then
				result[k] = v7
			end
		end

		return result
	end
end

local function getDepthInHierarchy(parent, p)
	local count = 0

	while parent and parent ~= p do
		parent = parent.Parent
		count += 1
	end

	return not parent and 0 or count
end

local function findAllFromClass(className: string, folder, p: number?)
	assert(className and typeof(className) == "string", "class is invalid or nil")
	assert(folder and typeof(folder) == "Instance", "searchIn is invalid or nil")
	local descendants = {}

	if p then
		for _, descendant in pairs(folder:GetDescendants()) do
			if not descendant:IsA(className) then
				continue
			end

			local parent = descendant
			local count = 0

			while parent and parent ~= folder do
				parent = parent.Parent
				count += 1
			end

			if (not parent and 0 or count) <= p then
				table.insert(descendants, descendant)
			end
		end
	else
		for _, descendant in pairs(folder:GetDescendants()) do
			if descendant:IsA(className) then
				table.insert(descendants, descendant)
			end
		end
	end

	return descendants
end

local function keepModule(p, instance)
	if
		instance:GetAttribute("ClientOnly") and RunService:IsServer()
		or instance:GetAttribute("ServerOnly") and RunService:IsClient()
	then
		return false
	end

	if instance:GetAttribute("IgnoreLoader") then
		return false
	end

	local parent = instance.Parent

	while parent do
		if parent == p then
			return true
		end

		if not parent:IsA("Folder") then
			return false
		end

		parent = parent.Parent
	end

	return false
end

local function newPrint(...)
	print(v5, ...)
end

local function newWarn(...)
	warn(v5, ...)
end

local function loadModule(module)
	if module:GetAttribute("Parallel") then
		local clone

		if isClient then
			clone = ActorForClient:Clone()
		else
			clone = ActorForServer:Clone()
		end

		local baseScript = clone:FindFirstChildWhichIsA("BaseScript")
		baseScript.Name = `Required{module.Name}`
		clone.Parent = playerScripts

		if not baseScript:GetAttribute("Loaded") then
			baseScript:GetAttributeChangedSignal("Loaded"):Wait()
		end

		clone:SendMessage("RequireModule", module)

		if v4.VERBOSE_LOADING then
			newPrint(("Loading PARALLEL module '%s'"):format(module.Name))
		end

		local now = tick()

		if not baseScript:GetAttribute("Required") then
			baseScript:GetAttributeChangedSignal("Required"):Wait()
		end

		local now2 = tick()

		if v4.VERBOSE_LOADING and not baseScript:GetAttribute("Errored") then
			newPrint(`>> Loaded PARALLEL module {module.Name}`, ("(took %.3f seconds)"):format(now2 - now))
		elseif baseScript:GetAttribute("Errored") then
			newWarn(`>> Failed to load PARALLEL module {module.Name}`, ("(took %.3f seconds)"):format(now2 - now))
		end

		v3.Load[module] = clone
		v2.Load[module] = true
		v2.Init[module] = true
		v2.Start[module] = true
	else
		if v4.VERBOSE_LOADING then
			newPrint(("Loading module '%s'"):format(module.Name))
		end

		local thread = coroutine.running()
		local lastTime = tick()
		local now = nil
		local v7 = false
		local v8 = ""
		local thread2 = task.spawn(function()
			local success, result = pcall(function()
				return require(module)
			end)

			if success then
				v2.Load[module] = result

				if result.Init then
					v2.Init[module] = false
				end

				if result.Start then
					v2.Start[module] = false
				end

				v7 = true
			else
				v8 = result
			end

			now = tick()

			if coroutine.status(thread) == "suspended" then
				task.spawn(thread)
			end
		end)

		if not now then
			now = tick()
		end

		if coroutine.status(thread2) == "suspended" then
			local thread3 = task.spawn(function()
				task.wait(v4.YIELD_THRESHOLD)

				while true do
					if coroutine.status(thread2) == "suspended" then
						newWarn(
							`>> Loading Module '{module.Name}' is taking a while!`,
							("(%.3f seconds elapsed)"):format(tick() - lastTime)
						)
					end

					task.wait(5)
				end
			end)
			coroutine.yield()

			if coroutine.status(thread3) ~= "dead" then
				task.cancel(thread3)
			end
		end

		if v4.VERBOSE_LOADING and v7 then
			newPrint(`>> Loaded module {module.Name}`, ("(took %.3f seconds)"):format(now - lastTime))
		elseif not v7 then
			newWarn(`>> Failed to load module {module.Name}`, ("(took %.3f seconds)\n%s"):format(now - lastTime, v8))
		end

		if v4.VERBOSE_LOADING then
			newPrint(("Loading module '%s'"):format(module.Name))
		end
	end
end

local function initializeModule(object, module)
	if v3.Load[module] then
		local baseScript = v3.Load[module]:FindFirstChildWhichIsA("BaseScript")
		v3.Load[module]:SendMessage("InitModule")

		if v4.VERBOSE_LOADING then
			newPrint(("Initializing PARALLEL module '%s'"):format(baseScript.Name))
		end

		local now = tick()

		if not baseScript:GetAttribute("Initialized") then
			baseScript:GetAttributeChangedSignal("Initialized"):Wait()
		end

		local now2 = tick()

		if v4.VERBOSE_LOADING and not baseScript:GetAttribute("Errored") then
			newPrint(`>> Initialized PARALLEL module {baseScript.Name}`, ("(took %.3f seconds)"):format(now2 - now))
		elseif baseScript:GetAttribute("Errored") then
			newWarn(`>> Failed to init PARALLEL module {baseScript.Name}`, ("(took %.3f seconds)"):format(now2 - now))
		end
	else
		if not object.Init then
			return
		end

		if v4.VERBOSE_LOADING then
			newPrint(("Initializing module '%s'"):format(module.Name))
		end

		local thread = coroutine.running()
		local lastTime = tick()
		local now = nil
		local v7 = false
		local v8 = ""
		local thread2 = task.spawn(function()
			local success, result = pcall(function()
				object:Init()
			end)
			v7 = success

			if success then
				v2.Init[module] = true
			else
				v8 = result
			end

			now = tick()

			if coroutine.status(thread) == "suspended" then
				task.spawn(thread)
			end
		end)

		if not now then
			now = tick()
		end

		if coroutine.status(thread2) == "suspended" then
			local thread3 = task.spawn(function()
				task.wait(v4.YIELD_THRESHOLD)

				while true do
					if coroutine.status(thread2) == "suspended" then
						newWarn(
							`>> :Init() for Module '{module.Name}' is taking a while!`,
							("(%.3f seconds elapsed)"):format(tick() - lastTime)
						)
					end

					task.wait(5)
				end
			end)
			coroutine.yield()

			if coroutine.status(thread3) ~= "dead" then
				task.cancel(thread3)
			end
		end

		if v4.VERBOSE_LOADING and v7 then
			newPrint(`>> Initialized module {module.Name}`, ("(took %.3f seconds)"):format(now - lastTime))
		elseif not v7 then
			newWarn(`>> Failed to init module {module.Name}`, ("(took %.3f seconds)\n%s"):format(now - lastTime, v8))
		end
	end
end

local function startModule(object, module)
	if v3.Load[module] then
		local baseScript = v3.Load[module]:FindFirstChildWhichIsA("BaseScript")
		v3.Load[module]:SendMessage("StartModule")

		if v4.VERBOSE_LOADING then
			newPrint(("Starting PARALLEL module '%s'"):format(baseScript.Name))
		end

		local now = tick()

		if not baseScript:GetAttribute("Started") then
			baseScript:GetAttributeChangedSignal("Started"):Wait()
		end

		local now2 = tick()

		if v4.VERBOSE_LOADING and not baseScript:GetAttribute("Errored") then
			newPrint(`>> Started PARALLEL module {baseScript.Name}`, ("(took %.3f seconds)"):format(now2 - now))
		elseif baseScript:GetAttribute("Errored") then
			newWarn(`>> Failed to start PARALLEL module {baseScript.Name}`, ("(took %.3f seconds)"):format(now2 - now))
		end
	else
		if not object.Start then
			return
		end

		if v4.VERBOSE_LOADING then
			newPrint(("Starting module '%s'"):format(module.Name))
		end

		local thread = coroutine.running()
		local lastTime = tick()
		local now = nil
		local v7 = false
		local v8 = ""
		local thread2 = task.spawn(function()
			local success, result = pcall(function()
				object:Start()
			end)
			v7 = success

			if success then
				v2.Start[module] = true
			else
				v8 = result
			end

			now = tick()

			if coroutine.status(thread) == "suspended" then
				task.spawn(thread)
			end
		end)

		if not now then
			now = tick()
		end

		if coroutine.status(thread2) == "suspended" then
			local thread3 = task.spawn(function()
				task.wait(v4.YIELD_THRESHOLD)

				while true do
					if coroutine.status(thread2) == "suspended" then
						newWarn(
							`>> :Start() for Module '{module.Name}' is taking a while!`,
							("(%.3f seconds elapsed)"):format(tick() - lastTime)
						)
					end

					task.wait(5)
				end
			end)
			coroutine.yield()

			if coroutine.status(thread3) ~= "dead" then
				task.cancel(thread3)
			end
		end

		if v4.VERBOSE_LOADING and v7 then
			newPrint(`>> Started module {module.Name}`, ("(took %.3f seconds)"):format(now - lastTime))
		elseif not v7 then
			newWarn(`>> Failed to start module {module.Name}`, ("(took %.3f seconds)\n%s"):format(now - lastTime, v8))
		end
	end
end

local function getModules(list)
	local moduleScripts = {}

	for _, folder in ipairs(list) do
		assert(true, "class is invalid or nil")
		assert(folder and typeof(folder) == "Instance", "searchIn is invalid or nil")
		local moduleScripts2 = {}

		for _, moduleScript in pairs(folder:GetDescendants()) do
			if moduleScript:IsA("ModuleScript") then
				table.insert(moduleScripts2, moduleScript)
			end
		end

		local v7 = folder
		moduleScripts = mergeArrays(moduleScripts, filter(moduleScripts2, function(p) -- inferred equivalent call
			return keepModule(v7, p)
		end))
	end

	if v4.USE_COLLECTION_SERVICE and loaderTag ~= "" then
		for _, moduleScript in CollectionService:GetTagged(loaderTag) do
			if moduleScript:IsA("ModuleScript") then
				if keepModule(moduleScript.Parent, moduleScript) and not table.find(moduleScripts, moduleScript) then
					table.insert(moduleScripts, moduleScript)
				end
			else
				warn(`item: {moduleScript} with tag: {loaderTag} is not a module script!`)
			end
		end
	end

	table.sort(moduleScripts, function(a, b)
		local loaderPriority = a:GetAttribute("LoaderPriority")
		local loaderPriority2 = b:GetAttribute("LoaderPriority")

		if loaderPriority and loaderPriority2 then
			return loaderPriority2 < loaderPriority
		end

		if loaderPriority and not loaderPriority2 then
			return true
		end

		if loaderPriority2 and not loaderPriority then
		end

		return false
	end)
	return moduleScripts
end

local function start(...)
	local v7 = { ... }

	if isClient and v4.WAIT_FOR_SERVER and not workspace:GetAttribute("ServerLoaded") then
		workspace:GetAttributeChangedSignal("ServerLoaded"):Wait()
	end

	if v4.VERBOSE_LOADING then
		newWarn("=== LOADING MODULES ===")
		local modules = getModules(v7)

		for _, module in modules do
			loadModule(module)
		end

		newWarn("=== INITIALIZING MODULES ===")

		for _, module in modules do
			if v2.Load[module] then
				initializeModule(v2.Load[module], module)
			end
		end

		newWarn("=== STARTING MODULES ===")

		for _, module in modules do
			if v2.Load[module] then
				startModule(v2.Load[module], module)
			end
		end

		newWarn("=== LOADING FINISHED ===")
	else
		local modules = getModules(v7)

		for _, module in modules do
			loadModule(module)
		end

		for _, module in modules do
			if v2.Load[module] and v2.Load[module] then
				initializeModule(v2.Load[module], module)
			end
		end

		for _, module in modules do
			if v2.Load[module] and v2.Load[module] then
				startModule(v2.Load[module], module)
			end
		end
	end

	workspace:SetAttribute(`{v6}Loaded`, true)

	if RunService:IsClient() then
		v:FireServer()
	end
end

local function startCustom(callback, ...)
	keepModule = callback
	start(...)
end

local function isClientLoaded(instance)
	return instance:GetAttribute("_ModulesLoaded") == true
end

local function waitForLoadedClient(instance)
	if instance:GetAttribute("_ModulesLoaded") then
		return true
	end

	return waitForEither(
		instance:GetAttributeChangedSignal("_ModulesLoaded"),
		instance:GetPropertyChangedSignal("Parent")
	)
end

local function changeSettings(p)
	v4 = reconcile(p, v4)
end

if not isClient then
	v.OnServerEvent:Connect(function(instance)
		instance:SetAttribute("_ModulesLoaded", true)
	end)
end

return {
	Start = start,
	StartCustom = startCustom,
	ChangeSettings = changeSettings,
	IsClientLoaded = isClientLoaded,
	WaitForLoadedClient = waitForLoadedClient
}