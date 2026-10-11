game.ReplicatedStorage:WaitForChild("RelicsConfig"):WaitForChild("Features"):SetAttribute("StartActive", false)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RelicsXYZ"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 2
screenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local RelicsPlayer = require(game.ReplicatedStorage.RelicsXYZ.RelicsPlayer)
local relicsPlayer = RelicsPlayer.new(screenGui)
relicsPlayer:SetEnabled(true)
_G.relicsPlayer = relicsPlayer
game.Players.LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopBarAlignedRight"):WaitForChild("ToggleMusicPlayer").Activated:Connect(function()
	if relicsPlayer:GetWindowState() == "Hidden" then
		relicsPlayer:SetWindowState("Full")
	else
		relicsPlayer:SetWindowState("Hidden")
	end
end)
game.ReplicatedStorage.Events.ClientToggleUIVisible.Event:Connect(function(enabled)
	screenGui.Enabled = enabled
end)