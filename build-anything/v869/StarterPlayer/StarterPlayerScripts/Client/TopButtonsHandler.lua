local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")
local LocalPlayer = Players.LocalPlayer
local hud = LocalPlayer.PlayerGui:WaitForChild("HUD", 20)
local topButtons = hud:WaitForChild("TopButtons", 20)
topButtons:WaitForChild("DeleteMyBuild", 20)
local inviteFriends = topButtons:WaitForChild("InviteFriends", 20)
local deleteAllBlocks = hud:WaitForChild("DeleteAllBlocks", 20)
local delete = deleteAllBlocks:WaitForChild("Delete", 20)
deleteAllBlocks:WaitForChild("Cancel", 20)
local Events = ReplicatedStorage:WaitForChild("Events", 20)
local UI_Animations = require(ReplicatedStorage.Modules.UI_Animations)

local function CanInteract() -- 1 equivalent call inferred from this helper
	if UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
		return true
	end

	local character = LocalPlayer.Character

	if not character then
		return true
	end

	local humanoid = character:FindFirstChildWhichIsA("Humanoid")
	return not humanoid or not (humanoid.MoveDirection.Magnitude > 0.5)
end

return {
	Init = function()
		inviteFriends.MouseButton1Down:Connect(function()
			if not CanInteract() then -- inferred equivalent call
				return
			end

			task.spawn(function()
				local experienceInviteOptions = Instance.new("ExperienceInviteOptions")
				experienceInviteOptions.PromptMessage = "Build together with your friends!"
				SocialService:PromptGameInvite(LocalPlayer, experienceInviteOptions)
			end)
		end)
		delete.MouseButton1Down:Connect(function()
			UI_Animations.Toggle("DeleteAllBlocks", false)
			Events.DeleteAllPlayerBlocks:FireServer()
		end)
	end
}