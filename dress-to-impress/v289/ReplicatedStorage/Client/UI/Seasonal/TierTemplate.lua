local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
local Seasonal = ReplicatedStorage.Assets.UI.Templates.Seasonal
local Client = ReplicatedStorage.Client
local Controllers = Client.Controllers
local Reward = require(Content.Reward)
require(Content.Season)
local Registry = require(Content.Season.Registry)
local Button = require(Client.UI.Common.Button)
local Fusion = require(Packages.Fusion)
require(Content.Season.SeasonPass.SeasonPassTier)
local InventoryController = require(Controllers.InventoryController)
local Hydrate = Fusion.Hydrate
local Computed = Fusion.Computed
return function(data)
	local v = Registry:Get(data.season)
	local v2 = (data.diamond and v.SeasonalPass.DiamondTiers or v.SeasonalPass.Tiers)[data.tier]
	local clone = v2.VIPExclusive and Seasonal.VIPTierTemplate:Clone() or Seasonal.TierTemplate:Clone()
	clone.Background.Image = data.diamond and "rbxassetid://89900692764417" or clone.Background.Image
	local tier = clone:FindFirstChild("Tier", true)

	if tier and tier:IsA("TextLabel") then
		tier.Text = tostring(data.visualTier)
	end

	local computed = Computed(function()
		local v3 = data.seasonInternal:get()

		if not v3 then
			return nil
		end

		if data.diamond then
			return v3.DiamondTiers[data.tier]
		end

		return v3.Tiers[data.tier]
	end)
	local visible = Computed(function()
		local v3 = computed:get()
		return v3 ~= nil and v3.Claimed or false
	end)
	local visible2 = Computed(function()
		local v3 = data.seasonInternal:get()

		if v3 then
			return data.canClaimTier(v3, data.tier, data.visualTier, data.diamond) and not visible:get()
		end

		return false
	end)
	local visible3 = Computed(function()
		local v3 = data.seasonInternal:get()

		if not v3 then
			return false
		end

		if data.diamond then
			return not v3.DiamondUnlocked
		end

		return false
	end)
	local v3 = {}

	for _, reward in v2.Rewards do
		if reward.Type == Reward.Type.Item then
			table.insert(v3, InventoryController:BindToOwnsItem(reward.ItemName))
		end
	end

	local computed2 = Computed(function()
		for _, v4 in v3 do
			if v4:get() then
				return true
			end
		end

		return false
	end)
	local computed3 = Computed(function()
		local v4 = computed:get()

		if v4 and v4.Claimed and v4.WasRewarded then
			return v4.UsedFallbackReward == true and v2.FallbackReward ~= nil
		else
			return v2.FallbackReward ~= nil and computed2:get()
		end
	end)
	local computed4 = Computed(function()
		if computed3:get() and v2.FallbackReward then
			return v2.FallbackReward
		end

		return v2.Rewards[1]
	end)
	Hydrate(clone.Claimed)({ Visible = visible })
	Hydrate(clone.DiamondLocked)({ Visible = visible3 })
	Button(Hydrate(clone.Claim)({ Visible = visible2 }), {
		resizeOnInteraction = true,
		onActivated = function()
			data.onClaim(computed3:get())
		end
	})
	Hydrate(clone.Reward)({
		Image = Computed(function()
			local v4 = computed4:get()

			if computed3:get() or not v2.CustomIcon then
				return v4.Icon or Reward.getIcon(v4)
			end

			return v2.CustomIcon
		end)
	})
	Hydrate(clone.RewardText)({
		Text = Computed(function()
			return Reward.getDisplayText(computed4:get()) or ""
		end),
		Visible = Computed(function()
			local v4 = computed4:get()
			return v4.Type == Reward.Type.Statistic or v4.Type == Reward.Type.SeasonalExperience
		end)
	})
	return Hydrate(clone)({ Name = data.tier, LayoutOrder = data.layoutOrder })
end