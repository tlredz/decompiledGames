local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Utilities = ReplicatedStorage.Utilities
local Packages = ReplicatedStorage.Packages
local Statistic = ReplicatedStorage.Assets.UI.Templates.Statistic
local Client = ReplicatedStorage.Client
local Logger = require(Utilities.Logger)
local v = Logger.new(script)
local Fusion = require(Packages.Fusion)
local Button = require(Client.UI.Common.Button)
local Hydrate = Fusion.Hydrate
local OnEvent = Fusion.OnEvent
return function(data)
	local child = Statistic:FindFirstChild(data.statisticName)

	if not child then
		v:Warn(`Failed to find statistic display template for: {data.statisticName}!`)
		return
	end

	local clone = child:Clone()
	clone.InteractiveIcon.Image = data.statisticIcon
	Hydrate(clone.StatisticValue)({ Text = data.statisticValue })
	Hydrate(clone.StatisticValue.TextLabel)({ Text = data.statisticValue })
	return Button(Hydrate(clone)({
		Name = `{data.statisticName}Display`,
		LayoutOrder = data.layoutOrder
	}), {
		resizeOnInteraction = true,
		onActivated = function()
			data.onActivated()
		end
	})
end