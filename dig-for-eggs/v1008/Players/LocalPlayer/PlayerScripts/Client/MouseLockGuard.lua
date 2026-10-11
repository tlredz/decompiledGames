local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local flag = false

local function owned(mouseBehavior)
	if mouseBehavior == Enum.MouseBehavior.LockCenter then
		local UserGameSettings = UserSettings():GetService("UserGameSettings")
		return UserGameSettings.RotationType == Enum.RotationType.CameraRelative
			or UserGameSettings.ComputerCameraMovementMode == Enum.ComputerCameraMovementMode.CameraToggle
	end

	if mouseBehavior == Enum.MouseBehavior.LockCurrentPosition then
		return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
	end

	return true
end

return {
	start = function()
		if flag then
			return
		end

		flag = true
		local total = 0
		RunService.Heartbeat:Connect(function(dt)
			local currentCamera = workspace.CurrentCamera

			if
				owned(UserInputService.MouseBehavior)
				or currentCamera and currentCamera.CameraType == Enum.CameraType.Scriptable
			then
				total = 0
				return
			end

			total += dt

			if total >= 0.6 then
				total = 0
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end
		end)
	end
}