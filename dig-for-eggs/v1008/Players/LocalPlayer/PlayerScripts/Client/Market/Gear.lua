local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GearConfig = require(ReplicatedStorage.Shared.GearConfig)
local UI = require(script.Parent.Parent.UI)
local Audio = require(script.Parent.Parent.Audio)
local WindowStyle = require(script.Parent.Parent.UI.Menu.WindowStyle)
local GearCard = require(script.Parent.GearCard)
local ShovelLayout = require(script.Parent.ShovelLayout)
local GearRestock = require(script.Parent.GearRestock)
local ShovelCatalog = require(ReplicatedStorage.Shared.ShovelCatalog)
local Reward = require(script.Parent.Reward)
local ProductPrices = require(script.Parent.Parent.ProductPrices)
local v = {
	NotEnoughCash = "NOT ENOUGH CASH",
	TooFar = "MOVE CLOSER",
	Loading = "LOADING...",
	PriceChanged = "PRICE UPDATED",
	Failed = "PLEASE TRY AGAIN",
	Busy = "PLEASE TRY AGAIN",
	NotOwned = "BUY THIS DRILL FIRST",
	Owned = "ALREADY OWNED",
	HotbarOnly = "SELECT IT IN YOUR HOTBAR",
	NoStock = "NO STOCK",
	StockChanged = "STOCK UPDATED - TRY AGAIN",
	Restricted = "RESTOCK UNAVAILABLE",
	Pending = "FINISH YOUR PURCHASE",
	RobuxUnavailable = "ROBUX UNAVAILABLE",
	SaveUnavailable = "PLEASE TRY AGAIN"
}
return {
	new = function(object)
		local child = ReplicatedStorage:WaitForChild("MarketRemotes"):WaitForChild(GearConfig.ShopRemote)
		local localPlayer = Players.LocalPlayer
		local v2 = { Snapshot = {}, Busy = false }
		local v3 = {}
		local scrollingFrame = nil
		local count = 0
		local v4 = false

		local function visible() -- 7 equivalent calls inferred from this helper
			return object.IsOpen and scrollingFrame and scrollingFrame.Parent == object.Body
		end

		local function refresh()
			if not visible() then -- inferred equivalent call
				return
			end

			local busy = v2.Busy or localPlayer:GetAttribute("ProductPurchaseOpen") == true

			for _, v5 in v3 do
				v5:Refresh(
					v2.Snapshot,
					busy,
					localPlayer:GetAttribute("Cash") or 0,
					localPlayer:GetAttribute("ActiveDrillId")
				)
			end
		end

		local function snapshot()
			if v4 or v2.Busy then
				return
			end

			v4 = true
			local v5 = count
			local success, result = pcall(function()
				return child:InvokeServer("Open")
			end)
			v4 = false

			if v5 == count and not v2.Busy and success and type(result) == "table" and result.Counts then
				v2.Snapshot = result
			end

			refresh()
		end

		local function restock(object2)
			if v2.Busy or localPlayer:GetAttribute("ProductPurchaseOpen") then
				return
			end

			count += 1
			v2.Busy = true
			refresh()
			object2:SetLoading(true)
			task.spawn(function()
				local success, result = pcall(function()
					return child:InvokeServer("Restock")
				end)
				v2.Busy = false
				local v5 = (not success or type(result) ~= "table") and "Failed" or result.Code

				if success and type(result) == "table" and result.Counts then
					v2.Snapshot = result
				end

				refresh()

				if
					not object.IsOpen
					or not scrollingFrame
					or scrollingFrame.Parent ~= object.Body
					or not object2.Root.Parent
				then
					return
				end

				object2:SetLoading(false)

				if v5 ~= "Prompted" and v5 ~= "Purchased" then
					Audio.result(v5)
					v2.RestockError = v[v5] or "PLEASE TRY AGAIN"
					v2.RestockErrorUntil = os.clock() + 3
				end
			end)
		end

		local function activate(p, p2, object2)
			if v2.Busy or localPlayer:GetAttribute("ProductPurchaseOpen") then
				return
			end

			local index = ShovelCatalog.index(p2)
			local v5 = index and ShovelCatalog.Tiers[index]
			local v6 = v2.Snapshot.Owned and v2.Snapshot.Owned[p2]

			if v5 and v6 then
				if p == "Robux" then
					return
				else
					p = localPlayer:GetAttribute("ActiveDrillId") == p2 and "Unequip" or "Equip"
				end
			end

			local cost

			if v5 then
				cost = v5.Cost
			else
				cost = v2.Snapshot.Prices and v2.Snapshot.Prices[p2]
			end

			local stock = v2.Snapshot.Stock

			if p == "Buy" and (not cost or not stock or (stock.Remaining[p2] or 0) <= 0) then
				return
			end

			count += 1
			local v7 = count
			v2.Busy = true
			refresh()
			object2:SetLoading(true)
			task.spawn(function()
				local success, result = pcall(function()
					return child:InvokeServer(p, p2, cost, stock and stock.Key)
				end)
				v2.Busy = false
				local v8 = (not success or type(result) ~= "table") and "Failed" or result.Code

				if success and type(result) == "table" and result.Counts then
					v2.Snapshot = result
				end

				if v8 == "Unequipped" then
					Audio.play("Equip")
				elseif p == "Buy" or v8 ~= "Purchased" then
					Audio.result(v8, v8 == "Purchased" and "Unlock" or "Equip")
				end

				refresh()

				if
					not object.IsOpen
					or not scrollingFrame
					or scrollingFrame.Parent ~= object.Body
					or not object2.Root.Parent
				then
					return
				end

				object2:SetLoading(false)
				object:Select(object2.Root)

				if p == "Buy" and v8 == "Purchased" then
					Reward.confetti(object.Gui)
				end

				if v8 ~= "Purchased" and v8 ~= "Equipped" and v8 ~= "Unequipped" and v8 ~= "Prompted" then
					object2:SetText(v[v8] or "PLEASE TRY AGAIN")
					task.delay(2, function()
						if v7 == count and object2.Root.Parent and not v2.Busy then
							refresh()
						end
					end)
				end
			end)
		end

		localPlayer:GetAttributeChangedSignal("Cash"):Connect(refresh)
		localPlayer:GetAttributeChangedSignal("ActiveDrillId"):Connect(refresh)
		localPlayer:GetAttributeChangedSignal("ProductPurchaseOpen"):Connect(refresh)
		ProductPrices.Changed:Connect(refresh)
		localPlayer:GetAttributeChangedSignal("CurrenciesReady"):Connect(function()
			if visible() and localPlayer:GetAttribute("CurrenciesReady") then -- inferred equivalent call
				task.spawn(snapshot)
			end
		end)
		localPlayer:GetAttributeChangedSignal("ShovelInventoryRevision"):Connect(function()
			if visible() and not v2.Busy then -- inferred equivalent call
				task.defer(snapshot)
			end
		end)
		localPlayer:GetAttributeChangedSignal("GearRevision"):Connect(function()
			if visible() and not v2.Busy then -- inferred equivalent call
				task.delay(0.2, function()
					if visible() then -- inferred equivalent call
						snapshot()
					end
				end)
			end
		end)
		localPlayer:GetAttributeChangedSignal("GearStockRevision"):Connect(function()
			if visible() then -- inferred equivalent call
				task.delay(0.3, function()
					if visible() then -- inferred equivalent call
						snapshot()
					end
				end)
				Audio.result("Purchased", "Unlock")
				Reward.play(object.Gui, "YOUR GEAR HAS RESTOCKED!", "Gold")
			end
		end)

		function v2.Open(_)
			if not object:Show("Gear", UI.HudIcons.DigSite, "Purple", WindowStyle.Geometry) then
				return
			end

			object.Gui:SetAttribute("HideToolbar", true)
			WindowStyle.apply(object, "Gear Shop", "Blue")
			scrollingFrame = Instance.new("ScrollingFrame")
			local v5 = scrollingFrame
			scrollingFrame.Name = "GearOffers"
			v5.Active = true
			local v6 = scrollingFrame
			local v7 = scrollingFrame
			local x = Enum.AutomaticSize.X
			local x2 = Enum.ScrollingDirection.X
			v6.AutomaticCanvasSize = x
			v7.ScrollingDirection = x2
			local v8 = scrollingFrame
			local v9 = scrollingFrame
			scrollingFrame.CanvasSize = UDim2.new()
			v8.BackgroundTransparency = 1
			v9.BorderSizePixel = 0
			scrollingFrame.Size = UDim2.fromScale(1, 1)
			local v10 = scrollingFrame
			local v11 = scrollingFrame
			local color = Color3.fromRGB(160, 185, 205)
			v10.ScrollBarThickness = 5
			v11.ScrollBarImageColor3 = color
			local v12 = scrollingFrame
			local v13 = scrollingFrame
			local body = object.Body
			v12.ZIndex = 9
			v13.Parent = body
			local uiListLayout = Instance.new("UIListLayout")
			local horizontal = Enum.FillDirection.Horizontal
			local layoutOrder = Enum.SortOrder.LayoutOrder
			local udim = UDim.new(0.015, 0)
			uiListLayout.FillDirection = horizontal
			uiListLayout.SortOrder = layoutOrder
			uiListLayout.Padding = udim
			uiListLayout.Parent = scrollingFrame

			for _, layoutOrder2 in { 0, 1000 } do
				local frame = Instance.new("Frame")
				frame.Name = "Padding"
				frame.BackgroundTransparency = 1
				frame.LayoutOrder = layoutOrder2
				local udim2 = UDim2.fromScale(0.008, 0.97)
				local parent = scrollingFrame
				frame.Size = udim2
				frame.Parent = parent
			end

			v3 = {}

			for k, v14 in GearConfig.Order do
				table.insert(v3, GearCard.create(scrollingFrame, v14, k, activate))
			end

			for _, tier in ShovelCatalog.Tiers do
				if tier.Kind == "Drill" then
					table.insert(v3, GearCard.create(scrollingFrame, tier.Id, #v3 + 1, activate))
				end
			end

			ShovelLayout.attach(scrollingFrame, v3, uiListLayout)
			GearRestock.create(object, localPlayer, v2, visible, restock, snapshot, scrollingFrame)
			refresh()
			object:Select(v3[1].Cash.Root)
			task.spawn(snapshot)
		end

		return v2
	end
}