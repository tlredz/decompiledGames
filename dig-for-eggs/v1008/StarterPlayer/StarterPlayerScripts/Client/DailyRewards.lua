local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local DailyRewardsConfig = require(ReplicatedStorage.Shared.DailyRewardsConfig)
local TopBarPlus = require(ReplicatedStorage.Packages.TopBarPlus)
local UI = require(script.Parent.UI)
local GuideTargets = require(script.Parent.UI.GuideTargets)
local Audio = require(script.Parent.Audio)
local View = require(script.View)
local Effects = require(script.Effects)
local flag = false
local v = {
	Loading = "Your rewards are still loading...",
	Busy = "Please try again in a moment.",
	Failed = "Couldn't load your rewards. Please try again.",
	Stale = "Your rewards have updated. Try again.",
	TutorialRequired = "Finish the tutorial to unlock your first gift.",
	PlaytimeRequired = "Keep playing to unlock your first gift.",
	Cooldown = "Your next reward isn't ready yet.",
	CashFull = "Spend some cash before claiming this gift.",
	DigPowerFull = "Your dig power is already full.",
	EggsFull = "Make room in your egg inventory first.",
	SaveUnavailable = "Saving is unavailable. Please try again."
}
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local localPlayer = Players.LocalPlayer
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		local child = ReplicatedStorage:WaitForChild(DailyRewardsConfig.RemoteFolder)
		local getState = child:WaitForChild("GetState")
		local claim = child:WaitForChild("Claim")
		local menu = UI.Menu.new({
			Name = "DailyRewards",
			Title = "DAILY REWARDS",
			Icon = DailyRewardsConfig.GiftIcon,
			HeaderTone = "Gold",
			DisplayOrder = 65
		})
		local screenGui = Instance.new("ScreenGui")
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		screenGui.Name = "DailyRewardEffects"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 110
		screenGui.Parent = playerGui
		local bindableEvent = Instance.new("BindableEvent")
		bindableEvent.Name = "ClearReadyNotice"
		bindableEvent.Parent = screenGui
		local oneClick = TopBarPlus.new():setName("DailyRewards"):setImage(DailyRewardsConfig.GiftIcon):setImageScale(0.7):setOrder(100):setLeft():setCaption("Daily rewards"):oneClick(true)
		local v2 = nil
		local v3 = nil
		local v4 = nil
		local v5 = nil
		local totalClaims = nil
		local v6 = false
		local now = os.clock()
		local v7 = 0
		local v8 = localPlayer:GetAttribute("TutorialStage") ~= "Done" and 1e999 or os.clock() - 10
		local v9 = false
		local v10 = false

		local function popupEligible() -- 1 equivalent call inferred from this helper
			return v2 and v2.CanClaim and (v2.TotalClaims == 0 or v2.TotalClaims == totalClaims)
		end

		local function blocked()
			local currentCamera = workspace.CurrentCamera
			return GuiService.MenuIsOpen
				or UserInputService:GetFocusedTextBox() ~= nil
				or GuideTargets.isFocused()
				or localPlayer:GetAttribute("DataResetting") == true
				or localPlayer:GetAttribute("WatchSpectating") == true
				or not currentCamera
				or currentCamera.CameraType == Enum.CameraType.Scriptable
		end

		local function refresh()
			local dailyRewardsReady = localPlayer:GetAttribute("DailyRewardsReady") == true

			if dailyRewardsReady ~= v10 then
				v10 = dailyRewardsReady

				if dailyRewardsReady then
					oneClick:notify(bindableEvent.Event, "DailyRewardReady")
				else
					bindableEvent:Fire()
				end

				oneClick:setCaption(dailyRewardsReady and "Daily reward ready!" or "Daily rewards")
			end

			if v5 then
				local now2 = os.clock()

				if v7 <= now2 then
					v5 = nil
				end
			end

			if menu.IsOpen and v3 then
				if popupEligible() then -- inferred equivalent call
					v6 = true
				end

				View.refresh(v3, v2, v4 ~= nil, v5, os.clock() - now)

				if not GuiService.SelectedObject then
					local v11

					if v3.Claim.Root.Selectable then
						v11 = v3.Claim.Root
					else
						v11 = menu.Close.Root
					end

					menu:Select(v11)
				end
			end
		end

		local function fn(p)
			if v4 then
				if p == "Snapshot" then
					v9 = true
				end
			else
				if p == "Claim" and not (v2 and v2.CanClaim) then
					return
				end

				v4 = p
				v5 = nil
				local totalClaims2 = v2 and v2.TotalClaims
				refresh()
				task.spawn(function()
					local success, result = pcall(function()
						if p == "Claim" then
							return claim:InvokeServer(totalClaims2)
						end

						return getState:InvokeServer()
					end)
					v4 = nil
					local v11 = (not success or type(result) ~= "table") and "Failed" or result.Code
					local state

					if success and type(result) == "table" then
						state = result.State or result
					end

					if state and type(state.Rewards) == "table" then
						if not v2 and state.CanClaim then
							totalClaims = state.TotalClaims
						end

						local now2 = os.clock()
						v2 = state
						now = now2
					end

					if v11 == "Claimed" and result.Reward then
						if result.Reward.Day ~= 1 then
							menu:Hide()
						end

						Effects.play(screenGui, result.Reward)
					elseif p == "Claim" then
						local v12 = v[v11] or "Please try again."
						local v13 = os.clock() + 5
						v5 = v12
						v7 = v13
						Audio.result(v11)
					elseif v11 ~= "Ready" and v11 ~= "Busy" then
						local v12 = v[v11] or "Please try again."
						local v13 = os.clock() + 5
						v5 = v12
						v7 = v13
					end

					refresh()

					if v9 or p == "Snapshot" and v11 == "Busy" then
						v9 = false
						task.delay(0.2, function()
							if localPlayer.Parent then
								fn("Snapshot")
							end
						end)
					elseif not v2 then
						task.delay(3, function()
							if localPlayer.Parent then
								fn("Snapshot")
							end
						end)
					end
				end)
			end
		end

		local function fn2()
			if blocked() or not menu:Show("DAILY REWARDS", DailyRewardsConfig.GiftIcon, "Gold", View.Geometry) then
				return false
			end

			v3 = View.create(menu, function()
				fn("Claim")
			end)
			refresh()
			local v11

			if v3.Claim.Root.Selectable then
				v11 = v3.Claim.Root
			else
				v11 = menu.Close.Root
			end

			menu:Select(v11)
			fn("Snapshot")
			return true
		end

		oneClick.selected:Connect(function(p)
			if p ~= "User" then
				return
			end

			Audio.play("Click")

			if menu.IsOpen then
				menu:Hide()
			else
				fn2()
			end
		end)

		for _, v11 in { "DailyRewardsReady", "DailyRewardsTotalClaims" } do
			localPlayer:GetAttributeChangedSignal(v11):Connect(function()
				refresh()
				fn("Snapshot")
			end)
		end

		localPlayer:GetAttributeChangedSignal("TutorialStage"):Connect(function()
			v8 = localPlayer:GetAttribute("TutorialStage") ~= "Done" and 1e999 or os.clock()
			fn("Snapshot")
		end)
		fn("Snapshot")
		task.spawn(function()
			while menu.Gui.Parent do
				task.wait(1)
				refresh()
				local character = localPlayer.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")

				if not (v2 and v2.CanClaim and (v2.TotalClaims == 0 or v2.TotalClaims == totalClaims)) then
					continue
				end

				if
					v6
					or menu.IsOpen
					or localPlayer:GetAttribute("TutorialStage") ~= "Done"
					or localPlayer:GetAttribute("CurrenciesReady") ~= true
				then
					continue
				end

				if not (os.clock() - v8 >= 8.5 and humanoid and humanoid.Health > 0 and character:GetAttribute("SpawnPlaced")) then
					continue
				end

				if UI.Menu.isAnyOpen() or blocked() or not fn2() then
					continue
				end

				v6 = true
			end
		end)
	end
}