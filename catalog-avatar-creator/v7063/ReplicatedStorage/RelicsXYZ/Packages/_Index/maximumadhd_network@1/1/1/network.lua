local parent = script.Parent
local RunContext = require(parent.RunContext)
local Players = game:GetService("Players")
local Client = require(script.Client)
local Server = require(script.Server)
require(script.Types)
local Remotes = require(script.Remotes)
local Unreliable = Remotes.Unreliable
local Reliable = Remotes.Reliable
local class = {}
class.__index = class

function class:Server()
	return assert(self._server, "Server events can only be accessed from the server!")
end

function class:Client()
	return assert(self._client, "Client events can only be accessed from the client!")
end

local v = {}

local function fn(...)
	return ...
end

local function newEvent(value, callback)
	local name, reliable

	if type(value) == "string" then
		name = value
		reliable = true
	else
		name = value.Name

		if value.Reliable == nil then
			if value.Unreliable == nil then
				reliable = true
			else
				reliable = not value.Unreliable
			end
		else
			reliable = value.Reliable
		end
	end

	assert(name, "Event name must be provided!")
	assert(callback, "Event validator must be provided!")
	local object = setmetatable({ Id = name, Reliable = reliable, _client = nil, _server = nil }, class)

	if v[name] then
		error(`Event with name {name} already exists!`)
	end

	v[name] = object

	if RunContext.IsEdit then
		local server = Server.new(name, callback)
		local client = Client.new(name, callback)
		server.Dispatch:Connect(function(_, ...)
			if pcall(callback, ...) and client.Receiver then
				client.Receiver(...)
			end
		end)
		client.Dispatch:Connect(function(...)
			if pcall(callback, ...) then
				local localPlayer = Players.LocalPlayer

				if localPlayer and server.Receiver then
					server.Receiver(localPlayer, ...)
				end
			end
		end)
		object._server = server
		object._client = client
	elseif RunContext.IsServer then
		local server = Server.new(name, callback)
		server.Dispatch:Connect(function(player, ...)
			if pcall(callback, ...) then
				if reliable then
					Reliable:FireClient(player, name, ...)
				else
					Unreliable:FireClient(player, name, ...)
				end
			end
		end)
		object._server = server
	elseif RunContext.IsClient then
		local client = Client.new(name, callback)
		client.Dispatch:Connect(function(...)
			if pcall(callback, ...) then
				if reliable then
					Reliable:FireServer(name, ...)
				else
					Unreliable:FireServer(name, ...)
				end
			end
		end)
		object._client = client
	end

	return object
end

local function newReliableEventImpl(name: string, p)
	return (newEvent({ Name = name, Reliable = true }, p or fn))
end

local function newUnreliableEventImpl(name: string, p)
	return (newEvent({ Name = name, Unreliable = true }, p or fn))
end

local function createEventReceiver(flag: boolean, p: number, callback) -- 4 equivalent calls inferred from this helper
	return function(...)
		local v2 = { ... }
		local v3 = table.remove(v2, p)
		local v4 = v3 and v[v3]

		if v4 and v4.Reliable == flag then
			callback(v4, table.unpack(v2))
		end
	end
end

if RunContext.IsServer then
	local function onServerReceive(object, p, ...)
		local server = object:Server()

		if server.Receiver then
			server.Receiver(p, ...)
		end
	end

	Unreliable.OnServerEvent:Connect(createEventReceiver(false, 2, onServerReceive)) -- inferred equivalent call
	Reliable.OnServerEvent:Connect(createEventReceiver(true, 2, onServerReceive)) -- inferred equivalent call
elseif RunContext.IsClient then
	local function onClientReceive(object, ...)
		local client = object:Client()

		if client.Receiver then
			client.Receiver(...)
		end
	end

	Unreliable.OnClientEvent:Connect(createEventReceiver(false, 1, onClientReceive)) -- inferred equivalent call
	Reliable.OnClientEvent:Connect(createEventReceiver(true, 1, onClientReceive)) -- inferred equivalent call
end

return table.freeze({
	Event = newEvent,
	ReliableEvent = newReliableEventImpl,
	UnreliableEvent = newUnreliableEventImpl
})