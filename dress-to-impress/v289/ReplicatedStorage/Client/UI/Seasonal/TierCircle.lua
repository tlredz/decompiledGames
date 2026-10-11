local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Assets = ReplicatedStorage.Assets
local Content = ReplicatedStorage.Content
local Fusion = require(Packages.Fusion)
require(Content.Season)
require(Content.Season.SeasonPass.SeasonPassTier)
local Registry = require(Content.Season.Registry)
local tierCircle = Assets.UI.Templates.Seasonal.TierCircle
local Hydrate = Fusion.Hydrate
local Computed = Fusion.Computed
return function(data)
	local tier = Registry:Get(data.season).SeasonalPass.Tiers[data.tier]
	local computed = Computed(function()
		local v = data.seasonInternal:get()

		if v then
			return v.Tiers[data.tier].Claimed
		end

		return false
	end)
	local computed2 = Computed(function()
		local v = data.seasonInternal:get()

		if v then
			return data.canClaimTier(v, data.tier, data.visualTier, false) and not computed:get()
		end

		return false
	end)
	local image = Computed(function()
		if computed:get() or computed2:get() then
			if tier.VIPExclusive then
				return "rbxassetid://80218469195244"
			end

			return "rbxassetid://91559671082585"
		else
			return "rbxassetid://114997441440557"
		end
	end)
	local color = Computed(function()
		if computed:get() or computed2:get() then
			return tier.VIPExclusive and Color3.fromRGB(244, 162, 61) or Color3.fromRGB(244, 73, 178)
		end

		return Color3.fromRGB(152, 152, 152)
	end)
	local clone = tierCircle:Clone()
	Hydrate(clone.Status.Label)({ Text = tostring(data.visualTier) })
	Hydrate(clone.Status)({ Image = image })
	Hydrate(clone.Status.Label.UIStroke)({ Color = color })
	return Hydrate(clone)({ LayoutOrder = data.layoutOrder })
end