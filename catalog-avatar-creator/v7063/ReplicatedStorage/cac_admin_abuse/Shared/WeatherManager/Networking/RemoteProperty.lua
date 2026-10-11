local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local parent = script.Parent.Parent.Parent
local module = require("@Packages/Promise")
local isServer = RunService:IsServer()

local function getFolder() -- 1 equivalent call inferred from this helper
	return script
end

local RemoteProperty = {}
RemoteProperty.__index = RemoteProperty

function RemoteProperty.new(childName: string, p)
	assert(isServer, "RemoteProperty.new can only be called on the server")
	local object = setmetatable({}, RemoteProperty)
	local folder = getFolder() -- inferred equivalent call
	assert(not folder:FindFirstChild(childName), "RemoteProperty with name '" .. childName .. "' already exists")
	local remoteEvent = Instance.new("RemoteEvent")
	remoteEvent.Name = childName
	remoteEvent.Parent = folder
	object._remote = remoteEvent
	object._value = p
	object._playerValues = {}
	object._name = childName
	remoteEvent.OnServerEvent:Connect(function(player)
		remoteEvent:FireClient(player, object:GetFor(player))
	end)
	object._playerRemovingConn = Players.PlayerRemoving:Connect(function(player)
		object._playerValues[player] = nil
	end)
	return object
end

function RemoteProperty.fromServer(name: string)
	assert(not isServer, "RemoteProperty.fromServer can only be called on the client")
	local object = setmetatable({}, RemoteProperty)
	local child = script:WaitForChild(name, 10)

	if not child then
		error("RemoteProperty " .. name .. " not found on server")
	end

	object._remote = child
	object._name = name
	object._observers = {}
	object._value = nil
	object._initialized = false
	object._readyCallbacks = {}
	child.OnClientEvent:Connect(function(p)
		object._value = p
		local initialized = object._initialized
		object._initialized = true

		for _, callback in object._observers do
			task.spawn(callback, p)
		end

		if not initialized then
			for _, callback in object._readyCallbacks do
				task.spawn(callback)
			end

			object._readyCallbacks = {}
		end
	end)
	child:FireServer()
	return object
end

function RemoteProperty:Set(p)
	assert(isServer, "RemoteProperty:Set can only be called on the server")
	self._value = p
	self._remote:FireAllClients(p)
end

function RemoteProperty:SetFor(player, p)
	assert(isServer, "RemoteProperty:SetFor can only be called on the server")
	self._playerValues[player] = p
	self._remote:FireClient(player, p)
end

function RemoteProperty:GetFor(p)
	assert(isServer, "RemoteProperty:GetFor can only be called on the server")
	local playerValue = self._playerValues[p]

	if playerValue == nil then
		return self._value
	end

	return playerValue
end

function RemoteProperty:ClearFor(p)
	assert(isServer, "RemoteProperty:ClearFor can only be called on the server")
	self._playerValues[p] = nil
end

function RemoteProperty:Get()
	return self._value
end

function RemoteProperty:Observe(callback)
	assert(not isServer, "RemoteProperty:Observe can only be called on the client")

	if not self._observers then
		self._observers = {}
	end

	table.insert(self._observers, callback)

	if self._initialized then
		task.spawn(callback, self._value)
	end

	return function()
		local index = table.find(self._observers, callback)

		if index then
			table.remove(self._observers, index)
		end
	end
end

function RemoteProperty:IsReady()
	assert(not isServer, "RemoteProperty:IsReady can only be called on the client")
	return self._initialized or false
end

function RemoteProperty:OnReady()
	assert(not isServer, "RemoteProperty:OnReady can only be called on the client")

	if self._initialized then
		return module.resolve()
	end

	return module.new(function(p)
		if not self._readyCallbacks then
			self._readyCallbacks = {}
		end

		table.insert(self._readyCallbacks, p)
	end)
end

function RemoteProperty:Destroy()
	assert(isServer, "RemoteProperty:Destroy can only be called on the server")

	if self._playerRemovingConn then
		self._playerRemovingConn:Disconnect()
		self._playerRemovingConn = nil
	end

	table.clear(self._playerValues)
	self._remote:Destroy()
end

return RemoteProperty