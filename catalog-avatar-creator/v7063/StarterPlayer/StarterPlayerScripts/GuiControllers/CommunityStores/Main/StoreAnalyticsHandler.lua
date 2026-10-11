local StoreAnalyticsHandler = {}
local CommunityStoresRemoteFunction = game.ReplicatedStorage.Events:WaitForChild("CommunityStoresRemoteFunction")
local parentModule = require(script.Parent)
local ViewStoreHandler = require(script.Parent.ViewStoreHandler)
require(game.ReplicatedStorage.CatalogModule)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local GraphModule = require(game.ReplicatedStorage.Modules.GraphModule)
local communityStores = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores")
local scriptTemplates = communityStores:WaitForChild("ScriptTemplates")
local frames = communityStores:WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Frames")
local storeAnalytics = frames:WaitForChild("StoreAnalytics")
local transactions = storeAnalytics:WaitForChild("List"):WaitForChild("Transactions")
local revenue = storeAnalytics:WaitForChild("List"):WaitForChild("Revenue")
local totalRevenue = storeAnalytics:WaitForChild("List"):WaitForChild("TotalRevenue")
local trafficGraph = storeAnalytics:WaitForChild("List"):WaitForChild("TrafficGraph")
local totalTraffic = storeAnalytics:WaitForChild("List"):WaitForChild("TotalTraffic")
local storeInfo = frames:WaitForChild("ViewStore"):WaitForChild("StoreLayout"):WaitForChild("_StoreInfo")
local connections = {}
local CollectionService = game:GetService("CollectionService")

local function Clear()
	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v:Destroy()
	end

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	connections = {}
end

local v = nil
local v2 = nil

