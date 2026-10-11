local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UI = require(script.Parent.UI)
local View = require(script.View)
local Reward = require(script.Parent.Market.Reward)
local Audio = require(script.Parent.Audio)
local FormatNumber = require(ReplicatedStorage.Shared.FormatNumber)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		local offlineEarnings = ReplicatedStorage:WaitForChild("OfflineEarnings")
		local offlineClaimed = ReplicatedStorage:WaitForChild("OfflineClaimed")
		local screenGui = Instance.new("ScreenGui")
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		screenGui.Name = "OfflineEffects"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 13
		screenGui.Parent = playerGui
		local menu = UI.Menu.new({
			Name = "OfflineMenu",
			Title = "WELCOME BACK!",
			HeaderTone = "Gold",
			Dismissible = false
		})
		local v = { Base = 0 }
		local flag = false
		local flag2 = false
		local v2 = false
		local v3 = nil
		local fn
		local function render()
			if not localPlayer.Parent or not screenGui.Parent or (v.Base or 0) <= 0 then
				return
			end

			if menu.IsOpen or not UI.Menu.isAnyOpen() then
				View.render(menu, v, fn, v3)
			elseif not v2 then
				v2 = true
				task.delay(0.25, function()
					v2 = false

					if not menu.IsOpen then
						render()
					end
				end)
			end
		end

		fn = function(p)
			if flag then
				if p == "Snapshot" then
					flag2 = true
				end
			else
				flag = true

				if p ~= "Snapshot" and menu.IsOpen then
					v.Busy = true
					v3 = nil
					render()
				end

				task.spawn(function()
					local success, result = pcall(function()
						return offlineEarnings:InvokeServer(p)
					end)
					flag = false
					v.Busy = nil

					if p ~= "Snapshot" then
						if success and type(result) == "table" and (result.CashAdded or 0) > 0 then
							Audio.play("SellAll")
						else
							Audio.result((not success or type(result) ~= "table") and "Failed" or result.Code)
						end
					end

					if success and type(result) == "table" and result.Code ~= "Loading" then
						v = result
						v3 = v.Code == "SaveUnavailable" and "Saving unavailable. Please try again." or nil

						if (v.CashAdded or 0) > 0 then
							Reward.play(screenGui, "+$" .. FormatNumber(v.CashAdded), "Gold")
						end

						if (v.Base or 0) <= 0 then
							menu:Hide()
						else
							render()
						end
					else
						if menu.IsOpen then
							v3 = "Please try again"
							render()
						end

						if p == "Snapshot" then
							task.delay(2, function()
								if localPlayer.Parent then
									fn("Snapshot")
								end
							end)
						end
					end

					if flag2 then
						flag2 = false
						task.defer(fn, "Snapshot")
					end
				end)
			end
		end

		localPlayer:GetAttributeChangedSignal("OfflineRevision"):Connect(function()
			task.delay(0.25, function()
				fn("Snapshot")
			end)
		end)
		offlineClaimed.OnClientEvent:Connect(function(p)
			if p > 0 then
				Audio.play("SellAll")
			end

			Reward.play(screenGui, "+$" .. FormatNumber(p), "Gold")
			task.delay(0.25, function()
				fn("Snapshot")
			end)
		end)
		task.spawn(function()
			while not localPlayer:GetAttribute("CurrenciesReady") do
				localPlayer:GetAttributeChangedSignal("CurrenciesReady"):Wait()
			end

			task.wait(2)
			fn("Snapshot")
		end)
	end
}