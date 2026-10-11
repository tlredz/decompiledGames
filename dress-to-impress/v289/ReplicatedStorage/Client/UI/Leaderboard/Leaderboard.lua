local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Client = ReplicatedStorage.Client
local Content = ReplicatedStorage.Content
local Assets = ReplicatedStorage.Assets
local Packages = ReplicatedStorage.Packages
local ui = Assets.UI
local ui2 = Client.UI
local Fusion = require(Packages.Fusion)
require(Content.Types)
local LeaderboardTemplate = require(ui2.Leaderboard.LeaderboardTemplate)
local Registry = require(Content.Leaderboard.Registry)
local Registry2 = require(Content.Statistic.Registry)
require(Content.Statistic)
local root = ui.Templates.Leaderboard.Root
local ForPairs = Fusion.ForPairs
local Computed = Fusion.Computed
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children

local function Leaderboard(data)
	local clone = root:Clone()
	local v = Registry2:Get(Registry:Get(data.leaderboardName).StatisticName)
	Hydrate(clone.Holder.List)({
		[Children] = ForPairs(Computed(function()
			local v2 = data.leaderboardData:get()

			if v2 then
				return v2.Entries
			end

			return {}
		end), function(placement: number, p)
			Registry:Get(data.leaderboardName)
			return placement, LeaderboardTemplate({
				placement = placement,
				userId = p.UserId,
				value = p.Value,
				icon = v.Icon or ""
			})
		end, Fusion.cleanup)
	})

	for _, image in clone.Holder.Top:GetChildren() do
		local name = tonumber(image.Name)

		if not (image:IsA("ImageLabel") and name) then
			continue
		end

		Hydrate(image.Icon)({
			Image = Computed(function()
				local v2 = data.leaderboardData:get()

				if not v2 then
					return ""
				end

				local entry = v2.Entries[name]

				if not entry then
					return ""
				end

				local success, result = pcall(function()
					return Players:GetUserThumbnailAsync(
						entry.UserId,
						Enum.ThumbnailType.HeadShot,
						Enum.ThumbnailSize.Size48x48
					)
				end)

				if success then
					return result
				end

				return ""
			end)
		})
		Hydrate(image.rank)({ Text = `#{name}` })
	end

	return Hydrate(clone)({ Adornee = data.adornee })
end

return Leaderboard