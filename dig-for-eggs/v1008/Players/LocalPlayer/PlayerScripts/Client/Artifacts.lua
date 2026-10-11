local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Pickup = require(script.Pickup)
local HeldVisuals = require(script.HeldVisuals)
return {
	start = function()
		local artifactPickup = ReplicatedStorage:WaitForChild("ArtifactPickup")
		local folder = Instance.new("Folder")
		local workspace = workspace
		folder.Name = "LocalArtifactVisuals"
		folder.Parent = workspace
		HeldVisuals.start(folder)
		artifactPickup.OnClientEvent:Connect(function(p, p2, p3, p4)
			Pickup.play(folder, p, p2, p3, p4)
		end)
	end
}