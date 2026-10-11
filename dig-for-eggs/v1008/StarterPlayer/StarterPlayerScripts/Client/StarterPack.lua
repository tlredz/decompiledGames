local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UI = require(script.Parent.UI)
local StarterPackConfig = require(ReplicatedStorage.Shared.StarterPackConfig)
local StarterPackRules = require(ReplicatedStorage.Shared.StarterPackRules)
local ProductPrices = require(script.Parent.ProductPrices)
local View = require(script.View)
local Hud = require(script.Hud)
local Effects = require(script.Effects)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local localPlayer = Players.LocalPlayer
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		local child = ReplicatedStorage:WaitForChild(StarterPackConfig.RemoteName)
		local menu = UI.Menu.new({
			Name = "StarterPack",
			Title = "STARTER PACK",
			Icon = UI.HudIcons.StarterPack,
			HeaderTone = "Gold",
			DisplayOrder = 65
		})
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "StarterPackRewards"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 100
		screenGui.Parent = playerGui
		local state = nil
		local v = nil
		local v2 = nil
		local v3 = nil
		local v4 = false
		local v5 = {
			Loading = "Loading your pack...",
			Busy = "Please try again",
			Failed = "Please try again",
			RobuxUnavailable = "Purchase unavailable",
			Pending = "Finish your current purchase first",
			Owned = "Pack offers ended",
			Expired = "Pack offer ended",
			OfferChanged = "Your next pack is ready. Reopen the offer.",
			BalanceFull = "Make room in your cash or power balance first",
			StorageFull = "Make room in your pet inventory first",
			Training = "Leave training to buy this pack"
		}

		local function readState()
			local starterPackExpiresAt = localPlayer:GetAttribute("StarterPackExpiresAt")

			if type(starterPackExpiresAt) == "number" and starterPackExpiresAt > 0 then
				state = {
					ExpiresAt = starterPackExpiresAt,
					Purchased = localPlayer:GetAttribute("StarterPackPurchased") == true,
					Tier = localPlayer:GetAttribute("StarterPackTier") or 1
				}
			else
				state = nil
			end
		end

		local function available() -- 3 equivalent calls inferred from this helper
			return localPlayer:GetAttribute("AfkTraining") ~= true
				and StarterPackRules.active(state, workspace:GetServerTimeNow())
		end

		local function refresh()
			readState()

			if v2 then
				Hud.refresh(v2, state, localPlayer:GetAttribute("AfkTraining"))
			end

			if menu.IsOpen and (not available() or v and v.Tier ~= state.Tier) then -- inferred equivalent call
				menu:Hide()
			end

			if menu.IsOpen and v then
				View.refresh(v, state, v4, v3)
			end
		end

		local function request(p, tier)
			if not v4 then
				if p == "Buy" then
					if menu.IsOpen and available() and state.Tier == tier then -- inferred equivalent call
						v4 = true
						v3 = p == "Buy" and "Opening purchase..." or "Loading..."
						refresh()
						task.spawn(function()
							local success, result = pcall(function()
								return child:InvokeServer(p, tier)
							end)
							v4 = false
							local v6 = (not success or type(result) ~= "table") and "Failed" or result.Code

							if success and type(result) == "table" and result.State then
								state = result.State
							end

							v3 = v5[v6]
							refresh()
						end)
					end
				else
					v4 = true
					v3 = p == "Buy" and "Opening purchase..." or "Loading..."
					refresh()
					task.spawn(function()
						local success, result = pcall(function()
							return child:InvokeServer(p, tier)
						end)
						v4 = false
						local v6 = (not success or type(result) ~= "table") and "Failed" or result.Code

						if success and type(result) == "table" and result.State then
							state = result.State
						end

						v3 = v5[v6]
						refresh()
					end)
				end
			end
		end

		local function toggle()
			if menu.IsOpen then
				menu:Hide()
				return
			end

			if not available() then -- inferred equivalent call
				return
			end

			local tier = StarterPackRules.tier(state)

			if not menu:Show(string.upper(tier.Name), tier.Image, tier.Tone, View.Geometry) then
				return
			end

			v = View.create(menu, function()
				request("Buy", tier.Tier)
			end, tier.Tier)
			refresh()
			menu:Select(v.Buy.Root.Selectable and v.Buy.Root or menu.Close.Root)

			if not v4 then
				v4 = true
				v3 = "Loading..."
				refresh()
				local v6 = "Snapshot"
				local v7 = nil
				task.spawn(function()
					local success, result = pcall(function()
						return child:InvokeServer(v6, v7)
					end)
					v4 = false
					local v8 = (not success or type(result) ~= "table") and "Failed" or result.Code

					if success and type(result) == "table" and result.State then
						state = result.State
					end

					v3 = v5[v8]
					refresh()
				end)
			end
		end

		v2 = Hud.create(playerGui, toggle)
		ProductPrices.Changed:Connect(refresh)
		localPlayer:GetAttributeChangedSignal("StarterPackExpiresAt"):Connect(refresh)
		localPlayer:GetAttributeChangedSignal("StarterPackPurchased"):Connect(refresh)
		localPlayer:GetAttributeChangedSignal("StarterPackTier"):Connect(refresh)
		localPlayer:GetAttributeChangedSignal("AfkTraining"):Connect(refresh)
		ReplicatedStorage:WaitForChild("ShopReward").OnClientEvent:Connect(function(p)
			if p.Kind ~= "StarterPack" then
				return
			end

			menu:Hide()
			Effects.reward(screenGui, p)
			refresh()
		end)
		refresh()
		task.spawn(function()
			while v2.Gui.Parent do
				task.wait(1)
				refresh()
			end
		end)
	end
}