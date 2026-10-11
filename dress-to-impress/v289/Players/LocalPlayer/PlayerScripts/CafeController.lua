local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local CurrentCamera = workspace.CurrentCamera
local holidayMenu = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HolidayMenu")
local name = ""
local displayName = ""
return {
	Init = function()
		GetRemoteEvent("SelectCafeItem").OnClientEvent:Connect(function()
			holidayMenu.Menu.Visible = true
			holidayMenu.ConfirmationPrompt.Visible = false
		end)
		holidayMenu.Menu.CloseButton.Activated:Connect(function()
			holidayMenu.Menu.Visible = false
			name = ""
			displayName = ""
		end)
		holidayMenu.ConfirmationPrompt.ConfirmButton.Activated:Connect(function()
			GetRemoteEvent("SelectCafeItem"):FireServer(name, displayName)
			holidayMenu.ConfirmationPrompt.Visible = false
			name = ""
			displayName = ""
		end)
		holidayMenu.ConfirmationPrompt.CancelButton.Activated:Connect(function()
			holidayMenu.ConfirmationPrompt.Visible = false
			name = ""
			displayName = ""
		end)
		holidayMenu.ConfirmationPrompt.CloseButton.Activated:Connect(function()
			holidayMenu.ConfirmationPrompt.Visible = false
			name = ""
			displayName = ""
		end)

		for _, child in holidayMenu.Menu.Frame:GetChildren() do
			for _, button in child.Buttons:GetChildren() do
				if not button:IsA("ImageButton") then
					continue
				end

				local v = button
				button.Activated:Connect(function()
					name = v.Name
					displayName = v:GetAttribute("DisplayName") or name
					holidayMenu.ConfirmationPrompt.TextLabel.Text = "Are you sure you want to order a " .. displayName .. "?"
					holidayMenu.Menu.Visible = false
					holidayMenu.ConfirmationPrompt.Visible = true
				end)
			end
		end
	end
}