local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if not RunService:IsRunning() then
	return function(p)
		local remoteEvent = Instance.new("RemoteEvent")
		remoteEvent.Name = "Mock" .. p
		return remoteEvent
	end
end

if RunService:IsServer() then
	return function(name)
		assert(type(name) == "string")
		local parent = ReplicatedStorage:FindFirstChild("RemoteEvents")

		if not parent then
			parent = Instance.new("Folder")
			parent.Name = "RemoteEvents"
			parent.Parent = ReplicatedStorage
		end

		local child = parent:FindFirstChild(name)

		if child then
			return child
		end

		local remoteEvent = Instance.new("RemoteEvent")
		remoteEvent.Name = name
		remoteEvent.Parent = parent
		return remoteEvent
	end
end

return function(childName)
	assert(type(childName) == "string")
	return ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild(childName)
end