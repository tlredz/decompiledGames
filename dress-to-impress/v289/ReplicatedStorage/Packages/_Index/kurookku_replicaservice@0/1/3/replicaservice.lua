local RunService = game:GetService("RunService")

if RunService:IsServer() then
	return require(script.ReplicaService)
end

local ReplicaService = script:FindFirstChild("ReplicaService")

if ReplicaService then
	ReplicaService:Destroy()
end

return require(script.ReplicaController)