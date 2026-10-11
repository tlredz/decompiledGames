local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
require("@Shared/Types")
local module = require("@Packages/Promise")
local VFXForge_EmitModule = require(script.Parent.VFXForge_EmitModule)
local v

if RunService:IsServer() then
	v = Instance.new("RemoteEvent")
	v.Name = "EmitEvent"
	v.Parent = script.Parent
else
	v = script.Parent:WaitForChild("EmitEvent")
end

VFXForge_EmitModule.init()

local function Emit(...)
	if not RunService:IsServer() then
		return VFXForge_EmitModule.emit(...).Finished
	end

	v:FireAllClients(#{ ... }, ...)
	return module.resolve()
end

if RunService:IsClient() then
	v.OnClientEvent:Connect(function(p: number, ...)
		if p == #{ ... } then
			Emit(...)
		else
			warn("Received EmitEvent with unexpected number of instances. Expected:", p, "Received:", #{ ... })
		end
	end)
end

return Emit