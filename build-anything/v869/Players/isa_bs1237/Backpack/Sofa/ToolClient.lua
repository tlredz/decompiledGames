local parent = script.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local place = ReplicatedStorage:WaitForChild("Events"):WaitForChild("Place")
local requestGamepass = ReplicatedStorage:WaitForChild("Events"):WaitForChild("RequestGamepass")
local placementHandler = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("placementHandler"))
local v = placementHandler.new()
ReplicatedStorage:WaitForChild("Blocks")
local LocalPlayer = game.Players.LocalPlayer
parent.Equipped:Connect(function()
	if LocalPlayer:WaitForChild("PlayerValues", 20):FindFirstChild(parent:GetAttribute("BlockPack")) then
		v:activate(tostring(parent.Name), nil, nil)
		return
	end

	parent.Parent = LocalPlayer.Backpack
	requestGamepass:FireServer(parent:GetAttribute("BlockPack"))
end)
parent.Unequipped:Connect(function()
	v:cancel()
end)
parent.Activated:Connect(function()
	v:place(place)
end)