local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = script.Parent:FindFirstChild("Remotes")
local parent = script.Parent.Parent
local Comm = require(parent.Comm)
local ServerComm = Comm.ServerComm
local Symbol = require(parent.Symbol)
local ServerPromiseConversionMiddleware = require(script.Parent.ServerPromiseConversionMiddleware)
local symbol = Symbol("NAME")
local symbol2 = Symbol("COMM")
local symbol3 = Symbol("SIGNAL_MARKER")
local symbol4 = Symbol("UNRELIABLE_SIGNAL_MARKER")
local symbol5 = Symbol("PROPERTY_MARKER")
local v = {}
local server = { ClassName = "ServerNetWire" }
server.__index = server

function server:__newindex(p: string, p2)
	if not self:AutoRegister(p, p2) then
		warn("Attempted to set unexpected Value in ServerNetWire table:", p2, "at key:", p)
		rawset(self, p, p2)
	end
end

function server.new(value)
	if typeof(value) == "table" then
		return server.fromService(value)
	end

	assert(RunService:IsServer(), "ServerNetWire.new can only be called from the server")
	assert(type(value) == "string", "ServerNetWire.new expects a string for the nameSpace parameter")

	if v[value] then
		return v[value]
	end

	local v2 = { [symbol] = value, [symbol2] = ServerComm.new(Remotes, value) }
	setmetatable(v2, server)
	v[value] = v2
	return v2
end

function server:setupServiceNetworking()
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

	local client = server.new(name)
	client:SetServer(self)
	client:Parse(self.Client)
	self.Client = client
	return client
end

server.fromService = server.setupServiceNetworking

function server:Destroy()
	v[self[symbol]] = nil
	self[symbol2]:Destroy()
end

function server:Parse(items)
	for k, item in pairs(items) do
		if not self:AutoRegister(k, item) then
			warn("Unsupported Value in table:", item, "at key:", k, "\n", debug.traceback())
		end
	end
end

function server:AutoRegister(p: string, value)
	if type(value) == "function" then
		self:RegisterMethod(p, value)
	else
		if type(value) ~= "table" then
			return false
		end

		local v2 = value[1]

		if v2 == symbol3 then
			self:RegisterEvent(p, false, table.unpack(value, 2))
		elseif v2 == symbol4 then
			self:RegisterEvent(p, true, table.unpack(value, 2))
		elseif v2 == symbol5 then
			self:RegisterProperty(p, table.unpack(value, 2))
		else
			return false
		end
	end

	return true
end

function server:SetServer(p)
	rawset(self, "Server", p)
end

function server:RegisterEvent(value: string, flag: boolean?, p, p2)
	assert(type(value) == "string", "ServerNetWire:RegisterEvent expects a string for the eventName parameter")
	assert(not rawget(self, value), "ServerNetWire:RegisterEvent expects the eventName to not already exist")
	rawset(self, value, self[symbol2]:CreateSignal(value, flag, p, p2))
end

function server:RegisterProperty(value: string, p, _, _)
	assert(type(value) == "string", "ServerNetWire:RegisterProperty expects a string for the propertyName parameter")
	assert(not rawget(self, value), "ServerNetWire:RegisterProperty expects the propertyName to not already exist")
	rawset(self, value, self[symbol2]:CreateProperty(value, p))
end

function server:RegisterMethod(value: string, callback, p, p2, options)
	assert(type(value) == "string", "ServerNetWire:RegisterFunction expects a string for the functionName parameter")
	assert(type(callback) == "function", "ServerNetWire:RegisterFunction expects a function for the callback parameter")
	assert(not rawget(self, value), "ServerNetWire:RegisterFunction expects the functionName to not already exist")
	local v2 = p or self
	rawset(v2, value, callback)
	local ServerPromiseConversionMiddlewares = options or {}
	assert(
		typeof(ServerPromiseConversionMiddlewares) == "table",
		"ServerNetWire:RegisterFunction expects a table for the outboundMiddleware parameter"
	)
	table.insert(ServerPromiseConversionMiddlewares, ServerPromiseConversionMiddleware)
	self[symbol2]:WrapMethod(v2, value, p2, ServerPromiseConversionMiddlewares)
end

local ServerWire = {
	Server = server,
	PromiseConversionMiddleware = ServerPromiseConversionMiddleware,
	setupServiceNetworking = server.setupServiceNetworking,
	__call = function(_, ...)
		return server.new(...)
	end
}
setmetatable(server, ServerWire)
local v2 = {
	__index = function(_, p: string)
		error("Attempted to access an uninitialized NetWire object with key: " .. tostring(p) .. ". | Ensure you have initialized the NetWire object prior to accessing this.")
	end
}

function ServerWire.createEvent(p, p2)
	return (setmetatable({ symbol3, p, p2 }, v2))
end

function ServerWire.createUnreliableEvent(p, p2)
	return (setmetatable({ symbol4, p, p2 }, v2))
end

function ServerWire.createProperty(p, p2, p3)
	return (setmetatable({ symbol5, p, p2, p3 }, v2))
end

function ServerWire.getServer(p: string)
	return v[p]
end

return ServerWire