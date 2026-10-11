local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local textLabel = PlayerGui:WaitForChild("HUD", 20):WaitForChild("TextLabel")
PlayerGui.ChildAdded:Connect(function(child)
	if child.Name == "BackpackGui" then
		local hotbar = child:WaitForChild("Backpack"):WaitForChild("Hotbar")
		textLabel.Parent = hotbar
		textLabel.Size = hotbar.Size
		textLabel.Position = hotbar.Position - UDim2.fromScale(0, UserInputService.TouchEnabled and 0.6 or 0.8)
	end
end)
local BackpackGui = PlayerGui:FindFirstChild("BackpackGui")

if BackpackGui then
	local hotbar = BackpackGui:WaitForChild("Backpack"):WaitForChild("Hotbar")
	textLabel.Parent = hotbar
	textLabel.Size = hotbar.Size
	textLabel.Position = hotbar.Position - UDim2.fromScale(0, UserInputService.TouchEnabled and 0.6 or 0.8)
end

return {}