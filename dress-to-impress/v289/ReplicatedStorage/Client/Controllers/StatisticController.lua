game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = ReplicatedStorage.Content
local Client = ReplicatedStorage.Client
local Controllers = Client.Controllers
local LocalPlayer = Players.LocalPlayer
local Packages = ReplicatedStorage.Packages
local DataController = require(Controllers.DataController)
local TransactionController = require(Controllers.TransactionController)
local NotificationController = require(Controllers.NotificationController)
require(Content.Types)
local Fusion = require(Packages.Fusion)
local Registry = require(Content.Marketplace.Gamepass.Registry)
local StatisticDisplay = require(Client.UI.Statistic.StatisticDisplay)
local Registry2 = require(Content.Statistic.Registry)
require(Content.Statistic)
local Signal = require(Packages.Signal)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local hud = PlayerGui:WaitForChild("HUD")
local ranks = PlayerGui:WaitForChild("Widgets"):WaitForChild("Ranks")
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local ForValues = Fusion.ForValues
local v = Registry:Get("VIP Pass")
local remoteFunction = GetRemoteFunction("MonthlySubCheck")
local StatisticController = { Name = "StatisticController", StatisticInspected = Signal.new() }

function StatisticController.Init(_)
	StatisticController:_BindStatisticHUD()
	StatisticController.StatisticInspected:Connect(function(p: string)
		if p == "Stars" then
			ranks:SetAttribute("Active", not ranks:GetAttribute("Active"))

			if ranks:GetAttribute("Active") then
				WidgetHandler.openUI(ranks)
			else
				WidgetHandler.closeUI(ranks)
			end
		elseif p == "Candy" then
			NotificationController:Notify(
				"Earn candy by completing all your daily tasks and leveling up in the Baddie Pass!",
				5
			)
		elseif p == "Taiyaki" then
			NotificationController:Notify("Earn Taiyaki by completing daily and seasonal challenges!", 5)
		end
	end)
end

function StatisticController.OwnsVIP(_)
	if TransactionController:OwnsGamepass(v.GamepassId) then
		return true, "Permanent"
	end

	local function subCheck() -- 2 equivalent calls inferred from this helper
		local v2, _ = remoteFunction:InvokeServer()

		if v2 then
			return true
		end

		return false
	end

	local vip = DataController:Get("VIP")

	if vip then
		local purchaseTime = vip.PurchaseTime

		if os.time() < purchaseTime + 2592000 or subCheck() then -- inferred equivalent call
			return true, "Monthly"
		end
	elseif subCheck() then -- inferred equivalent call
		return true, "Monthly"
	end

	return false
end

function StatisticController:BindToStatistic(p: string, p2)
	return DataController:BindToReplicaField({ "Stats", p }, p2)
end

function StatisticController:_BindStatisticHUD()
	local v2 = {}

	for _, v3 in Registry2:GetAll() do
		if v3.DisplayOnHUD then
			table.insert(v2, v3)
		end
	end

	Hydrate(hud.Stats)({
		[Children] = ForValues(v2, function(data)
			return StatisticDisplay({
				statisticName = data.Name,
				statisticIcon = data.Icon or "",
				statisticValue = StatisticController:BindToStatistic(data.Name, "Loading..."),
				onActivated = function()
					StatisticController.StatisticInspected:Fire(data.Name)
				end,
				layoutOrder = data.Metadata.LayoutOrder or 0
			})
		end, Fusion.cleanup)
	})
end

return StatisticController