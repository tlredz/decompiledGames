local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local CreateGui = require(script.Parent.CreateGui)
return function(registry)
	local cmdrClient = nil

	local function Create(className, name, p) -- 4 equivalent calls inferred from this helper
		local instance = Instance.new(className)
		instance.Name = name
		instance.Parent = p or cmdrClient
		return instance
	end

	cmdrClient = script.Parent.CmdrClient
	cmdrClient.Parent = ReplicatedStorage
	local remoteFunction = Create("RemoteFunction", "CmdrFunction") -- inferred equivalent call
	local remoteEvent = Create("RemoteEvent", "CmdrEvent") -- inferred equivalent call
	Create("Folder", "Commands") -- inferred equivalent call
	Create("Folder", "Types") -- inferred equivalent call
	script.Parent.Shared.Parent = cmdrClient
	registry.ReplicatedRoot = cmdrClient
	registry.RemoteFunction = remoteFunction
	registry.RemoteEvent = remoteEvent
	registry:RegisterTypesIn(script.Parent.BuiltInTypes)
	script.Parent.BuiltInTypes:Destroy()
	script.Parent.BuiltInCommands.Name = "Server commands"

	if StarterGui:FindFirstChild("Cmdr") == nil then
		CreateGui()
	end
end