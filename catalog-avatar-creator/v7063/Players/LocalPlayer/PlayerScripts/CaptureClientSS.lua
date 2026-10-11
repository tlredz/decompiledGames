local CaptureService = game:GetService("CaptureService")
local ModerationService = game:GetService("ModerationService")
local HiddenPlayersService = require(game.ReplicatedStorage.Modules.HiddenPlayersService)
local LocalPlayer = game.Players.LocalPlayer

game.ReplicatedStorage.Events.PlayerReportSystemRemoteFunction.OnClientInvoke = function(p)
	if p.Action ~= "CaptureClientAvatarScreenshotContentKey" then
		return
	end

	local v = {}

	for _, v2 in pairs(game.Players:GetPlayers()) do
		if v2 == game.Players.LocalPlayer or HiddenPlayersService:IsCharacterHidden(v2) then
			continue
		end

		HiddenPlayersService:HideCharacter(v2)
		table.insert(v, v2)
	end

	local cframe = workspace.CurrentCamera.CFrame
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	local position = (LocalPlayer.Character.HumanoidRootPart.CFrame + LocalPlayer.Character.HumanoidRootPart.CFrame.lookVector * 15).Position
	local position2 = LocalPlayer.Character.HumanoidRootPart.Position
	workspace.CurrentCamera.CFrame = CFrame.lookAt(position, position2)
	task.wait()
	local v2 = nil
	CaptureService:CaptureScreenshot(function(p2)
		workspace.CurrentCamera.CFrame = cframe
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom

		for _, v3 in pairs(v) do
			HiddenPlayersService:UnhideCharacter(v3)
		end

		v2 = ModerationService:CreateReviewableContentKey((Content.fromUri(p2)))
	end)

	repeat
		task.wait(0.2)
	until v2

	return v2
end