local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TrainingUpgradeConfig = require(ReplicatedStorage.Shared.TrainingUpgradeConfig)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local FormatNumber = require(ReplicatedStorage.Shared.FormatNumber)
local UI = require(script.Parent.Parent:WaitForChild("UI"))
local Owner = require(script.Parent.Owner)
local ProductPrices = require(script.Parent.Parent.ProductPrices)
local View = {}
local color = Color3.fromRGB(85, 255, 34)

local function priceButton(content, name, udim, udim2, tone, icon, text) -- 2 equivalent calls inferred from this helper
	return UI.Button.new({
		Parent = content,
		Name = name,
		Variant = "Primary",
		Tone = tone,
		Icon = icon,
		Text = text,
		AnchorPoint = Vector2.zero,
		Position = udim,
		Size = udim2,
		UseAspectRatio = false
	})
end

function View.create(adornee, parent, definition)
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Name = definition.Config.SignTag
	surfaceGui.Adornee = adornee
	surfaceGui.Face = Enum.NormalId.Front
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surfaceGui.PixelsPerStud = 80
	surfaceGui.LightInfluence = 0
	surfaceGui.MaxDistance = TrainingUpgradeConfig.SignViewDistance
	surfaceGui.AlwaysOnTop = false
	surfaceGui.Active = false
	surfaceGui.ResetOnSpawn = false
	surfaceGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	surfaceGui.Parent = parent
	local tone = definition.Tone or "Brown"
	local board = UI.Panel.create({ Parent = surfaceGui, Name = "Board", Tone = tone })
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = board.Root
	local content = board.Content
	local formatted = `<i>{definition.Title}</i>`

	if definition.Icon then
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Name = "UpgradeIcon"
		imageLabel.BackgroundTransparency = 1
		local udim = UDim2.fromScale(0.02, 0)
		local udim2 = UDim2.fromScale(0.16, 0.26)
		imageLabel.Position = udim
		imageLabel.Size = udim2
		local icon = definition.Icon
		local fit = Enum.ScaleType.Fit
		imageLabel.Image = icon
		imageLabel.ScaleType = fit
		imageLabel.ZIndex = content.ZIndex + 1
		imageLabel.Parent = content
	end

	local label = UI.Panel.label({
		Parent = content,
		Name = "Title",
		Tone = tone,
		RichText = true,
		Text = formatted,
		Position = UDim2.fromScale(definition.Icon and 0.2 or 0.03, 0),
		Size = UDim2.fromScale(definition.Icon and 0.77 or 0.94, 0.26)
	})
	local label2 = UI.Panel.label({
		Parent = content,
		Name = "Level",
		Tone = tone,
		RichText = true,
		TextColor = color,
		Position = UDim2.fromScale(0, 0.28),
		Size = UDim2.fromScale(1, 0.24)
	})
	local cash = priceButton( -- inferred equivalent call
		content,
		"BuyWithCash",
		UDim2.fromScale(0.01, 0.6),
		UDim2.fromScale(0.57, 0.36),
		"Green",
		ProgressionConfig.CashIcon,
		"..."
	)
	local robux = priceButton( -- inferred equivalent call
		content,
		"BuyWithRobux",
		UDim2.fromScale(0.62, 0.6),
		UDim2.fromScale(0.37, 0.36),
		"Purple",
		TrainingUpgradeConfig.RobuxIcon,
		"—"
	)
	local uiScale2 = Instance.new("UIScale")
	uiScale2.Name = "UpgradeRobuxIconScale"
	uiScale2.Scale = 1.3
	uiScale2.Parent = robux._refs.Icon

	if not definition.Product then
		cash.Root.Size = UDim2.fromScale(0.98, 0.36)
	end

	return {
		Definition = definition,
		DefaultTitle = formatted,
		Gui = surfaceGui,
		Board = board,
		Content = content,
		Scale = uiScale,
		Title = label,
		Level = label2,
		Cash = cash,
		Robux = robux,
		CashTone = "Green",
		GlyphsShown = false
	}
