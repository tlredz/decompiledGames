local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local ProgressionConfig = require(Shared.ProgressionConfig)
local FormatNumber = require(Shared.FormatNumber)
local RewardPopup = require(script.Parent.Parent.UI.RewardPopup)
local v = nil
return {
	play = function(p, p2)
		local cash = p2.Cash
		local digPower = p2.DigPower
		local v2 = v and v.Root.Parent == p

		if v then
			if v2 then
				cash += v.Cash
				digPower += v.Power
			end

			v.Root:Destroy()
		end

		local root = RewardPopup.play(p, {
			{
				Name = "Cash",
				Icon = ProgressionConfig.CashIcon,
				Text = "+$" .. FormatNumber(cash)
			},
			{
				Name = "DigPower",
				Icon = ProgressionConfig.PowerIcon,
				Text = "+" .. FormatNumber(digPower)
			}
		}, {
			Name = "IndexRewardPopup",
			StartScale = v2 and 0.92 or 0.65
		})
		local v3 = { Root = root, Cash = cash, Power = digPower }
		v = v3
		root.Destroying:Once(function()
			if v == v3 then
				v = nil
			end
		end)
	end
}