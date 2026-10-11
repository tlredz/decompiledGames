local ExperienceNotificationService = game:GetService("ExperienceNotificationService")
local notifications = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons"):WaitForChild("TopBar"):WaitForChild("DropdownMenu"):WaitForChild("List"):WaitForChild("List"):WaitForChild("Notifications")
notifications.Visible = false

local function UpdateNotificationsButton()
	if notifications.Parent == nil then
		return
	end

	local success, result = pcall(function()
		return ExperienceNotificationService:CanPromptOptInAsync()
	end)

	if success and result then
		notifications.Visible = true
	else
		notifications:Destroy()
	end
end

task.defer(UpdateNotificationsButton)
notifications.Activated:Connect(function()
	pcall(function()
		ExperienceNotificationService:PromptOptIn()
	end)
end)
ExperienceNotificationService.OptInPromptClosed:Connect(UpdateNotificationsButton)