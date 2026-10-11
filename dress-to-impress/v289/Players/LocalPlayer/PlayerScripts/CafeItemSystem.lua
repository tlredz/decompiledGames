local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local LocalPlayer = Players.LocalPlayer
local cafeDropItem = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CafeDropItem")
local CafeController = require(script.Parent:WaitForChild("CafeController"))
CafeController.Init()
local connections = {}
LocalPlayer:GetAttributeChangedSignal("HeldItemDisplay"):Connect(function()
	local heldItemDisplay = LocalPlayer:GetAttribute("HeldItemDisplay")

	if heldItemDisplay then
		cafeDropItem.Drop.TextLabel.Text = "Drop " .. heldItemDisplay
		cafeDropItem.Drop.UIScale.Scale = 1
		cafeDropItem.Enabled = true
		table.insert(connections, cafeDropItem.Drop.MouseEnter:Connect(function()
			TweenService:Create(cafeDropItem.Drop.UIScale, TweenInfo.new(0.1), { Scale = 1.1 }):Play()
		end))
		table.insert(connections, cafeDropItem.Drop.MouseLeave:Connect(function()
			TweenService:Create(cafeDropItem.Drop.UIScale, TweenInfo.new(0.1), { Scale = 1 }):Play()
		end))
		table.insert(connections, cafeDropItem.Drop.Activated:Connect(function()
			GetRemoteEvent("DropCafeItem"):FireServer()
		end))
	else
		cafeDropItem.Enabled = false

		for _, connection in connections do
			connection:Disconnect()
		end
	end
end)