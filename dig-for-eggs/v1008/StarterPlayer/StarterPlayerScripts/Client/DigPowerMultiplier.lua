local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local DigPowerMultiplierConfig = require(ReplicatedStorage.Shared.DigPowerMultiplierConfig)
local Hud = require(script.Hud)
local ProductPrices = require(script.Parent.ProductPrices)
local Menu = require(script.Parent.UI.Menu)
local GuideTargets = require(script.Parent.UI.GuideTargets)
local Audio = require(script.Parent.Audio)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		local child = ReplicatedStorage:WaitForChild(DigPowerMultiplierConfig.RemoteName)
		local v = nil
		local v2 = false
		local v3 = ""
		local v4 = 0
		local v5 = {
			Failed = "Please try again",
			Loading = "Loading...",
			Busy = "Please wait...",
			Pending = "Finish your current purchase first",
			Changed = "Offer updated—try again",
			RobuxUnavailable = "Purchase unavailable"
		}

		local function offer()
			if
				localPlayer:GetAttribute("CurrenciesReady") ~= true
				or localPlayer:GetAttribute("AfkTraining") ~= true
			then
				return nil
			end

			local attribute = localPlayer:GetAttribute(DigPowerMultiplierConfig.Attribute)
			local doubleDigPower = localPlayer:GetAttribute("DoubleDigPower") == true

			if
				DigPowerMultiplierConfig.tier(attribute) == 0
				and not doubleDigPower
				and localPlayer:GetAttribute(DigPowerMultiplierConfig.LegacyCheckedAttribute) ~= true
			then
				return nil
			end

			return DigPowerMultiplierConfig.offer(attribute, doubleDigPower)
		end

		local function hidden()
			return Menu.isAnyOpen()
				or GuiService.MenuIsOpen
				or GuideTargets.isFocused()
				or localPlayer:GetAttribute("WatchSpectating") == true
		end

		local function refresh()
			if not v then
				return
			end

			local now = os.clock()

			if v4 <= now then
				v3 = ""
			end

			local v6 = offer()
			local v7 = ProductPrices.get(v6)
			Hud.refresh(
				v,
				v6,
				v7,
				v6 ~= nil and v7 ~= nil and not v2,
				Menu.isAnyOpen() or GuiService.MenuIsOpen or GuideTargets.isFocused() or localPlayer:GetAttribute("WatchSpectating") == true,
				v3
			)
		end

		local function buy()
			local v6 = offer()

			if
				not v6
				or v2
				or Menu.isAnyOpen()
				or GuiService.MenuIsOpen
				or GuideTargets.isFocused()
				or localPlayer:GetAttribute("WatchSpectating") == true
				or ProductPrices.get(v6) == nil
			then
				return
			end

			v2 = true
			refresh()
			task.spawn(function()
				local success, result = pcall(function()
					return child:InvokeServer(v6.Tier)
				end)
				v2 = false
				local v7 = (not success or type(result) ~= "table") and "Failed" or result.Code
				local v8 = v5[v7] or ""
				local v9 = os.clock() + 3
				v3 = v8
				v4 = v9
				Audio.result(v7)
				refresh()
			end)
		end

		v = Hud.create(localPlayer:WaitForChild("PlayerGui"), buy)

		for _, v6 in {
			DigPowerMultiplierConfig.Attribute,
			DigPowerMultiplierConfig.LegacyCheckedAttribute,
			"DoubleDigPower",
			"CurrenciesReady",
			"WatchSpectating",
			"AfkTraining"
		} do
			localPlayer:GetAttributeChangedSignal(v6):Connect(refresh)
		end

		ProductPrices.Changed:Connect(refresh)
		local total = 0
		RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total < 0.15 then
				return
			end

			total = 0
			refresh()
		end)
		refresh()
	end
}