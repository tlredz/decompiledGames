local LocalPlayer = game.Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local placementHandler = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("placementHandler"))
local v = placementHandler.new();
(LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()).ChildRemoved:Connect(function(tool)
	if tool:IsA("Tool") and tool.Name == "TNT" then
		v:cancel()
	end
end)
return placementHandler