local function DisplayDailyStatisticsGraphs(p)
	totalRevenue.Text = `{NumbersUtil:addComas(not p.Sales and 0 or p.Sales.Count or 0)} Sales | {NumbersUtil:addComas(not p.Sales and 0 or p.Sales.Revenue or 0)} Revenue`
	revenue.DailyRevenueGraphHeader.Text = `Daily Revenue (past {30} days)`

	if not v then
		v = GraphModule.new(revenue.RevenueGraph)
	end

	if not v2 then
		v2 = GraphModule.new(trafficGraph.GraphHolder)
	end

	local v3 = CommunityStoresRemoteFunction:InvokeServer({
		Action = "GetDailyStatistics",
		StoreId = p.Id,
		TimePeriod = 30
	})
	warn("DailyStatisticsResponse:", v3)

	if not (v3.Success and v3.Result) then
		return game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v3.Message)
	end

	local result = v3.Result

	for _, v4 in pairs(result) do
		v4.Day = DateTime.fromIsoDate(v4.Day)
	end

	local revenues = {}
	local sales = {}
	local totalTraffics = {}
	local total = 0
	local total2 = 0
	local v4 = {}
	local v5 = {}

	for k, v6 in pairs(result) do
		table.insert(revenues, v6.Revenue or 0)
		table.insert(sales, v6.Sales or 0)
		table.insert(totalTraffics, v6.TotalTraffic or 0)
		total += v6.Visits or 0
		total2 += v6.TotalTraffic or 0

		for k2, _ in pairs(v6.TrafficSources or {}) do
			if v4[k2] ~= nil then
				continue
			end

			v4[k2] = {}

			for _ = 1, k - 1 do
				table.insert(v4[k2], 0)
			end
		end

		for k2, list in pairs(v4) do
			table.insert(list, v6.TrafficSources[k2] or 0)
		end

		table.insert(v5, v6.Day:FormatLocalTime("DD MMM YYYY", game.Players.LocalPlayer.LocaleId))
	end

	v:SetData({
		Revenue = {
			Color = Color3.fromRGB(85, 255, 127),
			Values = revenues,
			ZIndex = 2,
			yPaddingScale = 0.05,
			PointDetailsText = "<VALUE>"
		},
		Sales = {
			Color = Color3.fromRGB(0, 170, 255),
			Values = sales,
			Axis = "Secondary",
			ZIndex = 1,
			yPaddingScale = 0.3,
			PointDetailsText = "<VALUE> Sales"
		}
	}, v5)
	totalTraffic.Text = `{NumbersUtil:addComas(total2)} Total Traffic (Clicks) & {NumbersUtil:addComas(total)} Visits (past 30 days)`
	trafficGraph.GraphHeader.Text = `Clicks by Traffic Source (past {30} days)`
	local v6 = {
		Total = {
			Color = Color3.fromRGB(255, 205, 24),
			Values = totalTraffics,
			ZIndex = 10,
			yPaddingScale = 0.05,
			PointDetailsText = "Total: <VALUE>"
		}
	}
	local v7 = {
		Color3.fromRGB(0, 170, 255),
		Color3.fromRGB(189, 84, 255),
		Color3.fromRGB(255, 62, 62),
		Color3.fromRGB(22, 216, 45),
		Color3.fromRGB(255, 255, 255),
		Color3.fromRGB(255, 85, 255)
	}
	local count = 0

	for k, values in pairs(v4) do
		count += 1
		v6[k] = {
			Color = v7[count] or v7[#v7],
			Values = values,
			ZIndex = 1,
			yPaddingScale = 0.05,
			PointDetailsText = `{k}: <VALUE>`
		}
	end

	warn("TrafficGraphData:", v6)
	v2:SetData(v6, v5)
	warn("Graph Data:", v.Data)
end

local function DisplayTransactions(p)
	local now = os.time()
	local v3 = {}
	local v4 = 0
	local v5 = true
	transactions.PageSelector.TextLabel.Text = "Loading.."
	transactions.TransactionsHeader.Text = `Transactions ({NumbersUtil:addComas(not p.Sales and 0 or p.Sales.Count or 0)})`

	local function DisplayPage(p2)
		local batchNumber = math.max(p2, 1)

		if not (batchNumber ~= v4 and v5) then
			return
		end

		v5 = false

		if v3[batchNumber] == nil then
			local v6 = CommunityStoresRemoteFunction:InvokeServer({
				Action = "GetTransactions",
				BatchNumber = batchNumber,
				BatchSize = 10,
				SortType = "Newest",
				Id = p.Id,
				PurchasedBefore = now
			})

			if v6.Success and v6.Result then
				v3[batchNumber] = v6.Result
			else
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v6.Message)
			end
		end

		local v6 = v3[batchNumber]
		print("Transactions - Display Page:", batchNumber, "TransactionsOnThisPage:", v6)

		if v6 ~= nil then
			if #v6 == 0 and batchNumber > 1 then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("There are no more transactions to display.")
			else
				transactions.PageSelector.TextLabel.Text = `Page {batchNumber}`
				v4 = batchNumber

				for _, child in pairs(transactions.List:GetChildren()) do
					if child.Name == "TransactionCard" then
						child:Destroy()
					end
				end

				for k, v7 in pairs(v6) do
					local clone = scriptTemplates.TransactionCard:Clone()
					clone.LayoutOrder = k
					clone.BackgroundTransparency = k % 2
					clone.ItemName.Text = v7.ItemName
					clone.ItemImage.Image = `rbxthumb://type={v7.ItemType == "Bundle" and "BundleThumbnail" or "Asset"}&id={v7.ItemId}&w=150&h=150`
					clone.Timestamp.Text = DateTime.fromIsoDate(v7.Timestamp):FormatLocalTime(
						"MMM DD, YYYY\nh:mm A",
						game.Players.LocalPlayer.LocaleId
					)
					clone.PurchaserImage.Image = `rbxthumb://type=AvatarHeadShot&id={v7.SoldTo}&w=60&h=60`
					clone.PurchaserName.Text = v7.SoldToUsername or "[Username N/A]"
					clone.ItemPrice.Text = `{NumbersUtil:addComas(v7.Price or 0)}`
					CollectionService:AddTag(clone, script:GetFullName())
					clone.Parent = transactions.List
				end

				transactions.List.NoTransactionsNotice.Visible = #v6 == 0
			end
		end

		v5 = true
	end

	table.insert(connections, transactions.PageSelector.Next.Activated:Connect(function()
		DisplayPage(v4 + 1)
	end))
	table.insert(connections, transactions.PageSelector.Previous.Activated:Connect(function()
		DisplayPage(v4 - 1)
	end))
	task.defer(DisplayPage, 1)
end

storeAnalytics.Back.Activated:Connect(function()
	parentModule:DisplayFrame(frames.ViewStore)
	Clear()
end)

function StoreAnalyticsHandler:DisplayAnalyticsForStore(p)
	parentModule:DisplayFrame(frames.Loading)
	Clear()
	task.defer(DisplayDailyStatisticsGraphs, p)
	task.defer(DisplayTransactions, p)
	parentModule:DisplayFrame(storeAnalytics)
end

storeInfo.RightAligned.ViewStoreAnalytics.Activated:Connect(function()
	StoreAnalyticsHandler:DisplayAnalyticsForStore(ViewStoreHandler.CURRENT_STORE_INFO)
end)
return StoreAnalyticsHandler