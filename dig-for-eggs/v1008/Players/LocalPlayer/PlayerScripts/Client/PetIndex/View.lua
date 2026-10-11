local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UI = require(script.Parent.Parent.UI)
local Card = require(script.Parent.Card)
local Grid = require(script.Parent.Grid)
local Style = require(script.Parent.Style)
local Window = require(script.Parent.Window)
local AnimalCatalog = require(ReplicatedStorage.Shared.AnimalCatalog)
local PetIndexRules = require(ReplicatedStorage.Shared.PetIndexRules)
local View = { Geometry = Window.Geometry }

function View.pages(p)
	local result = {}

	for _, rarity in PetIndexRules.Order do
		local group = PetIndexRules.group(AnimalCatalog, rarity, p)

		if #group > 0 then
			table.insert(result, {
				Rarity = rarity,
				Species = group,
				Huge = p == true,
				Titanic = p == "Titanic"
			})
		end
	end

	return result
end

function View.create(p, page, data)
	Window.apply(p)
	local frame = Instance.new("Frame")
	frame.Name = "VariantTabs"
	frame.BackgroundTransparency = 1
	frame.AnchorPoint = Vector2.new(1, 0.5)
	local udim = UDim2.fromScale(-0.025, 0.43)
	local udim2 = UDim2.fromScale(0.16, 0.6)
	frame.Position = udim
	frame.Size = udim2
	local body = p.Body
	frame.ZIndex = 30
	frame.Parent = body
	local v = { Cards = {}, Page = page }

	for k, v2 in { false, true, "Titanic" } do
		local tone = (page.Titanic and "Titanic" or page.Huge == true) == v2 and "Gold" or "Blue"
		local new = UI.Button.new
		local v3 = {
			Parent = frame,
			Name = v2 == "Titanic" and "TitanicTab" or v2 and "HugeTab" or "RegularTab",
			Text = v2 == "Titanic" and "TITANIC" or v2 and "HUGE" or "REGULAR",
			Tone = tone,
			Size = UDim2.fromScale(1, 0.28),
			Position = UDim2.fromScale(0.5, 0.16 + (k - 1) * 0.33),
			UseAspectRatio = false,
			ZIndex = 31,
			GamepadKeyCode = 0,
			OnActivated = 0
		}
		local buttonR3

		if v2 == "Titanic" then
			buttonR3 = Enum.KeyCode.ButtonR3
		elseif v2 then
			buttonR3 = Enum.KeyCode.ButtonR2
		else
			buttonR3 = Enum.KeyCode.ButtonL2
		end

		v3.GamepadKeyCode = buttonR3
		local v4 = v2

		function v3.OnActivated()
			data.Tab(v4)
		end

		local v5 = new(v3)
		Style.button(v5, tone)
	end

	Style.panel({
		Parent = p.Body,
		Name = "CollectionWell",
		Position = UDim2.fromScale(0.348, 0.425),
		Size = UDim2.fromScale(0.69, 0.83),
		ZIndex = 6
	}, "Well", false)
	v.Previous = UI.Button.new({
		Parent = p.Body,
		Text = "<",
		Tone = "Blue",
		Position = UDim2.fromScale(0.055, 0.056),
		Size = UDim2.fromScale(0.072, 0.067),
		UseAspectRatio = false,
		ZIndex = 16,
		GamepadKeyCode = Enum.KeyCode.ButtonL1,
		OnActivated = function()
			data.Page(-1)
		end
	})
	v.Rarity = Style.label({
		Parent = p.Body,
		Text = page.Rarity,
		Position = UDim2.fromScale(0.125, 0.02),
		Size = UDim2.fromScale(0.44, 0.074),
		ZIndex = 16
	})
	v.Next = UI.Button.new({
		Parent = p.Body,
		Text = ">",
		Tone = "Blue",
		Position = UDim2.fromScale(0.64, 0.056),
		Size = UDim2.fromScale(0.072, 0.067),
		UseAspectRatio = false,
		ZIndex = 16,
		GamepadKeyCode = Enum.KeyCode.ButtonR1,
		OnActivated = function()
			data.Page(1)
		end
	})
	Style.button(v.Previous, "Blue")
	Style.button(v.Next, "Blue")
	local scroll, cards = Grid.create(p.Body, page.Species, data.Select)
	v.Scroll = scroll
	v.Cards = cards
	local panel = Style.panel({
		Parent = p.Body,
		Name = "TotalDiscovered",
		Position = UDim2.fromScale(0.233, 0.921),
		Size = UDim2.fromScale(0.455, 0.106),
		ZIndex = 13
	}, "Well", false)
	panel.Content.ClipsDescendants = true
	local frame2 = Instance.new("Frame")
	local color = Color3.fromRGB(55, 220, 64)
	frame2.Name = "Progress"
	frame2.BorderSizePixel = 0
	frame2.BackgroundColor3 = color
	local udim3 = UDim2.fromScale(0, 1)
	local content = panel.Content
	frame2.Size = udim3
	frame2.ZIndex = 17
	frame2.Parent = content
	frame2.BackgroundColor3 = Color3.new(1, 1, 1)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Color = Style.gradient("Blue")
	uiGradient.Rotation = 90
	uiGradient.Parent = frame2
	v.Fill = frame2
	v.Progress = Style.label({
		Parent = panel.Content,
		Position = UDim2.fromScale(0.025, 0.15),
		Size = UDim2.fromScale(0.95, 0.7),
		ZIndex = 18
	})
	v.All = UI.Button.new({
		Parent = p.Body,
		Text = "CLAIM ALL (0)",
		Tone = "Blue",
		Position = UDim2.fromScale(0.581, 0.921),
		Size = UDim2.fromScale(0.22, 0.106),
		UseAspectRatio = false,
		ZIndex = 20,
		GamepadKeyCode = Enum.KeyCode.ButtonY,
		OnActivated = data.All
	})
	Style.button(v.All, "Blue")
	v.Message = Style.label({
		Parent = p.Body,
		Name = "Status",
		Text = "",
		Position = UDim2.fromScale(0.01, 0.818),
		Size = UDim2.fromScale(0.68, 0.046),
		ZIndex = 30
	})
	local message = v.Message
	local message2 = v.Message
	message.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
	message2.BackgroundTransparency = 0.12
	v.Message.Visible = false
	v.Details = Card.details(p.Body, data.Claim)
	return v
end

function View:refresh(data, p, p2, value)
	for _, card in self.Cards do
		Card.refresh(card, data, p)
	end

	Card.refreshDetails(self.Details, p, data, p2)
	local discovered = data.Discovered or 0
	local total = data.Total or 243
	self.Progress.Text = string.format("Unlocked: %d/%d", discovered, total)
	local count = 0

	for _, v in self.Page.Species do
		if data.Unlocked and data.Unlocked[v] then
			count += 1
		end
	end

	self.Rarity.Text = string.format("%s  %d/%d", self.Page.Rarity, count, #self.Page.Species)

	if self.Tween then
		self.Tween:Cancel()
	end

	self.Tween = TweenService:Create(self.Fill, TweenInfo.new(0.35, Enum.EasingStyle.Quad), {
		Size = UDim2.fromScale(discovered / math.max(1, total), 1)
	})
	self.Tween:Play()
	self.All:SetText(string.format("CLAIM ALL (%d)", data.Available or 0))
	self.All:SetEnabled(not p2 and (data.Available or 0) > 0)
	self.Message.Text = value or ""
	local message = self.Message
	message.Visible = value ~= nil and value ~= ""
end

return View