local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local AdminShovelConfig = require(ReplicatedStorage.Shared.AdminShovelConfig)
local ProductPrices = require(script.Parent.ProductPrices)
local Reward = require(script.Parent.Market.Reward)
local Audio = require(script.Parent.Audio)
local Billboard = require(script.Billboard)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local localPlayer = Players.LocalPlayer
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		local child = ReplicatedStorage:WaitForChild(AdminShovelConfig.RemoteName)
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "AdminShovelRewards"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 100
		screenGui.Parent = playerGui
		local v = {}

		local function bind(proximityPrompt)
			if v[proximityPrompt] or not proximityPrompt:IsA("ProximityPrompt") then
				return
			end

			v[proximityPrompt] = Billboard.create(proximityPrompt)
			Billboard.refresh(v[proximityPrompt], localPlayer)
		end

		local function refresh() -- 2 equivalent calls inferred from this helper
			for _, v2 in v do
				Billboard.refresh(v2, localPlayer)
			end
		end

		CollectionService:GetInstanceAddedSignal(AdminShovelConfig.PromptTag):Connect(bind)
		CollectionService:GetInstanceRemovedSignal(AdminShovelConfig.PromptTag):Connect(function(p)
			if v[p] then
				v[p].Gui:Destroy()
				v[p] = nil
			end
		end)

		for _, proximityPrompt in CollectionService:GetTagged(AdminShovelConfig.PromptTag) do
			if v[proximityPrompt] or not proximityPrompt:IsA("ProximityPrompt") then
				continue
			end

			v[proximityPrompt] = Billboard.create(proximityPrompt)
			Billboard.refresh(v[proximityPrompt], localPlayer)
		end

		for _, v2 in { "CurrenciesReady", "AdminShovelOwned", "ShovelLevel" } do
			localPlayer:GetAttributeChangedSignal(v2):Connect(refresh)
		end

		ProductPrices.Changed:Connect(refresh)
		child.OnClientEvent:Connect(function(p)
			Audio.result(p, "Equip")
		end)
		ReplicatedStorage:WaitForChild("ShopReward").OnClientEvent:Connect(function(p)
			if p.Kind ~= "Shovel" or p.ShovelId ~= AdminShovelConfig.ShovelId then
				return
			end

			Reward.play(screenGui, "ADMIN SHOVEL UNLOCKED!", "Blue")
			refresh() -- inferred equivalent call
		end)
		refresh() -- inferred equivalent call
	end
}