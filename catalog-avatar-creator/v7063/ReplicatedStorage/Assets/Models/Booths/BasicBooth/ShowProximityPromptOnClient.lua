local LocalPlayer = game.Players.LocalPlayer
local parent = script.Parent
local proximityPrompt = parent:WaitForChild("Hitbox"):WaitForChild("Attachment"):WaitForChild("ProximityPrompt")
task.wait(1)
proximityPrompt.Enabled = parent.Name == LocalPlayer.Name and parent:GetAttribute("Owner") == LocalPlayer.Name