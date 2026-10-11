local LocalPlayer = game.Players.LocalPlayer

local function DisplayReturnButton()
	if LocalPlayer:GetAttribute("CameFromRoliday") and not script.Parent.Visible then
		script.Parent.Visible = LocalPlayer:GetAttribute("CameFromRoliday")
		script.Parent.Activated:Connect(function()
			script.Parent.Visible = false
			game.ReplicatedStorage:WaitForChild("ReturnToPlsDonate"):FireServer()
			task.delay(10, function()
				script.Parent.Visible = LocalPlayer:GetAttribute("CameFromRoliday")
			end)
		end)
	end
end

script.Parent.Visible = false
LocalPlayer:GetAttributeChangedSignal("CameFromRoliday"):Connect(DisplayReturnButton)

if LocalPlayer:GetAttribute("CameFromRoliday") then
	DisplayReturnButton()
end