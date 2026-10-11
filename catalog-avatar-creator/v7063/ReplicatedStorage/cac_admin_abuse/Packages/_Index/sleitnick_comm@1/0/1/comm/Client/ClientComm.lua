local parentModule = require(script.Parent)
require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)
local ClientComm = {}
ClientComm.__index = ClientComm

function ClientComm.new(instance, usePromise: boolean, p: string?)
	assert(not Util.IsServer, "ClientComm must be constructed from the client")
	assert(typeof(instance) == "Instance", "Parent must be of type Instance")
	local defaultCommFolderName = Util.DefaultCommFolderName
	local v = p or defaultCommFolderName
	local child = instance:WaitForChild(v, Util.WaitForChildTimeout)
	assert(child ~= nil, "Could not find namespace for ClientComm in parent: " .. v)
	local object = setmetatable({}, ClientComm)
	object._instancesFolder = child
	object._usePromise = usePromise
	return object
end

function ClientComm:GetFunction(p: string, p2, p3)
	return parentModule.GetFunction(self._instancesFolder, p, self._usePromise, p2, p3)
end

function ClientComm:GetSignal(p: string, p2, p3)
	return parentModule.GetSignal(self._instancesFolder, p, p2, p3)
end

function ClientComm:GetProperty(p: string, p2, p3)
	return parentModule.GetProperty(self._instancesFolder, p, p2, p3)
end

function ClientComm:BuildObject(p, p2)
	local result = {}
	local rf = self._instancesFolder:FindFirstChild("RF")
	local re = self._instancesFolder:FindFirstChild("RE")
	local rp = self._instancesFolder:FindFirstChild("RP")

	if rf then
		for _, remoteFunction in rf:GetChildren() do
			if not remoteFunction:IsA("RemoteFunction") then
				continue
			end

			local v = self:GetFunction(remoteFunction.Name, p, p2)

			result[remoteFunction.Name] = function(_, ...)
				return v(...)
			end
		end
	end

	if re then
		for _, child in re:GetChildren() do
			if child:IsA("RemoteEvent") or child:IsA("UnreliableRemoteEvent") then
				result[child.Name] = self:GetSignal(child.Name, p, p2)
			end
		end
	end

	if rp then
		for _, remoteEvent in rp:GetChildren() do
			if remoteEvent:IsA("RemoteEvent") then
				result[remoteEvent.Name] = self:GetProperty(remoteEvent.Name, p, p2)
			end
		end
	end

	return result
end

function ClientComm.Destroy(_) end

return ClientComm