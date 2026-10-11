local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RequireOnRails = require(script.Parent.RequireOnRails)
local v = { "VFXForge_EmitModule" }
local name = script.Parent.Name

local function fn(instance)
	local v2 = table.find(v, instance.Name) ~= nil
	local isDescendant = instance:IsDescendantOf(ReplicatedStorage[name].Shared.VFX.VFXForge_EmitModule)
	local isDescendant2 = instance:IsDescendantOf(ReplicatedStorage[name].Packages._Index)
	return v2 or isDescendant or isDescendant2
end

if RunService:IsClient() then
	return (RequireOnRails.create({
		Ancestors = {
			Client = ReplicatedStorage[name].Client,
			Shared = ReplicatedStorage[name].Shared,
			Packages = ReplicatedStorage[name].Packages
		},
		IgnorePredicate = fn
	}))
end

local ServerScriptService = game:GetService("ServerScriptService")
return (RequireOnRails.create({
	Ancestors = {
		Server = ServerScriptService[name].Server,
		Shared = ReplicatedStorage[name].Shared,
		Packages = ReplicatedStorage[name].Packages
	},
	IgnorePredicate = fn
}))