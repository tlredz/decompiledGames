local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local runwayEffects = ReplicatedStorage:WaitForChild("Content"):WaitForChild("RunwayEffects")
local LocalPlayer = game.Players.LocalPlayer
local v = {}
local remoteEvent = GetRemoteEvent("PlayRunwayEvent")
local RunwayEffectController = { Name = "RunwayEffectController" }

function RunwayEffectController.Init(_)
	for _, moduleScript in runwayEffects:GetChildren() do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end

		local v2 = v
		local name = moduleScript.Name
		local module = require(moduleScript)
		v2[name] = module
	end

	remoteEvent.OnClientEvent:Connect(function(childName: string)
		if LocalPlayer:GetAttribute("HideRunwayEffects") then
			return
		end

		if not v[childName] then
			local child = runwayEffects:FindFirstChild(childName)

			if not child then
				return
			end

			local v2 = v
			local module = require(child)
			v2[childName] = module
		end

		v[childName]()
	end)
end

return RunwayEffectController