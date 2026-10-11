local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = script.Parent:FindFirstChild("Remotes")
local parent = script.Parent.Parent
local Comm = require(parent.Comm)
local ServerComm = Comm.ServerComm
local Markers = require(script.Parent.Markers)
require(script.Parent.NetWireTypes)
local Shared = require(script.Parent.Shared)
local ServerPromiseConversionMiddleware = require(script.Parent.Utils.ServerPromiseConversionMiddleware)
local NAME_KEY = Shared.NAME_KEY
local COMM_KEY = Shared.COMM_KEY
local SIGNAL_MARKER = Markers._SIGNAL_MARKER
local UNRELIABLE_SIGNAL_MARKER = Markers._UNRELIABLE_SIGNAL_MARKER
local PROPERTY_MARKER = Markers._PROPERTY_MARKER
local v = {}

local function autoRegister(object, p: string, value)
	if type(value) == "function" then
		object:RegisterMethod(p, value)
	else
		if type(value) ~= "table" then
			return false
		end

		local v2 = value[1]

		if v2 == SIGNAL_MARKER then
			object:RegisterEvent(p, false, table.unpack(value, 2))
		elseif v2 == UNRELIABLE_SIGNAL_MARKER then
			object:RegisterEvent(p, true, table.unpack(value, 2))
		elseif v2 == PROPERTY_MARKER then
			object:RegisterProperty(p, table.unpack(value, 2))
		else
			return false
		end
	end

	return true
end

local function parseTable(p, client)
	for k, item in pairs(client) do
		if not autoRegister(p, k, item) then
			warn("Unsupported Value in table:", item, "at key:", k, "\n", debug.traceback())
		end
	end
end

local function setServer(p, state) -- 1 equivalent call inferred from this helper
	rawset(p, "Server", state)
end

local ServerWire = { ClassName = "ServerNetWire" }
local v2 = {}
local v3 = {
	__index = v2,
	__newindex = function(p, p2: string, p3)
		if not autoRegister(p, p2, p3) then
			warn("Attempted to set unexpected Value in ServerNetWire table:", p3, "at key:", p2)
			rawset(p, p2, p3)
		end

		return p3
	end
}
table.freeze(v3)
v2.ClassName = "ServerNetWire"

function ServerWire.new(value)
	if typeof(value) == "table" then
		return ServerWire.setupServiceNetworking(value)
	end

	assert(RunService:IsServer(), "ServerNetWire.new can only be called from the server")
	assert(type(value) == "string", "ServerNetWire.new expects a string for the nameSpace parameter")

	if v[value] then
		return v[value]
	end

	local v4 = {
		Server = nil,
		[""] = nil,
		[NAME_KEY] = value,
		[COMM_KEY] = ServerComm.new(Remotes, value)
	}
	setmetatable(v4, v3)
	v[value] = v4
	return v4
end

function ServerWire:setupServiceNetworking()
	assert(RunService:IsServer(), "ServerNetWire.fromService can only be called from the server")
	assert(
		typeof(self.Client) == "table",
		"ServerNetWire.fromService expects a table for the service parameter with a Client key"
	)
	local name = self.Name

	if not name then
		local roam = ReplicatedStorage:FindFirstChild("Roam", true)

		if roam then
			local module = require(roam)
			name = module.getNameFromService(self)
		end
	end

	assert(
		typeof(name) == "string",
		"ServerNetWire.fromService expects a string for the service parameter with a Name key"
	)

	if v[name] then
		return v[name]
	end

	local client = ServerWire.new(name)
	setServer(client, self) -- inferred equivalent call
	parseTable(client, self.Client)
	self.Client = client
	return client
end

ServerWire.fromService = ServerWire.setupServiceNetworking

function v2:Destroy()
	v[self[NAME_KEY]] = nil
	self[COMM_KEY]:Destroy()
end

function v2:RegisterEvent(value: string, flag: boolean?, p, p2)
	assert(type(value) == "string", "ServerNetWire:RegisterEvent expects a string for the eventName parameter")
	assert(not rawget(self, value), "ServerNetWire:RegisterEvent expects the eventName to not already exist")
	rawset(self, value, self[COMM_KEY]:CreateSignal(value, flag, p, p2))
end

function v2:RegisterProperty(value: string, p, p2, p3)
	assert(type(value) == "string", "ServerNetWire:RegisterProperty expects a string for the propertyName parameter")
	assert(not rawget(self, value), "ServerNetWire:RegisterProperty expects the propertyName to not already exist")
	rawset(self, value, self[COMM_KEY]:CreateProperty(value, p, p2, p3))
end

function v2:RegisterMethod(value: string, callback, p, p2, options)
	assert(type(value) == "string", "ServerNetWire:RegisterFunction expects a string for the functionName parameter")
	assert(type(callback) == "function", "ServerNetWire:RegisterFunction expects a function for the callback parameter")
	assert(not rawget(self, value), "ServerNetWire:RegisterFunction expects the functionName to not already exist")
	local v4 = p or self
	rawset(v4, value, callback)
	local ServerPromiseConversionMiddlewares = options or {}
	assert(
		typeof(ServerPromiseConversionMiddlewares) == "table",
		"ServerNetWire:RegisterFunction expects a table for the outboundMiddleware parameter"
	)
	table.insert(ServerPromiseConversionMiddlewares, ServerPromiseConversionMiddleware)
	self[COMM_KEY]:WrapMethod(v4, value, p2, ServerPromiseConversionMiddlewares)
end

ServerWire.createEvent = Markers.createEvent
ServerWire.createUnreliableEvent = Markers.createUnreliableEvent
ServerWire.createProperty = Markers.createProperty
setmetatable(ServerWire, {
	__call = function(_, ...)
		return ServerWire.new(...)
	end,
	__metatable = ServerWire
})
ServerWire.Server = setmetatable({}, {
	__call = function(_, ...)
		return ServerWire.new(...)
	end,
	__index = ServerWire,
	__metatable = ServerWire
})
return ServerWire