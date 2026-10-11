local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local remoteEvent = GetRemoteEvent("CloneChat")
local ActiveClones = workspace.ActiveClones
local TextChatService = game:GetService("TextChatService")
TextChatService.SendingMessage:Connect(function(p)
	remoteEvent:FireServer(p.Text)
end)
remoteEvent.OnClientEvent:Connect(function(childName, p)
	local child = ActiveClones:FindFirstChild(childName)

	if child then
		TextChatService:DisplayBubble(child.Head, p)
	end
end)
workspace.CurrentCamera:GetPropertyChangedSignal("CameraType"):Connect(function()
	if
		workspace.CurrentCamera.CameraType == Enum.CameraType.Custom
		and LocalPlayer.Character
		and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	then
		workspace.CurrentCamera.CameraSubject = LocalPlayer.Character.HumanoidRootPart
	end
end)