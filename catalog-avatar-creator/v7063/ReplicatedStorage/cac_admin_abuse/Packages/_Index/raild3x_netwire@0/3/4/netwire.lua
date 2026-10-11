local RunService = game:GetService("RunService")
local ServerWire = require(script.ServerWire)
local ClientWire = require(script.ClientWire)
local Netwire = { Server = ServerWire, Client = ClientWire }
setmetatable(Netwire, {
	__call = function(_, ...)
		if RunService:IsServer() then
			return ServerWire(...)
		end

		return ClientWire(...)
	end,
	__index = function(_, p)
		if RunService:IsServer() then
			return ServerWire[p]
		end

		return ClientWire[p]
	end,
	__metatable = "Dont look at me!"
})
return Netwire