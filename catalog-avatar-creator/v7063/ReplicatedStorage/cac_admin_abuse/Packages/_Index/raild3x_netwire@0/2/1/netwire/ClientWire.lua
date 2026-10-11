local RunService = game:GetService("RunService")
local Remotes = script.Parent.Remotes
local parent = script.Parent.Parent
local Promise = require(parent.Promise)
local Janitor = require(parent.Janitor)
local Signal = require(parent.Signal)
local Symbol = require(parent.Symbol)
local Comm = require(parent.Comm)
local ClientComm = Comm.ClientComm
local ClientRemoteProxy = require(script.Parent.ClientRemoteProxy)
local ClientPromiseConversionMiddleware = require(script.Parent.ClientPromiseConversionMiddleware)
local symbol = Symbol("NAME")
local symbol2 = Symbol("COMM")
local symbol3 = Symbol("JANITOR")
local symbol4 = Symbol("NEW_IDX_SIG")
local _ = { Function = "RF", Event = "RE", Property = "RP" }
local v = {}
local v2 = Signal.new()
local ClientWire = { PromiseConversionMiddleware = ClientPromiseConversionMiddleware }

function ClientWire.indexReady(p, p2: string)
	return ClientWire.onReady(p):andThen(function(p3)
		if rawget(p3, p2) then
			return (rawget(p3, p2))
		end

		return Promise.fromEvent(p3[symbol4], function(p4, _, _)
			return p4 == p2
		end):andThen(function(_, _, p4)
			return p4
		end)
	end)
end

ClientWire.promiseIndex = ClientWire.indexReady

function ClientWire.onReady(value)
	return Promise.new(function(callback)
		if typeof(value) == "string" then
			value = v[value]
		end

		if not value then
			callback(Promise.fromEvent(v2, function(p)
				return p[symbol] == value
			end))
		end

		callback(value)
	end):andThen(function(p)
		if ClientWire.isReady(p) then
			return p
		end

		return p[symbol2]:andThenReturn(p)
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
	return not Promise.is(value[symbol2])
end

function ClientWire:destroy()
	if not v[self[symbol]] then
		warn("Attempted to destroy an uncached ClientNetWire")
		return
	end

	v[self[symbol]] = nil
	self[symbol3]:Destroy()
	self[symbol3] = nil
	self[symbol2] = nil
	warn("Clearing NetWire cache for " .. self[symbol])
end

function ClientWire.getClient(p: string)
	return v[p]
end

local class = {}
class.ClassName = "ClientNetWire"

function class.__index(p, p2)
	if ClientWire.isReady(p) then
		warn(`Index '{p2}' is not yet initialized in this ClientNetWire. Use NetWire.promiseIndex to wait for the index.`)
	else
		warn(`Attempted to index '{p2}' in a ClientNetWire that is not ready. Use NetWire.promiseWire to wait for the ClientNetWire to be ready. Also ensure the server side is actually being setup.`)
	end

	local v3 = ClientRemoteProxy.new()
	rawset(p, p2, v3)
	return v3
end

function class.__newindex(_, p, p2)
	error(`Attempted to set index '{p}' to '{p2}' in a ClientNetWire. ClientNetWires are read-only.`)
end

function class.new(value: string)
	assert(RunService:IsClient(), "ClientNetWire.new can only be called from the client")
	assert(type(value) == "string", "ClientNetWire.new expects a string for the nameSpace parameter")

	if v[value] then
		return v[value]
	end

	local v3 = { [symbol] = value, [symbol3] = Janitor.new(), [symbol4] = Signal.new() }
	v3[symbol2] = v3[symbol3]:AddPromise(Promise.new(function(callback, callback2)
		if not RunService:IsRunning() then
			callback2("ClientNetWire.new can only be called from a running server")
		end

		local v4 = ClientComm.new(Remotes, true, value)
		local instancesFolder = v4._instancesFolder
		v3[symbol3]:Add(v4)
		v3[symbol3]:LinkToInstance(instancesFolder)

		local function SetIndex(name, p, p2) -- 3 equivalent calls inferred from this helper
			if ClientRemoteProxy.is((rawget(v3, name))) then
				rawget(v3, name):_SetRemote(p2, p)
			end

			rawset(v3, name, p2)
			v3[symbol4]:Fire(name, p, p2)
		end

		local function LoadFolder(instance)
			if not instance then
				return
			end

			local v5 = nil
			local onChildAdded

			if instance.Name == "RF" then
				onChildAdded = function(remoteFunction)
					if not remoteFunction:IsA("RemoteFunction") then
						return
					end

					local v6 = {}
					table.insert(v6, 1, ClientPromiseConversionMiddleware)
					local v7 = v4:GetFunction(remoteFunction.Name, v6)

					local function fn(_, ...)
						return v7(...)
					end

					SetIndex(remoteFunction.Name, "RF", fn) -- inferred equivalent call
				end
			elseif instance.Name == "RE" then
				onChildAdded = function(remoteEvent)
					if not remoteEvent:IsA("RemoteEvent") then
						return
					end

					local signal = v4:GetSignal(remoteEvent.Name)
					SetIndex(remoteEvent.Name, "RE", signal) -- inferred equivalent call
				end
			else
				onChildAdded = instance.Name == "RP" and function(remoteEvent)
					if not remoteEvent:IsA("RemoteEvent") then
						return
					end

					local property = v4:GetProperty(remoteEvent.Name)
					SetIndex(remoteEvent.Name, "RP", property) -- inferred equivalent call
				end or v5
			end

			for _, child in ipairs(instance:GetChildren()) do
				onChildAdded(child)
			end

			instance.ChildAdded:Connect(onChildAdded)
		end

		v3[symbol3]:Add(instancesFolder.ChildAdded:Connect(LoadFolder))
		LoadFolder(instancesFolder:FindFirstChild("RF"))
		LoadFolder(instancesFolder:FindFirstChild("RE"))
		LoadFolder(instancesFolder:FindFirstChild("RP"))
		v3[symbol2] = v4
		callback(v4)
	end))
	setmetatable(v3, class)
	v[value] = v3
	v3[symbol3]:Add(function()
		v[value] = nil
	end)
	v2:Fire(v3)
	return v3
end

ClientWire.Client = class

function ClientWire.__call(_, ...)
	return class.new(...)
end

class = setmetatable(class, ClientWire)
return ClientWire