local LocalPlayer = game.Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local Notifications = require(game.ReplicatedStorage.Modules.UI.Notifications)
local popupMessages = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("PopupMessages")
popupMessages:WaitForChild("ScriptTemplates")
popupMessages:WaitForChild("Frame")

function FadeOut(instance)
	if instance:GetAttribute("FadingOut") then
		return
	end

	instance:SetAttribute("FadingOut", true)
	local tween = TweenService:Create(instance, TweenInfo.new(0.5, Enum.EasingStyle.Sine), {
		TextTransparency = 1,
		BackgroundTransparency = 1
	})
	tween:Play()
	tween.Completed:Connect(function()
		instance:Destroy()
		tween:Destroy()
	end)
end

function PopupMessage(message, value)
	if not message then
		return
	end

	Notifications.Notify({
		Message = message,
		Duration = value or 4
	})
end

game.ReplicatedStorage.Events.ClientPopupMessage.Event:Connect(PopupMessage)
game.ReplicatedStorage.Events.PopupMessage.OnClientEvent:Connect(PopupMessage)