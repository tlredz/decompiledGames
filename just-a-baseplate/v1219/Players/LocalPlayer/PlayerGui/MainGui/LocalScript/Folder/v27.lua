local ReplicatedStorage = game:GetService("ReplicatedStorage")
local _01_server = ReplicatedStorage:FindFirstChild("01_server")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local clone = script.warning:Clone()
_01_server.OnClientEvent:Connect(function(p, text)
	if p ~= "warn" or LocalPlayer.PlayerGui:FindFirstChild("warning") then
		return
	end

	local clone2 = clone:Clone()
	clone2.Parent = LocalPlayer.PlayerGui
	clone2.Enabled = true

	if text then
		clone2.Overlay.Alert.AlertContents.MiddleContent.Content.BodyText.Text = text
	end

	clone2.Overlay.Alert.AlertContents.Footer.Buttons["1"].MouseButton1Click:Connect(function()
		clone2:Destroy()
	end)
end)