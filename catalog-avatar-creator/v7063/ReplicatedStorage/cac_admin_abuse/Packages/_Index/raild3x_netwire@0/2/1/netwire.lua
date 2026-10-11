local RunService = game:GetService("RunService")

if RunService:IsServer() then
	local ServerWire = require(script.ServerWire)
	return ServerWire
end

local ClientWire = require(script.ClientWire)
return ClientWire