local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if not RunService:IsRunning() then
	return function(p)
		local remoteFunction = Instance.new("RemoteFunction")
		remoteFunction.Name = "Mock" .. p
		return remoteFunction
	end
end

if RunService:IsServer() then
	return function(name)
		assert(type(name) == "string")
		local parent = ReplicatedStorage:FindFirstChild("RemoteFunctions")

		if not parent then
			parent = Instance.new("Folder")
			parent.Name = "RemoteFunctions"
			parent.Parent = ReplicatedStorage
		end

		local child = parent:FindFirstChild(name)

		if child then
			return child
		end

		local remoteFunction = Instance.new("RemoteFunction")
		remoteFunction.Name = name
		remoteFunction.Parent = parent
		return remoteFunction
	end
end

return function(childName)
	assert(type(childName) == "string")
	return ReplicatedStorage:WaitForChild("RemoteFunctions"):WaitForChild(childName)
end