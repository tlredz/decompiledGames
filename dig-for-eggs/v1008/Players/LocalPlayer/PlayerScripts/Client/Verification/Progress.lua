local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local VerificationHostsConfig = require(Shared.VerificationHostsConfig)
local VerificationRules = require(Shared.VerificationRules)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local localPlayer = Players.LocalPlayer

		local function refresh(instance)
			local title = VerificationRules.title(localPlayer:GetAttribute("VerificationClaimCount"))

			if instance:IsA("TextLabel") then
				instance.Text = title
			elseif instance:IsA("ProximityPrompt") then
				instance.ObjectText = title
			end
		end

		local function refreshAll() -- 1 equivalent call inferred from this helper
			for _, instance in CollectionService:GetTagged(VerificationHostsConfig.ProgressTag) do
				local title = VerificationRules.title(localPlayer:GetAttribute("VerificationClaimCount"))

				if instance:IsA("TextLabel") then
					instance.Text = title
				elseif instance:IsA("ProximityPrompt") then
					instance.ObjectText = title
				end
			end
		end

		CollectionService:GetInstanceAddedSignal(VerificationHostsConfig.ProgressTag):Connect(refresh)
		localPlayer:GetAttributeChangedSignal("VerificationClaimCount"):Connect(refreshAll)
		refreshAll() -- inferred equivalent call
	end
}