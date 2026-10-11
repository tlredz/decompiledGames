local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local serverHolder = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ServerTypes"):WaitForChild("ServerHolder")
local PosterController = { Name = "PosterController" }

local function togglePrompt(flag: boolean) -- 2 equivalent calls inferred from this helper
	serverHolder:SetAttribute("Active", not serverHolder:GetAttribute("Active"))

	if flag then
		WidgetHandler.openUI(serverHolder)
	else
		WidgetHandler.closeUI(serverHolder)
	end
end

togglePrompt(false) -- inferred equivalent call

function PosterController.Init(_)
	task.spawn(function()
		if not workspace:GetAttribute("ServerType") then
			workspace:GetAttributeChangedSignal("ServerType"):Wait()
		end

		if workspace:GetAttribute("ServerType") == "Freeplay" or workspace:GetAttribute("ServerType") == "Showdown" then
			return
		end

		local wantedPoster = workspace:WaitForChild("WantedPoster")
		local proximityPrompt = wantedPoster:WaitForChild("ProximityPrompt")
		proximityPrompt.Triggered:Connect(function()
			togglePrompt(true) -- inferred equivalent call
		end)
		local highlight = wantedPoster:WaitForChild("Highlight")
		proximityPrompt.PromptShown:Connect(function(_)
			highlight.Enabled = true
		end)
		proximityPrompt.PromptHidden:Connect(function()
			highlight.Enabled = false
		end)
	end)
end

return PosterController