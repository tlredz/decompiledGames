local LocalPlayer = game.Players.LocalPlayer

local function DisplayReturnButton()
	if LocalPlayer:GetAttribute("CameFromPlsDonate") and not script.Parent.Visible then
		script.Parent.Visible = LocalPlayer:GetAttribute("CameFromPlsDonate")
		script.Parent.Activated:Connect(function()
			script.Parent.Visible = false
			game.ReplicatedStorage:WaitForChild("ReturnToPlsDonate"):FireServer()
			task.delay(10, function()
				script.Parent.Visible = LocalPlayer:GetAttribute("CameFromPlsDonate")
			end)
		end)
	end
end

script.Parent.Visible = false
LocalPlayer:GetAttributeChangedSignal("CameFromPlsDonate"):Connect(DisplayReturnButton)

if LocalPlayer:GetAttribute("CameFromPlsDonate") then
	DisplayReturnButton()
end