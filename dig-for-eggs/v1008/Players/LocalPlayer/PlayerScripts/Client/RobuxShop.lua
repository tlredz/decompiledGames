local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UI = require(script.Parent.UI)
local RobuxShopCatalog = require(ReplicatedStorage.Shared.RobuxShopCatalog)
local FormatNumber = require(ReplicatedStorage.Shared.FormatNumber)
local FormatDuration = require(ReplicatedStorage.Shared.FormatDuration)
local Assets = require(script.Assets)
local View = require(script.View)
local ProductPrices = require(script.Parent.ProductPrices)
local Reward = require(script.Parent.Market.Reward)
local Audio = require(script.Parent.Audio)
local UnfathomableEggConfig = require(ReplicatedStorage.Shared.UnfathomableEggConfig)
local Reveal = require(script.Unfathomable.Reveal)
local PurchaseEffects = require(script.PurchaseEffects)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local localPlayer = Players.LocalPlayer
		local child = ReplicatedStorage:WaitForChild(RobuxShopCatalog.RemoteName)
		local menu = UI.Menu.new({
			Name = "RobuxShop",
			Title = "Shop",
			Icon = "",
			HeaderTone = "Green",
			DisplayOrder = 60
		})
		local screenGui = Instance.new("ScreenGui")
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		screenGui.Name = "ShopControls"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 12
		screenGui.Parent = playerGui
		local screenGui2 = Instance.new("ScreenGui")
		local parent = screenGui.Parent
		screenGui2.Name = "ShopRewards"
		screenGui2.ResetOnSpawn = false
		screenGui2.DisplayOrder = 90
		screenGui2.Parent = parent
		local v = {}
		local v2 = nil
		local v3 = false
		local count = 0
		local v4 = {}
		local v5 = {
			Failed = "Please try again",
			SaveUnavailable = "Could not save. Please try again.",
			Pending = "Finish your current purchase first",
			RobuxUnavailable = "Purchase unavailable",
			BalanceFull = "Your balance is full",
			Loading = "Loading...",
			Restricted = "Purchase unavailable",
			StorageFull = "Your Unfathomable egg stack is full"
		}

		local function visible() -- 7 equivalent calls inferred from this helper
			return menu.IsOpen and v2 and v2.Root.Parent == menu.Body
		end

		local function refresh(p) -- 2 equivalent calls inferred from this helper
			if menu.IsOpen and v2 and v2.Root.Parent == menu.Body then
				View.refresh(v2, v, v3, p)
			end
		end

		local function fn(p, p2)
			if v3 or not menu.IsOpen or not v2 or v2.Root.Parent ~= menu.Body then
				return
			end

			v3 = true
			local v6 = count
			refresh(p == "Buy" and "Opening purchase..." or nil) -- inferred equivalent call
			task.spawn(function()
				local success, result = pcall(function()
					return child:InvokeServer(p, p2)
				end)
				v3 = false

				if p == "Buy" then
					Audio.result((not success or type(result) ~= "table") and "Failed" or result.Code)
				end

				if v6 ~= count or not menu.IsOpen or not v2 or v2.Root.Parent ~= menu.Body then
					return
				end

				local v7 = (not success or type(result) ~= "table") and "Failed" or result.Code

				if success and type(result) == "table" and result.Amounts then
					v = result
					v.Passes = v.Passes or {}

					for k in v4 do
						v.Passes[k] = true
					end
				end

				refresh(v5[v7]) -- inferred equivalent call
			end)
		end

		local function open()
			if menu.IsOpen or not menu:Show("Shop", UI.HudIcons.Shop, "Green", View.Geometry) then
				return
			end

			count += 1
			v = {}
			v2 = View.create(menu, function(p)
				fn("Buy", p)
			end)

			if visible() then -- inferred equivalent call
				View.refresh(v2, v, v3, "Loading...")
			end

			fn("Snapshot")
		end

		local function toggle()
			if not menu.IsOpen then
				open()
				return
			end

			count += 1
			menu:Hide()
		end

		local button = UI.Button.new({
			Parent = UI.HudButtons.getContainer(screenGui.Parent),
			Name = "Shop",
			Text = "SHOP",
			Tone = "Green",
			Icon = Assets.Basket,
			AnchorPoint = Vector2.new(0, 0),
			LayoutOrder = 1,
			Size = UI.HudButtons.ButtonSize,
			AspectRatio = 3,
			OnActivated = toggle
		})
		UI.HudButtons.applyStyle(button)
		UI.ControllerMenu.register("Shop", button)
		ProductPrices.Changed:Connect(function()
			if visible() then -- inferred equivalent call
				View.refresh(v2, v, v3, nil)
			end
		end)
		localPlayer:GetAttributeChangedSignal(UnfathomableEggConfig.AllowedAttribute):Connect(function()
			if visible() then -- inferred equivalent call
				View.refresh(v2, v, v3, nil)
			end
		end)
		ReplicatedStorage:WaitForChild(RobuxShopCatalog.RewardEvent).OnClientEvent:Connect(function(data)
			if data.Kind == "UnfathomableEgg" then
				Reveal.play(data, open)
				return
			end

			if data.Kind == "StarterPack" then
				return
			end

			if data.Kind == "Gear" then
				Audio.play("Unlock")
				Reward.confetti(screenGui2)
			elseif PurchaseEffects.play(screenGui2, data) then
				if data.Kind == "Pass" then
					v4[data.Key] = true
					v.Passes = v.Passes or {}
					v.Passes[data.Key] = true

					if visible() then -- inferred equivalent call
						View.refresh(v2, v, v3, nil)
					end
				end

				if visible() then -- inferred equivalent call
					fn("Snapshot")
				end
			elseif data.Kind == "EggEventSkip" then
				Audio.play("Upgrade")
				Reward.play(screenGui2, string.upper(data.Name) .. " EVENT EGG SPAWNED!", "Gold")
			elseif data.Kind == "GrowAll" then
				Audio.play("Upgrade")
				Reward.play(screenGui2, data.SavedCredit and "GROW ALL SAVED!" or `{data.Count} EGGS READY!`, "Green")
			elseif data.Kind == "HatchSkip" and data.SavedSkip then
				Audio.play("Upgrade")
				local v6 = data.Unlimited and "ANY EGG" or FormatDuration(data.MaxSeconds)
				Reward.play(screenGui2, `{v6} HATCH SKIP SAVED!`, "Purple")
			else
				if data.AudioOnly then
					Audio.play(data.Kind == "Shovel" and "Unlock" or data.Currency == "Cash" and "SellAll" or "Upgrade")
					return
				end

				if data.Kind == "Pass" or data.Kind == "DigPowerMultiplier" then
					Audio.play("Unlock")
					Reward.play(screenGui2, data.Name .. " UNLOCKED!", "Gold")
				else
					Audio.play(data.Currency == "Cash" and "SellAll" or "Upgrade")
					Reward.play(
						screenGui2,
						"+" .. FormatNumber(data.Amount) .. (data.Currency == "Cash" and " CASH!" or " DIG POWER!"),
						data.Currency == "Cash" and "Green" or "Blue"
					)
				end

				if visible() then -- inferred equivalent call
					fn("Snapshot")
				end
			end
		end)
		task.spawn(function()
			while screenGui.Parent do
				task.wait(2)

				if not visible() or v3 then -- inferred equivalent call
					continue
				end

				fn("Snapshot")
			end
		end)
	end
}