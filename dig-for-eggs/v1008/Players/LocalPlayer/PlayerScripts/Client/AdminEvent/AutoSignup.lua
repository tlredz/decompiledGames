local Players = game:GetService("Players")
local SocialService = game:GetService("SocialService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Menu = require(script.Parent.Parent.UI.Menu)
local Schedule = require(script.Parent.Schedule)
local Signup = require(script.Parent.Signup)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local localPlayer = Players.LocalPlayer

		local function canPrompt()
			local character = localPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if
				localPlayer.Parent == nil
				or localPlayer:GetAttribute("CurrenciesReady") ~= true
				or localPlayer:GetAttribute("TutorialStage") ~= "Done"
				or humanoid == nil
				or not (humanoid.Health > 0)
				or character:GetAttribute("SpawnPlaced") ~= true
			then
				return false
			else
				return not (localPlayer:GetAttribute("WatchSpectating") or localPlayer:GetAttribute("ProductPurchaseOpen") or localPlayer:GetAttribute("PassPurchaseOpen") or localPlayer:GetAttribute("OfflinePurchaseOpen"))
					and not (Menu.isAnyOpen() or GuiService.MenuIsOpen)
					and UserInputService:GetFocusedTextBox() == nil
			end
		end

		task.delay(Random.new():NextInteger(600, 720), function()
			while localPlayer.Parent do
				if canPrompt() and not Signup.Busy then
					local success, result = pcall(function()
						return SocialService:GetUpcomingExperienceEventsAsync()
					end)

					if not success or type(result) ~= "table" then
						break
					end

					local v = nil

					for _, v2 in Schedule.read(result, workspace:GetServerTimeNow()) do
						if not Signup.available(v2) then
							continue
						end

						v = v2
						break
					end

					if not v or Signup.promptIfNeeded(v, canPrompt) then
						break
					end
				end

				task.wait(2)
			end
		end)
	end
}