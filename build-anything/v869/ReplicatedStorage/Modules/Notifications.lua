local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local SFx = SoundService:WaitForChild("SFx")
local LocalPlayer = Players.LocalPlayer
local playerGui = nil
local notificationFrame = nil
local Template = script:WaitForChild("Template")
local Size = Template.Size
local Notifications = {}

local function setupGui() -- 2 equivalent calls inferred from this helper
	playerGui = LocalPlayer:WaitForChild("PlayerGui")
	notificationFrame = playerGui:WaitForChild("HUD"):WaitForChild("NotificationFrame")
end

setupGui() -- inferred equivalent call
LocalPlayer.CharacterAdded:Connect(function()
	repeat
		wait()
	until LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")

	setupGui() -- inferred equivalent call
end)
local v = {}

function Notifications.Notify(text, duration, textColor)
	task.spawn(function()
		if v[text] then
			local v2 = v[text]
			v2.count += 1
			v2.label.Text = text .. " [" .. v2.count .. "]"
		else
			if textColor == Color3.new(1, 0.266667, 0.215686) then
				SFx:FindFirstChild("Error"):Play()
			else
				SFx:FindFirstChild("Notification"):Play()
			end

			local clone = Template:Clone()
			clone.Size = UDim2.fromScale(0, 0)
			clone.BackgroundTransparency = 1
			clone.TextLabel.TextTransparency = 1
			clone.TextLabel.TextColor3 = textColor
			clone.TextLabel.Text = text
			clone.Parent = notificationFrame
			TweenService:Create(clone.TextLabel, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
			TweenService:Create(clone, TweenInfo.new(0.8, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
				Size = Size
			}):Play()
			v[text] = { label = clone.TextLabel, instance = clone, count = 1 }
			task.wait(duration)
			TweenService:Create(clone.TextLabel, TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
			TweenService:Create(clone.TextLabel.UIStroke, TweenInfo.new(0.2), { Transparency = 1 }):Play()
			TweenService:Create(clone, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.fromScale(0, 0)
			}):Play()
			task.wait(0.05)
			clone:Destroy()
			v[text] = nil
		end
	end)
end

return Notifications