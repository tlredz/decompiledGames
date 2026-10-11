local RunService = game:GetService("RunService")
local Remotes = script.Parent.Remotes
local parent = script.Parent.Parent
local Promise = require(parent.Promise)
local Janitor = require(parent.Janitor)
local Signal = require(parent.Signal)
local Comm = require(parent.Comm)
local ClientComm = Comm.ClientComm
require(script.Parent.NetWireTypes)
local Shared = require(script.Parent.Shared)
local ClientRemoteProxy = require(script.Parent.Utils.ClientRemoteProxy)
local ClientPromiseConversionMiddleware = require(script.Parent.Utils.ClientPromiseConversionMiddleware)
local NAME_KEY = Shared.NAME_KEY
local COMM_KEY = Shared.COMM_KEY
local JANI_KEY = Shared.JANI_KEY
local SIG_KEY = Shared.SIG_KEY
local _ = { Function = "RF", Event = "RE", Property = "RP" }
local v = {}
local v2 = Signal.new()
local ClientWire = { ClassName = "ClientNetWire" }
local v3 = {
	__index = function(p, p2)
		if ClientWire.isReady(p) then
			warn(`Index '{p2}' is not yet initialized in this ClientNetWire. Use NetWire.promiseIndex to wait for the index.`)
		else
			warn(`Attempted to index '{p2}' in a ClientNetWire that is not ready or does not exist. Ensure the server side is actually being setup.`)
		end

		local v3 = ClientRemoteProxy.new()
		rawset(p, p2, v3)
		return v3
	end,
	__newindex = function(_, p, p2)
		error(`Attempted to set index '{p}' to '{p2}' in a ClientNetWire. ClientNetWires are read-only.`)
	end
}

function ClientWire.new(value: string)
	assert(RunService:IsClient(), "ClientNetWire.new can only be called from the client")
	assert(type(value) == "string", "ClientNetWire.new expects a string for the nameSpace parameter")

	if v[value] then
		return v[value]
	end

	local v4 = {
		[""] = nil,
		[NAME_KEY] = value,
		[JANI_KEY] = Janitor.new(),
		[SIG_KEY] = Signal.new()
	}
	v4[COMM_KEY] = v4[JANI_KEY]:AddPromise(Promise.new(function(callback, callback2)
		if not RunService:IsRunning() then
			callback2("ClientNetWire.new can only be called from a running server")
		end

		local v5 = ClientComm.new(Remotes, true, value)
		local instancesFolder = v5._instancesFolder
		v4[JANI_KEY]:Add(v5)
		v4[JANI_KEY]:LinkToInstance(instancesFolder)

		local function SetIndex(name, p, p2) -- 3 equivalent calls inferred from this helper
			if ClientRemoteProxy.is((rawget(v4, name))) then
				rawget(v4, name):_SetRemote(p2, p)
			end

			rawset(v4, name, p2)
			v4[SIG_KEY]:Fire(name, p, p2)
		end

		local function LoadFolder(instance)
			if not instance then
				return
			end

			local v6 = nil
			local onChildAdded

			if instance.Name == "RF" then
				onChildAdded = function(remoteFunction)
					if not remoteFunction:IsA("RemoteFunction") then
						return
					end

					local v7 = {}
					table.insert(v7, 1, ClientPromiseConversionMiddleware)
					local v8 = v5:GetFunction(remoteFunction.Name, v7)

					local function fn(_, ...)
						return v8(...)
					end

					SetIndex(remoteFunction.Name, "RF", fn) -- inferred equivalent call
				end
			elseif instance.Name == "RE" then
				onChildAdded = function(instance2)
					if not (instance2:IsA("RemoteEvent") or instance2:IsA("UnreliableRemoteEvent")) then
						return
					end

					local signal = v5:GetSignal(instance2.Name)
					SetIndex(instance2.Name, "RE", signal) -- inferred equivalent call
				end
			else
				onChildAdded = instance.Name == "RP" and function(remoteEvent)
					if not remoteEvent:IsA("RemoteEvent") then
						return
					end

					local property = v5:GetProperty(remoteEvent.Name)
					SetIndex(remoteEvent.Name, "RP", property) -- inferred equivalent call
				end or v6
			end

			for _, child in ipairs(instance:GetChildren()) do
				onChildAdded(child)
			end

			instance.ChildAdded:Connect(onChildAdded)
		end

		v4[JANI_KEY]:Add(instancesFolder.ChildAdded:Connect(LoadFolder))
		LoadFolder(instancesFolder:FindFirstChild("RF"))
		LoadFolder(instancesFolder:FindFirstChild("RE"))
		LoadFolder(instancesFolder:FindFirstChild("RP"))
		v4[COMM_KEY] = v5
		callback(v5)
	end))
	setmetatable(v4, v3)
	v[value] = v4
	v4[JANI_KEY]:Add(function()
		v[value] = nil
	end)
	v2:Fire(v4)
	return v4
end

function ClientWire.onReady(value)
	return Promise.new(function(callback)
		if typeof(value) == "string" then
			value = v[value]
		end

		if not value then
			callback(Promise.fromEvent(v2, function(p)
				return p[NAME_KEY] == value
			end))
		end

		callback(value)
	end):andThen(function(p)
		if ClientWire.isReady(p) then
			return p
		end

		return p[COMM_KEY]:andThenReturn(p)
	end)
end

ClientWire.promiseWire = ClientWire.onReady

function ClientWire.isReady(value)
	if typeof(value) == "string" then
		value = v[value]

		if not value then
			return false
		end
	end

	assert(typeof(value) == "table", "ClientNetWire must be a table")
	return not Promise.is(value[COMM_KEY])
end

function ClientWire.indexReady(p, p2: string)
	return ClientWire.onReady(p):andThen(function(p3)
		if rawget(p3, p2) then
			return (rawget(p3, p2))
		end

		return Promise.fromEvent(p3[SIG_KEY], function(p4, _, _)
			return p4 == p2
		end):andThen(function(_, _, p4)
			return p4
		end)
	end)
end

ClientWire.promiseIndex = ClientWire.indexReady

function ClientWire:destroy()
	if not v[self[NAME_KEY]] then
		warn("Attempted to destroy an uncached ClientNetWire")
		return
	end

	v[self[NAME_KEY]] = nil
	self[JANI_KEY]:Destroy()
	self[JANI_KEY] = nil
	self[COMM_KEY] = nil
	warn("Clearing NetWire cache for " .. self[NAME_KEY])
end

setmetatable(ClientWire, {
	__call = function(_, ...)
		return ClientWire.new(...)
	end,
	__metatable = ClientWire
})
ClientWire.Client = setmetatable({}, {
	__call = function(_, ...)
		return ClientWire.new(...)
	end,
	__index = ClientWire,
	__metatable = ClientWire
})
return ClientWire