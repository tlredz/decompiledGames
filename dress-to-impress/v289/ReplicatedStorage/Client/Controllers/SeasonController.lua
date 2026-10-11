local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
local Utilities = ReplicatedStorage.Utilities
local Controllers = ReplicatedStorage.Client.Controllers
local LocalPlayer = Players.LocalPlayer
local ui = ReplicatedStorage.Client.UI
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local DataController = require(Controllers.DataController)
local RewardController = require(Controllers.RewardController)
local InterfaceController = require(Controllers.InterfaceController)
local NotificationController = require(Controllers.NotificationController)
local TransactionController = require(Controllers.TransactionController)
local TierTemplate = require(ui.Seasonal.TierTemplate)
local TierCircle = require(ui.Seasonal.TierCircle)
local AutoUIScale = require(ui.Common.AutoUIScale)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local Season = require(Content.Season)
local Reward = require(Content.Reward)
require(Content.Types)
local Fusion = require(Packages.Fusion)
local Button = require(ui.Common.Button)
local AutomaticScrollingFrame = require(ui.Common.AutomaticScrollingFrame)
local Registry = require(Content.Season.Registry)
local Registry2 = require(Content.Marketplace.Product.Registry)
require(Content.Season.SeasonPass.SeasonPassTier)
local GetRemoteFunction = require(Utilities.GetRemoteFunction)
local Children = Fusion.Children
local Hydrate = Fusion.Hydrate
local Computed = Fusion.Computed
local ForPairs = Fusion.ForPairs
local Observer = Fusion.Observer
local Tween = Fusion.Tween
local SeasonPass = PlayerGui:WaitForChild("SeasonPass")
local SeasonalPass = SeasonPass:WaitForChild("SeasonalPass")
local remoteFunction = GetRemoteFunction("ClaimSeasonPassTier")
local prompt = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Prompt")
local v = Registry2:Get("Diamond Baddie Pass")
local v2 = Registry2:Get("Skip Tier")
local v3 = Registry2:Get("Skip Tier 3")
local SeasonController = { Name = "SeasonController", Current = Registry:Current() }

function SeasonController:Init()
	WidgetHandler.register(SeasonalPass, SeasonalPass.CloseButton, {
		start = UDim2.fromScale(0.5, -1.4),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true
	})
	self.CurrentSeasonInternal = self:BindToCurrentSeason()
	self.InventoryBinding = DataController:BindToReplicaField({ "Inventory" }, {})
	self.FreeVisibleEntries = Computed(function()
		local v4 = self.InventoryBinding:get() or {}
		return self:_BuildVisibleTierEntries(
			SeasonController.Current.SeasonalPass.Tiers,
			self.CurrentSeasonInternal:get(),
			v4,
			false
		)
	end)
	self.DiamondVisibleEntries = Computed(function()
		local v4 = self.InventoryBinding:get() or {}
		return self:_BuildVisibleTierEntries(
			SeasonController.Current.SeasonalPass.DiamondTiers,
			self.CurrentSeasonInternal:get(),
			v4,
			true
		)
	end)
	self.CanClaimAnyVisibleTier = Computed(function()
		local v4 = self.CurrentSeasonInternal:get()

		if not v4 then
			return false
		end

		for _, v5 in { false, true } do
			local nextVisibleUnclaimedTier = self:GetNextVisibleUnclaimedTier(v4, self:GetVisibleTierEntries(v5), v5)

			if
				nextVisibleUnclaimedTier
				and self:CanClaimVisibleTier(v4, nextVisibleUnclaimedTier.Tier, nextVisibleUnclaimedTier.VisualTier, v5)
			then
				return true
			end
		end

		return false
	end)

	local function updateSeasonPassNotification() -- 1 equivalent call inferred from this helper
		if self.CanClaimAnyVisibleTier:get() then
			InterfaceController:PromptButtonNotification("SeasonalPass")
		else
			InterfaceController:ClearButtonNotification("SeasonalPass")
		end
	end

	Observer(self.CanClaimAnyVisibleTier):onChange(updateSeasonPassNotification)
	updateSeasonPassNotification() -- inferred equivalent call
	self:_InitSeasonalPass()
