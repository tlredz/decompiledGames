local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GearConfig = require(ReplicatedStorage.Shared.GearConfig)
local UI = require(script.Parent.UI)
local Audio = require(script.Parent.Audio)
local Placement = require(script.Placement)
local Effects = require(script.Effects)
local Radar = require(script.Radar)
local HeldGear = require(script.HeldGear)
local MoonTotem = require(script.MoonTotem)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		local child = ReplicatedStorage:WaitForChild(GearConfig.RemoteName)
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "GearFeedback"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 20
		screenGui.Parent = localPlayer:WaitForChild("PlayerGui")
		local label = UI.Panel.label({
			Parent = screenGui,
			Name = "Message",
			Text = "",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.7),
			Size = UDim2.fromScale(0.7, 0.04),
			ZIndex = 9
		})
		local count = 0

		local function message(text) -- 1 equivalent call inferred from this helper
			count += 1
			local v = count
			label.Text = text
			Audio.play("Error")
			task.delay(2, function()
				if count == v then
					label.Text = ""
				end
			end)
		end

		Placement.start(child:WaitForChild("Place"), message)
		HeldGear.start()
		MoonTotem.start()
		child:WaitForChild("Effect").OnClientEvent:Connect(function(p, text, list, p2, p3, p4)
			if p == "Place" then
				Effects.place(text, list, p2, p3)
			elseif p == "Blast" then
				Effects.blast(text, list, p2, p3, p4)
			elseif p == "Remove" then
				Effects.remove(text)
				Radar.clear(text)
			elseif p == "Scan" then
				Radar.scan(text, list, p2)
				Effects.scanCount(text, #list)
			elseif p == "Message" then
				message(text) -- inferred equivalent call
			end
		end)
		localPlayer.CharacterRemoving:Connect(function()
			Radar.clear()
			Effects.clear()
		end)
	end
}