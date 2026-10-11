local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local UnfathomableEggConfig = require(Shared.UnfathomableEggConfig)
local AnimalCatalog = require(Shared.AnimalCatalog)
local AnimalRarities = require(Shared.AnimalRarities)
local UI = require(script.Parent.Parent.Parent.UI)
local AnimalPortrait = require(script.Parent.Parent.Parent.UI.AnimalPortrait)
local Style = require(script.Parent.Style)
local View = {}

function View.create(p, callback)
	p.Visible = false
	p.ClipsDescendants = true
	p.ZIndex = 10
	p.BackgroundColor3 = Color3.fromRGB(4, 9, 36)
	p.BackgroundTransparency = 0
	local image_2 = Style.image(
		p,
		"CosmicBackground",
		UnfathomableEggConfig.Background,
		UDim2.fromScale(0.5, 0.5),
		UDim2.fromScale(1, 1),
		11
	)
	image_2.ScaleType = Enum.ScaleType.Crop
	local stroke = Style.stroke(p, Color3.new(1, 1, 1), 0.013)
	local gradient = Style.gradient(stroke, Color3.fromRGB(20, 249, 255), Color3.fromRGB(213, 71, 255))
	local image = Style.image(
		p,
		"EggAura",
		UnfathomableEggConfig.Artwork,
		UDim2.fromScale(0.19, 0.43),
		UDim2.fromScale(0.52, 0.884),
		13
	)
	image.ImageColor3 = Color3.fromRGB(80, 230, 255)
	image.ImageTransparency = 0.7
	local image2 = Style.image(
		p,
		"UnfathomableEgg",
		UnfathomableEggConfig.Artwork,
		UDim2.fromScale(0.19, 0.43),
		UDim2.fromScale(0.442, 0.78),
		15
	)
	local frame = Style.frame(p, "LimitedTimeBadge", UDim2.fromScale(0.025, 0.025), UDim2.fromScale(0.225, 0.09), 26)
	frame.BackgroundColor3 = Color3.fromRGB(250, 47, 100)
	frame.BackgroundTransparency = 0
	Style.stroke(frame, Color3.fromRGB(255, 195, 241), 0.025)
	Style.label(frame, "LimitedTime", "LIMITED TIME", 0.03, 0.04, 0.94, 0.9, nil, 27)
	Style.label(p, "Title", UnfathomableEggConfig.Name, 0.27, 0.015, 0.705, 0.14)
	local outcomes = {}
	local chaseGradient = nil

	for k, outcome in UnfathomableEggConfig.Outcomes do
		local v = AnimalCatalog[outcome.Species]
		local v2 = k == #UnfathomableEggConfig.Outcomes
		local v3 = v2 and 0.805 or 0.018 + (k - 1) * 0.156
		local frame2 = Style.frame(
			p,
			outcome.Species,
			UDim2.fromScale(v3, v2 and 0.34 or 0.41),
			UDim2.fromScale(v2 and 0.175 or 0.145, v2 and 0.405 or 0.335),
			18
		)
		frame2.BackgroundColor3 = Color3.fromRGB(3, 9, 29)
		frame2.BackgroundTransparency = 0.16
		Style.stroke(frame2, AnimalRarities.Colors[v.Rarity], v2 and 0.027 or 0.02)
		local gradient2 = Style.gradient
		local color = Color3.fromRGB(12, 54, 79)
		local v4

		if v2 then
			v4 = Color3.fromRGB(89, 12, 125)
		else
			v4 = Color3.fromRGB(3, 7, 27)
		end

		local v5 = gradient2(frame2, color, v4, 90)

		if v2 then
			chaseGradient = v5
		end

		local frame3 = Style.frame(frame2, "Pet", UDim2.fromScale(0.5, 0.44), UDim2.fromScale(0.98, 0.78), 20)
		frame3.AnchorPoint = Vector2.new(0.5, 0.5)
		Style.label(
			frame2,
			"Rarity",
			string.upper(v.Rarity),
			0.015,
			0.015,
			0.97,
			0.15,
			AnimalRarities.Colors[v.Rarity],
			24
		)
		local label = Style.label
		local odds = outcome.Odds
		local v6

		if v2 then
			v6 = Color3.fromRGB(255, 243, 76)
		end

		label(frame2, "Odds", odds, 0.06, 0.71, 0.88, 0.26, v6, 25)
		table.insert(outcomes, { Portrait = frame3, Outcome = outcome })
	end

	local buttons = {}

	for i = 1, #UnfathomableEggConfig.Products do
		local product = UnfathomableEggConfig.Products[#UnfathomableEggConfig.Products - i + 1]
		local v = (i - 1) * 0.244 + 0.135
		local button = UI.Button.new({
			Parent = p,
			Name = product.Key,
			Text = "...",
			Icon = UI.Theme.Assets.Robux,
			Tone = product.Count == 50 and "Gold" or "Green",
			Position = UDim2.fromScale(v, 0.852),
			Size = UDim2.fromScale(0.225, 0.145),
			UseAspectRatio = false,
			GamepadKeyCode = Enum.KeyCode.ButtonA,
			GroupIconWithText = true,
			IconTextGap = 0.1,
			ZIndex = 28,
			OnActivated = function()
				callback(product.Key)
			end
		})
		UI.HudButtons.applyBorderStyle(button)
		Style.label(
			p,
			product.Key .. "Count",
			`{product.Count} {product.Count == 1 and "EGG" or "EGGS"}`,
			v - 0.1125,
			0.929,
			0.225,
			0.062,
			nil,
			29
		)
		table.insert(buttons, { Root = button.Root, Button = button, Item = product })
	end

	return {
		Root = p,
		Egg = image2,
		Glow = image,
		BorderGradient = gradient,
		ChaseGradient = chaseGradient,
		Outcomes = outcomes,
		Buttons = buttons
	}
end

function View.mountPets(state)
	if state.Mounted then
		return
	end

	state.Mounted = true

	for _, outcome in state.Outcomes do
		AnimalPortrait.mount(outcome.Portrait, outcome.Outcome.Species, true, "Default")
	end
end

return View