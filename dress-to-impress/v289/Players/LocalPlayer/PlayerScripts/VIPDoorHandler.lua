local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StatisticController = require(ReplicatedStorage.Client.Controllers.StatisticController)
local LocalPlayer = Players.LocalPlayer

local function handleDoor(instance) -- 1 equivalent call inferred from this helper
	if instance:GetAttribute("Working") then
		return
	end

	instance:SetAttribute("Working", true)
	instance.Touched:Connect(function(otherPart)
		if Players:GetPlayerFromCharacter(otherPart.Parent) == LocalPlayer then
			if StatisticController:OwnsVIP() then
				instance.CanCollide = false
			else
				MarketplaceService:PromptGamePassPurchase(LocalPlayer, 647191068)
			end
		end
	end)
end

for _, v in CollectionService:GetTagged("VIPDoor") do
	handleDoor(v) -- inferred equivalent call
end

CollectionService:GetInstanceAddedSignal("VIPDoor"):Connect(handleDoor)