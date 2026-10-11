local UI = require(script.Parent.Parent.UI)
local GuideTargets = require(script.Parent.Parent.UI.GuideTargets)
local WindowStyle = require(script.Parent.Parent.UI.Menu.WindowStyle)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local FormatNumber = require(ReplicatedStorage2.Shared.FormatNumber)
local SellLootView = {
	Geometry = { Size = UDim2.new(0.48, 100, 0.38, 75), AspectRatio = 1.55 }
}
local v = {
	Green = ColorSequence.new(Color3.fromRGB(41, 161, 103), Color3.fromRGB(24, 87, 67)),
	Gold = ColorSequence.new(Color3.fromRGB(201, 143, 53), Color3.fromRGB(105, 64, 31)),
	Purple = ColorSequence.new(Color3.fromRGB(151, 91, 197), Color3.fromRGB(79, 47, 111))
}

function SellLootView.render(object, data)
	object:Show("Sell", ProgressionConfig.CashIcon, "Green", SellLootView.Geometry)
	WindowStyle.apply(object, "Sell", "Green")
	object.Gui:SetAttribute("HideToolbar", false)
	local frame = Instance.new("Frame")
	local udim = UDim2.fromScale(1, 1)
	local body = object.Body
	frame.Name = "Loot"
	frame.BackgroundTransparency = 1
	frame.Size = udim
	frame.Parent = body
	frame.BorderSizePixel = 0

	local function card(p, name, text, p2, text2, tone, enabled, text3)
		local v2 = 0.17166666666666663 + (p - 1) * (197 / 600)
		local v3 = UI.Panel.create({
			Parent = frame,
			Name = name,
			Tone = "Neutral",
			Size = UDim2.fromScale(0.98, 0.3033333333333333),
			Position = UDim2.fromScale(0.5, v2),
			CornerRadius = 0.015,
			ContentPadding = 0.035,
			StudTransparency = 0.76,
			ZIndex = 10
		})
		local gradient = v3.Gradient
		local gradient2 = v3.Gradient
		gradient.Color = v[tone]
		gradient2.Rotation = 0
		local outline = v3.Outline
		local outline2 = v3.Outline
		outline.Color = Color3.new(0, 0, 0)
		outline2.Thickness = 0.02
		v3.Highlight.Visible = false
		UI.Panel.label({
			Parent = v3.Content,
			Text = text,
			Position = UDim2.fromScale(0.025, 0.08),
			Size = UDim2.fromScale(0.485, 0.23),
			TextXAlignment = Enum.TextXAlignment.Left,
			StrokeColor = Color3.new(0, 0, 0),
			ZIndex = 14
		})
		UI.Panel.label({
			Parent = v3.Content,
			Text = `+${FormatNumber(p2)}`,
			Position = UDim2.fromScale(0.025, 0.34),
			Size = UDim2.fromScale(0.485, text3 and 0.36 or 0.49),
			TextColor = Color3.fromRGB(80, 255, 27),
			StrokeColor = Color3.new(0, 0, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 14
		})

		if text3 then
			UI.Panel.label({
				Parent = v3.Content,
				Name = name .. "Hint",
				Text = text3,
				Position = UDim2.fromScale(0.025, 0.76),
				Size = UDim2.fromScale(0.485, 0.18),
				TextXAlignment = Enum.TextXAlignment.Left,
				StrokeColor = Color3.new(0, 0, 0),
				ZIndex = 14
			})
		end

		local button = UI.Button.new({
			Parent = v3.Content,
			Name = name,
			Text = text2,
			Tone = tone,
			Enabled = enabled,
			Size = UDim2.fromScale(0.44, 0.72),
			Position = UDim2.fromScale(0.755, 0.5),
			UseAspectRatio = false,
			ZIndex = 15,
			GamepadKeyCode = Enum.KeyCode.ButtonA
		})
		UI.HudButtons.applyBorderStyle(button)
		return button
	end

	local spareEggs = data.SpareEggs or { Count = 0, Value = 0 }
	local storedPets = data.StoredPets or { Count = 0, Value = 0 }
	local loot = card(1, "SellAll", "TREASURE", data.Total or 0, "SELL TREASURE", "Green", (data.Total or 0) > 0)
	local pets = card(
		2,
		"SellStoredPets",
		`{FormatNumber(storedPets.Count)} STORED PETS`,
		storedPets.Value,
		"SELL PETS",
		"Purple",
		storedPets.Count > 0,
		"Keeps placed pets"
	)
	local eggs = card(
		3,
		"SellSpareEggs",
		`{FormatNumber(spareEggs.Count)} EGGS`,
		spareEggs.Value,
		"SELL EGGS",
		"Gold",
		spareEggs.Count > 0
	)
	GuideTargets.register("SellAll", loot)
	local root

	if (data.Total or 0) > 0 then
		root = loot.Root
	elseif storedPets.Count > 0 then
		root = pets.Root
	else
		root = eggs.Root
	end

	object:Select(root)
	return { Page = frame, Loot = loot, Eggs = eggs, Pets = pets }
end

return SellLootView