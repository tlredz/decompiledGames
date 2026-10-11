local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UI = require(script.Parent.Parent.UI)
local ShovelCard = require(script.Parent.ShovelCard)
local ShovelLayout = require(script.Parent.ShovelLayout)
local WindowStyle = require(script.Parent.Parent.UI.Menu.WindowStyle)
local Reward = require(script.Parent.Reward)
local Audio = require(script.Parent.Parent.Audio)
local ProductPrices = require(script.Parent.Parent.ProductPrices)
local ShovelScrollDiagnostics = require(script.Parent.Parent.ShovelScrollDiagnostics)
local ShovelCatalog = require(ReplicatedStorage.Shared.ShovelCatalog)
local v = {
	Purchased = "NEW SHOVEL EQUIPPED!",
	Equipped = "SHOVEL EQUIPPED",
	Owned = "ALREADY OWNED",
	NotEnoughCash = "NOT ENOUGH CASH",
	NotOwned = "BUY THIS SHOVEL FIRST",
	TooFar = "MOVE CLOSER TO THE STALL",
	Prompted = "CONFIRM YOUR ROBUX PURCHASE",
	Pending = "PURCHASE ALREADY OPEN",
	RobuxUnavailable = "ROBUX UNAVAILABLE",
	Loading = "LOADING...",
	Failed = "PURCHASE FAILED"
}
return {
	new = function(object)
		local child = ReplicatedStorage:WaitForChild("MarketRemotes"):WaitForChild(ShovelCatalog.RemoteName)
		local v2 = {
			Snapshot = {
				Level = 1,
				Owned = { Basic = true }
			},
			Busy = false
		}
		local v3 = {}
		local scrollingFrame = nil
		local v4 = nil

		local function visible() -- 2 equivalent calls inferred from this helper
			return object.IsOpen and scrollingFrame and scrollingFrame.Parent == object.Body
		end

		local function refresh()
			if not visible() then -- inferred equivalent call
				return
			end

			ShovelScrollDiagnostics.mark("Refresh")
			local cash = Players.LocalPlayer:GetAttribute("Cash") or 0

			for _, v5 in v3 do
				v5:Refresh(v2.Snapshot, v2.Busy, cash)
			end
		end

		local function snapshot(value)
			local success, result = pcall(function()
				return child:InvokeServer(value or "Snapshot")
			end)
			ShovelScrollDiagnostics.mark("SnapshotResponse")

			if success and type(result) == "table" and result.Owned then
				v2.Snapshot = result
			end

			refresh()
			return success
		end

		local function activate(p, p2, object2)
			if v2.Busy then
				return
			end

			ShovelScrollDiagnostics.mark("PurchaseRequest")
			v2.Busy = true
			refresh()
			object2:SetLoading(true)
			task.spawn(function()
				local success, result = pcall(function()
					return child:InvokeServer(p, p2)
				end)
				ShovelScrollDiagnostics.mark("PurchaseResponse")
				v2.Busy = false
				local v5 = (not success or type(result) ~= "table") and "Failed" or result.Code
				Audio.result(v5, v5 == "Purchased" and "Unlock" or "Equip")

				if success and type(result) == "table" and result.Owned then
					v2.Snapshot = result
				end

				if
					not object.IsOpen
					or not scrollingFrame
					or scrollingFrame.Parent ~= object.Body
					or not object2.Root.Parent
				then
					return
				end

				object2:SetLoading(false)
				refresh()
				v4.Text = v[v5] or "TRY AGAIN"
				object:Select(object2.Root)

				if v5 == "Purchased" then
					Reward.play(object.Gui, "SHOVEL UNLOCKED!", "Gold")
				end
			end)
		end

		ProductPrices.Changed:Connect(refresh)
		Players.LocalPlayer:GetAttributeChangedSignal("Cash"):Connect(refresh)
		Players.LocalPlayer:GetAttributeChangedSignal("ShovelInventoryRevision"):Connect(function()
			if visible() then -- inferred equivalent call
				task.defer(snapshot)
			end
		end)

		function v2.Open(_)
			ShovelScrollDiagnostics.mark("OpenRequest")

			if not object:Show("Shovels", UI.HudIcons.DigSite, "Purple", WindowStyle.Geometry) then
				return
			end

			object.Gui:SetAttribute("HideToolbar", true)
			WindowStyle.apply(object, "Shovels", "Purple")
			scrollingFrame = Instance.new("ScrollingFrame")
			local v5 = scrollingFrame
			scrollingFrame.Name = "ShovelOffers"
			v5.Active = true
			scrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.X
			local v6 = scrollingFrame
			local v7 = scrollingFrame
			local udim = UDim2.new()
			local x = Enum.ScrollingDirection.X
			v6.CanvasSize = udim
			v7.ScrollingDirection = x
			local v8 = scrollingFrame
			scrollingFrame.BackgroundTransparency = 1
			v8.BorderSizePixel = 0
			scrollingFrame.Size = UDim2.fromScale(1, 0.94)
			local v9 = scrollingFrame
			local v10 = scrollingFrame
			local color = Color3.fromRGB(160, 185, 205)
			v9.ScrollBarThickness = 5
			v10.ScrollBarImageColor3 = color
			local v11 = scrollingFrame
			local v12 = scrollingFrame
			local body = object.Body
			v11.ZIndex = 9
			v12.Parent = body
			local uiListLayout = Instance.new("UIListLayout")
			local horizontal = Enum.FillDirection.Horizontal
			local layoutOrder = Enum.SortOrder.LayoutOrder
			uiListLayout.FillDirection = horizontal
			uiListLayout.SortOrder = layoutOrder
			local udim2 = UDim.new(0.015, 0)
			local parent = scrollingFrame
			uiListLayout.Padding = udim2
			uiListLayout.Parent = parent

			for _, layoutOrder2 in { 0, 1000 } do
				local frame = Instance.new("Frame")
				frame.Name = "Padding"
				frame.BackgroundTransparency = 1
				frame.LayoutOrder = layoutOrder2
				local udim3 = UDim2.fromScale(0.008, 0.97)
				local parent2 = scrollingFrame
				frame.Size = udim3
				frame.Parent = parent2
			end

			v3 = {}

			for k, tier in ShovelCatalog.Tiers do
				if not tier.GearOnly then
					table.insert(v3, ShovelCard.create(scrollingFrame, tier, k, activate))
				end
			end

			v4 = UI.Panel.label({
				Parent = object.Body,
				Text = "",
				Position = UDim2.fromScale(0.11, 0.95),
				Size = UDim2.fromScale(0.78, 0.045),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 16
			})
			refresh()
			ShovelLayout.attach(scrollingFrame, v3, uiListLayout)
			object:Select(v3[2].Cash.Root)
			task.spawn(snapshot, "Open")
		end

		return v2
	end
}