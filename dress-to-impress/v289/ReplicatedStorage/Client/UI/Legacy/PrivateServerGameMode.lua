local ReplicatedStorage = game:GetService("ReplicatedStorage")
local v = { Mode = "Regular", Exclusivity = "Everyone" }
local Players = game:GetService("Players")
local Player = require(ReplicatedStorage.Utilities.Player)
local LocalPlayer = Players.LocalPlayer
local choose = Player.GetPlayerGui():WaitForChild("Choose")
local choosing = choose:WaitForChild("Choosing")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local button = choosing:WaitForChild("Confirm"):WaitForChild("Button")
local modes = choosing:WaitForChild("Modes")
local exclusivity = choosing:WaitForChild("Exclusivity")
local checkmark = modes:WaitForChild("Regular"):WaitForChild("Checkmark")
local checkmark2 = exclusivity:WaitForChild("Everyone"):WaitForChild("Checkmark")
local remoteEvent = GetRemoteEvent("PrivateServer")
local fade = ReplicatedStorage:WaitForChild("InterfaceEvents"):WaitForChild("Fade")
local flag = false
remoteEvent.OnClientEvent:Connect(function(p)
	if p == "Choose" then
		fade:Fire(false)
		choose.Enabled = true
	elseif p == "Loading" then
		fade:Fire(true, true)
		choose.Enabled = false
	elseif p == "Exclusivty Fail" then
		NotificationController:Notify("Cannot set Exclusivity setting higher than your own rank!", 4, "Error")
		button.TextLabel.Text = "Confirm"
		task.wait(1)
		flag = false
	else
		fade:Fire(true)
		task.wait(1)
		choose.Enabled = false
	end
end)

for _, button2 in pairs(modes:GetChildren()) do
	if not button2:IsA("GuiButton") then
		continue
	end

	local parent = button2
	button2.MouseButton1Click:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		v.Mode = parent.Name
		checkmark.Parent = parent

		for _, button3 in pairs(modes:GetChildren()) do
			if button3:IsA("GuiButton") then
				button3.TextLabel.Size = button3:FindFirstChild("Checkmark") and UDim2.fromScale(0.758, 0.9)
					or UDim2.fromScale(0.915, 0.9)
			end
		end
	end)
end

for _, button2 in pairs(exclusivity:GetChildren()) do
	if not button2:IsA("GuiButton") then
		continue
	end

	local parent = button2
	button2.MouseButton1Click:Connect(function()
		Sound.byName("Click")({ Parent = workspace })
		v.Exclusivity = parent.Name
		checkmark2.Parent = parent

		for _, button3 in pairs(exclusivity:GetChildren()) do
			if button3:IsA("GuiButton") then
				button3.TextLabel.Size = button3:FindFirstChild("Checkmark") and UDim2.fromScale(0.758, 0.9)
					or UDim2.fromScale(0.915, 0.9)
			end
		end
	end)
end

button.MouseButton1Click:Connect(function()
	if flag then
		return
	end

	flag = true
	Sound.byName("Click")({ Parent = workspace })
	button.TextLabel.Text = "Confirming.."
	remoteEvent:FireServer(v.Mode, v.Exclusivity)
end)