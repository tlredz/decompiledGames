local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Player = require(ReplicatedStorage.Utilities.Player)
local Fusion = require(Packages.Fusion)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local analytics = Player.GetPlayerGui():WaitForChild("Widgets"):WaitForChild("Analytics")
local remoteEvent = GetRemoteEvent("OpenAnalytics")
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local AnalyticsController = { Name = "AnalyticsController", Increments = Fusion.Value({}) }

function AnalyticsController:Init()
	remoteEvent.OnClientEvent:Connect(function(p)
		WidgetHandler.openUI(analytics)
		AnalyticsController.Increments:set(p)
	end)
	self:_BootAnalyticsInterface()
end

function AnalyticsController:_BootAnalyticsInterface()
	WidgetHandler.register(analytics, analytics:FindFirstChild("CloseButton"), {
		start = UDim2.fromScale(0.5, -1.4),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true
	})
	local computed = Fusion.Computed(function()
		local result = {}

		for k, v in pairs(AnalyticsController.Increments:get()) do
			if type(v) == "table" then
				for k2, v2 in pairs(v) do
					result[k2] = v2
				end
			else
				result[k] = v
			end
		end

		return result
	end)
	local statisticList = analytics:FindFirstChild("StatisticList")
	local template = statisticList:FindFirstChild("Template")
	Hydrate(statisticList)({
		[Children] = Fusion.ForPairs(computed, function(p, p2)
			local clone = template:Clone()
			Hydrate(clone.Content.StatisticName.Display)({ Text = p })
			Hydrate(clone.Content.StatisticValue.Display)({ Text = tostring(p2) })
			return p, Hydrate(clone)({ Name = p, Visible = true })
		end, Fusion.cleanup),
		AutomaticCanvasSize = Enum.AutomaticSize.Y
	})
	Hydrate((statisticList:FindFirstChildWhichIsA("UIListLayout")))({
		SortOrder = Enum.SortOrder.Name
	})
end

return AnalyticsController