end

function SeasonController:BindToCurrentSeason()
	return DataController:BindToReplicaField({ "Seasonal", SeasonController.Current.Season }, nil)
end

function SeasonController:_HasItem(items, p: string)
	for _, item in items do
		if item.Name == p then
			return true
		end
	end

	return false
end

function SeasonController:_ShouldHideTier(p, p2, p3)
	if p2 and p2.Claimed or (p.FallbackReward ~= nil or #p.Rewards == 0) then
		return false
	end

	for _, reward in p.Rewards do
		if not (reward.Type == Reward.Type.Item and self:_HasItem(p3, reward.ItemName)) then
			return false
		end
	end

	return true
end

function SeasonController:_BuildVisibleTierEntries(items, p, p2, flag: boolean?)
	local current = SeasonController.Current
	local count = 0
	local result = {}

	for k, item in items do
		local v4

		if p then
			v4 = flag and p.DiamondTiers[k] or p.Tiers[k]
		end

		if not (current.SeasonalPass.ExtraTiersPast and not (current.SeasonalPass.ExtraTiersPast <= k) or not self:_ShouldHideTier(item, v4, p2)) then
			continue
		end

		count += 1
		table.insert(result, { Tier = k, VisualTier = count, Data = item })
	end

	return result
end

function SeasonController:GetVisibleTierEntries(flag: boolean?)
	return (flag and self.DiamondVisibleEntries or self.FreeVisibleEntries):get()
end

function SeasonController:GetNextVisibleUnclaimedTier(p, items, flag: boolean?)
	for _, item in items do
		local v4 = flag and p.DiamondTiers[item.Tier] or p.Tiers[item.Tier]

		if not (v4 and v4.Claimed) then
			return item
		end
	end

	return nil
end

function SeasonController:CanClaimVisibleTier(p, p2: number, _: number, flag: boolean?)
	if flag and not p.DiamondUnlocked then
		return false
	end

	local nextVisibleUnclaimedTier = self:GetNextVisibleUnclaimedTier(p, self:GetVisibleTierEntries(flag), flag)

	if nextVisibleUnclaimedTier and nextVisibleUnclaimedTier.Tier == p2 then
		return p.Experience >= Season.getCumulativeExperienceForTier(nextVisibleUnclaimedTier.VisualTier)
	end

	return false
end

function SeasonController:GetVisibleTierCount(flag: boolean?)
	return #self:GetVisibleTierEntries(flag)
end

function SeasonController:GetVisibleTierFromExperience(p, flag: boolean?)
	return (math.min(self:GetVisibleTierCount(flag), Season.getTierFromExperience(p.Experience)))
end

function SeasonController:GetVisibleNormalizedBarProgress(p)
	local count = #self:GetVisibleTierEntries(false)

	if count == 0 then
		return 1
	end

	local total = 0

	for i = 1, count do
		local incrementalExperienceForTier = Season.getIncrementalExperienceForTier(i)

		if p.Experience < total + incrementalExperienceForTier then
			local v4 = math.clamp((p.Experience - total) / incrementalExperienceForTier, 0, 1)
			return (math.clamp((i - 1 + v4) / count, 0, 1))
		else
			total += incrementalExperienceForTier
		end
	end

	return 1
end

function SeasonController.GetScale(_)
	if GuiService:IsTenFootInterface() then
		return 2
	end

	if SeasonPass.AbsoluteSize.X < 750 then
		return 0.55
	end

	if SeasonPass.AbsoluteSize.X < 850 then
		return 0.65
	end

	if SeasonPass.AbsoluteSize.X < 950 then
		return 0.75
	end

	if SeasonPass.AbsoluteSize.X < 1050 then
		return 0.85
	end

	if SeasonPass.AbsoluteSize.X < 1150 then
		return 0.95
	end

	local RunService = game:GetService("RunService")

	if RunService:IsStudio() then
		return 1
	end

	return 1.65
end

function SeasonController:HandleProductButtons(instance, p)
	Hydrate(Button(instance, {
		resizeOnInteraction = true,
		onActivated = function()
			if not p then
				prompt:Fire("Diamond Baddie Pass", true)
				return
			end

			if p.ProductId == v.ProductId then
				local v4 = self.CurrentSeasonInternal:get()

				if not v4 then
					return
				end

				if v4.DiamondUnlocked then
					NotificationController:Notify("You already own the Diamond Baddie Pass!")
					return
				end
			end

			TransactionController:PromptPurchase(p.ProductId, Enum.InfoType.Product)
		end
	}))({
		Visible = Computed(function()
			if not p or p.ProductId == v.ProductId then
				return true
			end

			local v4 = self.CurrentSeasonInternal:get()

			if v4 then
				return self:GetVisibleTierFromExperience(v4, false) <= self:GetVisibleTierCount(false) - instance:GetAttribute("TierOffset")
			end

			return false
		end)
	})
end

function SeasonController:_InitSeasonalPass()
	local _, scaleRatio = AutoUIScale({
		parent = SeasonPass,
		dominantAxis = 0.25,
		resolution = Vector2.new(1920, 1080),
		minScale = 0.1
	})
	AutomaticScrollingFrame({
		scrollingFrame = SeasonalPass.TierList,
		fillDirection = Enum.FillDirection.Horizontal,
		whitelist = { SeasonalPass.TierList.Free },
		blacklist = {},
		scaleRatio = scaleRatio
	})
	Hydrate(SeasonalPass.TierList.Free)({
		[Children] = ForPairs(self.FreeVisibleEntries, function(_: number, data)
			local data2 = data.Data
			return data.Tier, TierTemplate({
				onClaim = function(flag: boolean)
					local v4 = remoteFunction:InvokeServer(data.Tier, false)

					if v4.Success and v4.RewardsGranted then
						RewardController:DisplayRewards(flag and data2.FallbackReward and { data2.FallbackReward } or data2.Rewards)
					elseif not v4.Success then
						NotificationController:Notify(v4.Response, 3)
					end
				end,
				tier = data.Tier,
				visualTier = data.VisualTier,
				layoutOrder = data.VisualTier,
				canClaimTier = function(p, p2: number, p3: number, flag: boolean?)
					return self:CanClaimVisibleTier(p, p2, p3, flag)
				end,
				seasonInternal = self.CurrentSeasonInternal,
				season = SeasonController.Current.Season
			})
		end, Fusion.cleanup)
	})
	Hydrate(SeasonalPass.TierList.Progress.TierCircles)({
		[Children] = ForPairs(self.FreeVisibleEntries, function(_: number, p)
			return p.Tier, TierCircle({
				tier = p.Tier,
				visualTier = p.VisualTier,
				layoutOrder = p.VisualTier,
				canClaimTier = function(p2, p3: number, p4: number, flag: boolean?)
					return self:CanClaimVisibleTier(p2, p3, p4, flag)
				end,
				seasonInternal = self.CurrentSeasonInternal,
				season = SeasonController.Current.Season
			})
		end, Fusion.cleanup)
	})

	if #SeasonController.Current.SeasonalPass.DiamondTiers > 0 then
		Hydrate(SeasonalPass.TierList.Diamond)({
			[Children] = ForPairs(self.DiamondVisibleEntries, function(_: number, data)
				local data2 = data.Data
				return data.Tier, TierTemplate({
					onClaim = function(flag: boolean)
						local v4 = remoteFunction:InvokeServer(data.Tier, true)

						if v4.Success and v4.RewardsGranted then
							RewardController:DisplayRewards(flag and data2.FallbackReward and { data2.FallbackReward } or data2.Rewards)
						elseif not v4.Success then
							NotificationController:Notify(v4.Response, 3)
						end
					end,
					tier = data.Tier,
					visualTier = data.VisualTier,
					layoutOrder = data.VisualTier,
					canClaimTier = function(p, p2: number, p3: number, flag: boolean?)
						return self:CanClaimVisibleTier(p, p2, p3, flag)
					end,
					seasonInternal = self.CurrentSeasonInternal,
					season = SeasonController.Current.Season,
					diamond = true
				})
			end, Fusion.cleanup)
		})
	end

	Hydrate(SeasonalPass.EndsIn)({
		Text = Computed(function()
			local v4 = math.max(
				SeasonController.Current.EndTimestamp.UnixTimestamp - InterfaceController.CurrentTimestamp:get(),
				0
			)
			local v5 = v4 / 86400

			if v4 <= 0 then
				return "SEASON HAS ENDED"
			end

			return `ENDS IN {math.round(v5)} DAYS`
		end)
	})
	Hydrate(SeasonalPass.SeasonName)({
		Text = SeasonController.Current.DisplayName or SeasonController.Current.Name
	})
	Hydrate(SeasonalPass.SeasonName.SeasonNameShadow)({
		Text = SeasonController.Current.DisplayName or SeasonController.Current.Name
	})
	self:HandleProductButtons(SeasonalPass.Skip1, v2)
	self:HandleProductButtons(SeasonalPass.Skip3, v3)

	if #SeasonController.Current.SeasonalPass.DiamondTiers > 0 then
		self:HandleProductButtons(SeasonalPass.BuyDiamond, v)
		self:HandleProductButtons(SeasonalPass.GiftDiamond)
	end

	Button(SeasonalPass.ViewVIP, {
		onActivated = function()
			InterfaceController.OpenShop:Fire("Gamepasses", true)
		end,
		resizeOnInteraction = true
	})
	Hydrate(SeasonalPass.Progress.Bar)({
		Size = Computed(function()
			local v4 = self.CurrentSeasonInternal:get()

			if not v4 then
				return UDim2.fromScale(0, 0)
			end

			local nextVisibleUnclaimedTier = self:GetNextVisibleUnclaimedTier(
				v4,
				self:GetVisibleTierEntries(false),
				false
			)

			if not nextVisibleUnclaimedTier then
				return UDim2.fromScale(1, 1)
			end

			local incrementalExperienceForTier = Season.getIncrementalExperienceForTier(nextVisibleUnclaimedTier.VisualTier)
			local v5 = incrementalExperienceForTier - (Season.getCumulativeExperienceForTier(nextVisibleUnclaimedTier.VisualTier) - v4.Experience)
			return UDim2.fromScale(math.clamp(v5 / incrementalExperienceForTier, 0, 1), 1)
		end)
	})
	Hydrate(SeasonalPass.Progress.ProgressText)({
		Text = Computed(function()
			local v4 = self.CurrentSeasonInternal:get()

			if not v4 then
				return ""
			end

			local nextVisibleUnclaimedTier = self:GetNextVisibleUnclaimedTier(
				v4,
				self:GetVisibleTierEntries(false),
				false
			)

			if not nextVisibleUnclaimedTier then
				return "DONE"
			end

			local incrementalExperienceForTier = Season.getIncrementalExperienceForTier(nextVisibleUnclaimedTier.VisualTier)
			return `{math.clamp(
				incrementalExperienceForTier - (Season.getCumulativeExperienceForTier(nextVisibleUnclaimedTier.VisualTier) - v4.Experience),
				0,
				incrementalExperienceForTier
			)}/{incrementalExperienceForTier}`
		end)
	})
	local tween = Tween(Computed(function()
		local v4 = self.CurrentSeasonInternal:get()

		if not v4 then
			return UDim2.fromScale(0, 1)
		end

		if self:GetVisibleTierFromExperience(v4, false) == self:GetVisibleTierCount(false) then
			return UDim2.fromScale(1, 1)
		end

		local v5 = self:GetVisibleNormalizedBarProgress(v4) - 0.016
		return UDim2.fromScale(math.clamp(v5, 0, 1), 1)
	end), TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In))
	Hydrate(SeasonalPass.TierList.Progress.Bar)({ Size = tween })
	Hydrate(SeasonalPass.Progress.Icon.Tier)({
		Text = Computed(function()
			local v4 = self.CurrentSeasonInternal:get()

			if v4 then
				return (tostring(self:GetVisibleTierFromExperience(v4, false)))
			end

			return "-"
		end)
	})
end

return SeasonController