end

function View:refresh(instance)
	local definition = self.Definition
	local owner = self.Owner
	local active = owner == instance
	self.Gui.Active = active
	self.Cash:SetVisible(active)
	self.Robux:SetVisible(active and definition.Product ~= nil)
	self.Level.Position = UDim2.fromScale(0, active and 0.28 or 0.4)
	self.Level.Size = UDim2.fromScale(1, active and 0.24 or 0.36)
	local level = definition.Config.level(owner and owner:GetAttribute(definition.LevelAttribute))
	self.CurrentLevel = level

	if active then
		local offer = definition.offer(instance, level)
		local currenciesReady = instance:GetAttribute("CurrenciesReady") == true
		local v = definition.Product and ProductPrices.get(definition.Product)
		self.Robux:SetText(not offer and "MAX" or not v and "—" or tostring(v))
		local robux = self.Robux
		local v2

		if currenciesReady then
			if offer == nil or definition.Product == nil then
				v2 = false
			else
				v2 = definition.Product.ProductId > 0
			end
		else
			v2 = currenciesReady
		end

		robux:SetEnabled(v2)
		self.Cash:SetEnabled(currenciesReady and offer ~= nil)
		local level2 = self.Level
		local text

		if definition.levelText then
			text = definition.levelText(level, offer)
		elseif definition.Config.capacity then
			text = string.format(
				"<i>%d pets%s</i>",
				definition.Config.capacity(level),
				not offer and " (MAX)" or " > " .. tostring(offer.Capacity) .. " pets"
			)
		elseif definition.Config.gain then
			local v3

			if definition.gain then
				v3 = definition.gain(instance, level)
			else
				v3 = definition.Config.gain(level)
			end

			text = string.format(
				"<i>+%s%s Power</i>",
				FormatNumber(v3),
				not offer and " (MAX)" or " > +" .. FormatNumber(offer.Gain)
			)
		else
			text = not offer and "<i>MAX LEVEL</i>" or `<i>Level {level} &gt; Level {offer.Level}</i>`
		end

		level2.Text = text
		self.Cash:SetText(not currenciesReady and "..." or not offer and "MAX" or `${FormatNumber(offer.CashCost)}`)
		local cashTone = currenciesReady
			and offer
			and (instance:GetAttribute("Cash") or 0) >= offer.CashCost
			and "Green"
			or "Red"

		if self.CashTone ~= cashTone then
			self.CashTone = cashTone
			self.Cash:SetTone(cashTone)
		end
	else
		self.Cash:SetEnabled(false)
		self.Robux:SetEnabled(false)
		View.glyphs(self, false)
		self.Level.Text = not owner and "<i>Unclaimed</i>"
			or owner:GetAttribute("CurrenciesReady") ~= true and "<i>Loading...</i>"
			or `<i>Level {level}</i>`
	end
end

function View.canBuy(p, p2)
	return p.Owner == p2 and Owner.get(p.Gui.Adornee) == p2
end

function View:glyphs(glyphsShown)
	if self.GlyphsShown == glyphsShown then
		return
	end

	self.GlyphsShown = glyphsShown
	local cash = self.Cash
	local gamepadKeyCode

	if glyphsShown then
		gamepadKeyCode = Enum.KeyCode.ButtonX
	end

	cash:SetInputHint({ GamepadKeyCode = gamepadKeyCode })
	local robux = self.Robux
	local gamepadKeyCode2

	if glyphsShown and self.Definition.Product then
		gamepadKeyCode2 = Enum.KeyCode.ButtonY
	end

	robux:SetInputHint({ GamepadKeyCode = gamepadKeyCode2 })
end

function View.destroy(data)
	if data.DisconnectOwner then
		data.DisconnectOwner()
	end

	data.Cash:Destroy()
	data.Robux:Destroy()
	data.Gui:Destroy()
end

return View