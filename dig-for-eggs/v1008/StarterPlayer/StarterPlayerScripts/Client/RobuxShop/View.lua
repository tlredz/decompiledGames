local UI = require(script.Parent.Parent.UI)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RobuxShopCatalog = require(ReplicatedStorage.Shared.RobuxShopCatalog)
local Card = require(script.Parent.Card)
local Navigation = require(script.Parent.Navigation)
local WindowStyle = require(script.Parent.Parent.UI.Menu.WindowStyle)
local GuiService = game:GetService("GuiService")
local Unfathomable = require(script.Parent.Unfathomable)
local Presentation = require(script.Parent.Presentation)
local View = { Geometry = WindowStyle.Geometry }

function View.create(menu, p)
	WindowStyle.apply(menu, "Shop", "Green")
	local frame = Instance.new("Frame")
	frame.Name = "ShopBackground"
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Active = false
	frame.Selectable = false
	frame.Interactable = true
	local udim = UDim2.fromScale(1, 1)
	local body = menu.Body
	frame.Size = udim
	frame.ZIndex = 5
	frame.Parent = body
	local scrollingFrame = Instance.new("ScrollingFrame")
	scrollingFrame.Name = "Products"
	scrollingFrame.BackgroundTransparency = 1
	scrollingFrame.BorderSizePixel = 0
	local udim2 = UDim2.fromScale(1, 0.935)
	local udim3 = UDim2.fromScale(0, 0)
	scrollingFrame.Size = udim2
	scrollingFrame.CanvasSize = udim3
	local y = Enum.AutomaticSize.Y
	local y2 = Enum.ScrollingDirection.Y
	scrollingFrame.AutomaticCanvasSize = y
	scrollingFrame.ScrollingDirection = y2
	scrollingFrame.ScrollBarImageColor3 = Color3.fromRGB(160, 185, 205)
	scrollingFrame.ScrollBarThickness = 5
	scrollingFrame.Selectable = false
	scrollingFrame.ZIndex = 8
	scrollingFrame.Parent = frame
	local uiListLayout = Instance.new("UIListLayout")
	local layoutOrder = Enum.SortOrder.LayoutOrder
	local center = Enum.HorizontalAlignment.Center
	uiListLayout.SortOrder = layoutOrder
	uiListLayout.HorizontalAlignment = center
	uiListLayout.Parent = scrollingFrame
	local v = {}
	local cards = {}
	local groups = {}
	local count = 0

	local function row(name, height)
		count += 1
		local frame2 = Instance.new("Frame")
		local layoutOrder2 = count
		frame2.Name = name
		frame2.BackgroundTransparency = 1
		frame2.LayoutOrder = layoutOrder2
		frame2.Size = UDim2.fromScale(0.98, 0)
		frame2.Parent = scrollingFrame
		table.insert(v, { Frame = frame2, Height = height })
		return frame2
	end

	local function section(text, color, p2, items)
		local parent = row(text, 0.12)
		UI.Panel.label({
			Parent = parent,
			Text = text,
			Size = UDim2.fromScale(0.98, 0.8),
			Position = UDim2.fromScale(0.01, 0.1),
			TextColor = color,
			StrokeColor = Color3.new(0, 0, 0),
			StrokeThickness = 0.055,
			ZIndex = 12
		})
		local v2 = { Rows = {} }
		table.insert(groups, v2)
		local v3 = 1

		for _, item in items do
			local frame2 = row(text .. "Row", 0.58)
			local v4 = {}

			for i = 1, item do
				local v5 = Card.create(frame2, p2[v3], i, item, p)
				table.insert(cards, v5)
				table.insert(v4, v5)
				v3 += 1
			end

			frame2:SetAttribute("CardRow", true)
			table.insert(v2.Rows, v4)
		end
	end

	row("TopPadding", 0.025)
	local egg = Unfathomable.create(row("UnfathomableOffer", 0.92), menu, scrollingFrame, p)
	table.insert(groups, {
		Rows = { egg.Buttons }
	})
	local passes = {}

	for _, pass in RobuxShopCatalog.Passes do
		if not pass.Hidden then
			table.insert(passes, pass)
		end
	end

	section("PASSES", Color3.fromRGB(255, 234, 40), passes, { #passes })
	section("DIG POWER", Color3.fromRGB(0, 224, 255), RobuxShopCatalog.Power, { 3, 3 })
	section("CASH", Color3.fromRGB(82, 255, 47), RobuxShopCatalog.Cash, { 3, 2 })
	row("BottomPadding", 0.045)

	local function resize()
		local y3 = scrollingFrame.AbsoluteWindowSize.Y

		for _, v2 in v do
			v2.Frame.Size = UDim2.new(0.98, 0, 0, y3 * v2.Height)
		end

		uiListLayout.Padding = UDim.new(0, y3 * 0.024)
	end

	scrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(resize)
	resize()
	local label = UI.Panel.label({
		Parent = menu.Body,
		Name = "Status",
		Text = "",
		Position = UDim2.fromScale(0.16, 0.94),
		Size = UDim2.fromScale(0.68, 0.05),
		StrokeColor = Color3.new(0, 0, 0),
		ZIndex = 20
	})
	local clone = table.clone(cards)

	for _, button in egg.Buttons do
		table.insert(clone, button)
	end

	Navigation.attach(menu, scrollingFrame, groups, clone)
	local v2 = {
		Root = frame,
		Cards = cards,
		Status = label,
		Scroll = scrollingFrame,
		Menu = menu,
		Groups = groups,
		Egg = egg
	}
	Presentation.attach(v2)
	return v2
end

function View.refresh(data, p, p2, value)
	local selectedObject = GuiService.SelectedObject
	local v = selectedObject and selectedObject:IsDescendantOf(data.Root)
	Unfathomable.refresh(data.Egg, p)

	for _, card in data.Cards do
		Card.refresh(card, p, p2)
	end

	Navigation.link(data.Menu, data.Groups)

	if v and not GuiService.SelectedObject then
		data.Menu:Select(data.Menu.Close.Root.NextSelectionDown)
	end

	data.Status.Text = value or ""
end

return View