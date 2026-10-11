local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local EggConfig = require(Shared.EggConfig)
local EggCatalog = require(Shared.EggCatalog)
local InstantHatchCatalog = require(Shared.InstantHatchCatalog)
local ProductPrices = require(script.Parent.Parent.ProductPrices)
local instantHatch = Shared.Parent:WaitForChild("EggRemotes"):WaitForChild("InstantHatch")
local v = {
	Loading = "Loading your inventory...",
	Busy = "Please wait a moment.",
	Pending = "Finish your current purchase first.",
	TooFar = "Move closer to your egg.",
	Ready = "This egg is ready. Use Hatch for free.",
	RobuxUnavailable = "Instant hatching is unavailable.",
	Invalid = "This egg is no longer available."
}
return {
	attach = function(instance, parent, callback)
		local localPlayer = Players.LocalPlayer
		local proximityPrompt = Instance.new("ProximityPrompt")
		local name = EggCatalog.Types[instance:GetAttribute("EggType")].Name
		proximityPrompt.Name = "InstantHatch"
		proximityPrompt.ObjectText = name
		local pickupReach = EggConfig.PickupReach
		proximityPrompt.HoldDuration = 0
		proximityPrompt.MaxActivationDistance = pickupReach
		proximityPrompt.RequiresLineOfSight = true
		local e = Enum.KeyCode.E
		local buttonX = Enum.KeyCode.ButtonX
		proximityPrompt.KeyboardKeyCode = e
		proximityPrompt.GamepadKeyCode = buttonX
		proximityPrompt.Enabled = false
		proximityPrompt.Parent = parent
		local v2 = false
		proximityPrompt.Triggered:Connect(function()
			if v2 or not proximityPrompt.Enabled then
				return
			end

			v2 = true
			proximityPrompt.Enabled = false
			local success, result = pcall(function()
				return instantHatch:InvokeServer(instance:GetAttribute("IncubationId"))
			end)
			v2 = false
			local v3 = (not success or type(result) ~= "table") and "Failed" or result.Code

			if v3 ~= "Prompted" and v3 ~= "Hatching" then
				callback(v[v3] or "Purchase unavailable. Please try again.")
			end
		end)
		return {
			update = function(p)
				local v3 = instance:GetAttribute("OwnerUserId") == localPlayer.UserId
				local v4 = (instance:GetAttribute("HatchAt") or 0) - p

				if
					not v3
					or v2
					or localPlayer:GetAttribute("CurrenciesReady") ~= true
					or instance:GetAttribute("HatchState") ~= "Growing"
					or v4 <= 0
				then
					proximityPrompt.Enabled = false
					return
				end

				local attributes = {}

				for _, tier in InstantHatchCatalog.Tiers do
					attributes[tier.Key] = localPlayer:GetAttribute(tier.Attribute)
				end

				local credit = InstantHatchCatalog.credit(attributes, v4)
				local offer = InstantHatchCatalog.offer(v4)
				local v5

				if not credit then
					v5 = ProductPrices.get(offer)
				end

				proximityPrompt.ActionText = credit and "Hatch Instantly (Use Skip)" or "Hatch Instantly"
				proximityPrompt.Enabled = credit ~= nil or v5 ~= nil
			end,
			destroy = function()
				proximityPrompt:Destroy()
			end
		}
	end
}