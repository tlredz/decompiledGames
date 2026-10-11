local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local PotionConfig = require(ReplicatedStorage.Shared.PotionConfig)
local PotionAssets = require(ReplicatedStorage.Shared.PotionAssets)
local PotionRules = require(ReplicatedStorage.Shared.PotionRules)
local View = require(script.View)
local Drink = require(script.Drink)
local Pickup = require(script.Pickup)
local UI = require(script.Parent.UI)
local HeldTools = require(script.Parent.DiscoveryVFX.HeldTools)
local Styles = require(script.Styles)
local Activation = require(script.Activation)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		task.spawn(function()
			local animation = Instance.new("Animation")
			animation.AnimationId = PotionAssets.DrinkAnimation
			pcall(function()
				local ContentProvider = game:GetService("ContentProvider")
				ContentProvider:PreloadAsync({ animation })
			end)
			animation:Destroy()
		end)
		local child = ReplicatedStorage:WaitForChild(PotionConfig.RemoteName)
		local consume = child:WaitForChild("Consume")
		local v = 0

		local function consume2(p)
			if os.clock() < v or localPlayer:GetAttribute("DrinkingPotion") then
				return
			end

			if UI.Menu.isAnyOpen() or GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() then
				return
			end

			v = os.clock() + 0.5
			consume:FireServer(p)
		end

		local v2 = View.new(localPlayer:WaitForChild("PlayerGui"))
		Activation.start(localPlayer, consume2)
		HeldTools.start("PotionTool", "PotionId", Styles, PotionConfig.Types)
		local total = 0
		RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total < 0.1 then
				return
			end

			total = 0
			local serverTimeNow = workspace:GetServerTimeNow()
			local v3 = {}

			for _, v4 in PotionConfig.Order do
				v3[v4] = math.max(0, PotionRules.deadline(localPlayer, v4) - serverTimeNow)
			end

			v2.update(v3)
		end)
		child:WaitForChild("Effect").OnClientEvent:Connect(function(p, p2, p3, p4, p5)
			if p == "Pickup" then
				Pickup.play(p2, p3, p4, p5)
			elseif p == "Drink" then
				Drink.play(p2, p3)
			elseif p == "Cancel" then
				Drink.stop(p2)
			elseif p == "Consumed" then
				Drink.complete(p2, p3)
			end
		end)
		localPlayer.CharacterRemoving:Connect(function()
			Drink.stop(localPlayer)
		end)
	end
}