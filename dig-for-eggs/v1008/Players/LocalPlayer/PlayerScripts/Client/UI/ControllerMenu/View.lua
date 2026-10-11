local Button = require(script.Parent.Parent.Button)
local Panel = require(script.Parent.Parent.Panel)
local HudIcons = require(script.Parent.Parent.HudIcons)
local HudButtons = require(script.Parent.Parent.HudButtons)
local WindowStyle = require(script.Parent.Parent.Menu.WindowStyle)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local View = { Geometry = WindowStyle.Geometry }
local v = {
	Plot = "PLOT",
	Sell = "SELL",
	DigSite = "DIG SITE",
	Surface = "SURFACE",
	Shop = "SHOP",
	Index = "INDEX",
	Eggs = "EGGS",
	Pets = "PETS"
}
local v2 = {
	Plot = "Gold",
	Sell = "Green",
	DigSite = "Blue",
	Surface = "Purple",
	Shop = "Green",
	Index = "Blue",
	Eggs = "Red",
	Pets = "Gold"
}
v.StarterPack = "STARTER PACK"
v2.StarterPack = "Gold"
v.PowerMultiplier = "DIG POWER"
v2.PowerMultiplier = "Blue"
v.Rebirth = "REBIRTH"
v2.Rebirth = "Purple"

function View.create(p, callback, callback2, callback3)
	WindowStyle.apply(p, "Quick Menu", "Blue")
	local v3 = callback("PowerMultiplier")
	local v4 = {
		{ "Plot", "Sell", "Travel" },
		{ "Shop", "Index", "StarterPack" },
		v3 and v3.Root.Visible and { "Eggs", "Pets", "PowerMultiplier" } or { "Eggs", "Pets" }
	}
	local v5 = callback("Rebirth")

	if v5 and v5.Root.Visible then
		table.insert(v4[3], "Rebirth")
	end

	Panel.label({
		Parent = p.Body,
		Name = "TravelHeading",
		Text = "TRAVEL",
		Position = UDim2.fromScale(0.025, 0),
		Size = UDim2.fromScale(0.95, 0.065),
		ZIndex = 10
	})
	Panel.label({
		Parent = p.Body,
		Name = "MenusHeading",
		Text = "MENUS",
		Position = UDim2.fromScale(0.025, 0.31),
		Size = UDim2.fromScale(0.95, 0.065),
		ZIndex = 10
	})
	local result = {}
	local nextSelectionDown = nil
	local v6 = {}

	for k, v7 in v4 do
		local v8 = ({ 0.18, 0.48, 0.72 })[k]
		local v9 = (0.96 - (#v7 - 1) * 0.03) / #v7

		for k2, name in v7 do
			local v10, v11 = callback(name)
			local v12 = 0.5 + (k2 - (#v7 + 1) / 2) * (v9 + 0.03)
			local enabled = callback2(v10)
			local v13 = v10 and v10.Root:GetAttribute("DigFrenzyDestination") == true
			local v14 = name == "PowerMultiplier"
			local v15

			if name == "StarterPack" then
				v15 = v10
			else
				v15 = false
			end

			local new = Button.new
			local v16 = {
				Parent = p.Body,
				Name = name,
				Text = 0,
				Icon = 0,
				GamepadKeyCode = 0,
				Tone = 0,
				Position = 0,
				Size = 0,
				UseAspectRatio = false,
				GroupIconWithText = true,
				Enabled = 0,
				ZIndex = 12,
				OnActivated = 0
			}
			local offerText

			if v13 then
				offerText = "GO TO DIG SITE"
			elseif v14 or v15 then
				offerText = v10.Root:GetAttribute("OfferText") or v[name]
			else
				offerText = v[v11]
			end

			v16.Text = offerText
			local powerIcon

			if v14 then
				powerIcon = ProgressionConfig.PowerIcon
			elseif v15 then
				powerIcon = v10.Root:GetAttribute("OfferIcon") or HudIcons[v11]
			else
				powerIcon = HudIcons[v11]
			end

			v16.Icon = powerIcon
			local gamepadKeyCode

			if v14 then
				gamepadKeyCode = Enum.KeyCode.ButtonA
			end

			v16.GamepadKeyCode = gamepadKeyCode
			v16.Tone = v13 and "Gold" or v2[v11]
			v16.Position = UDim2.fromScale(v12, v8)
			v16.Size = UDim2.fromScale(v9, 0.19)
			v16.Enabled = enabled
			local v17 = name

			function v16.OnActivated()
				callback3(v17)
			end

			local v18 = new(v16)
			HudButtons.applyBorderStyle(v18)
			result[name] = v18

			if not enabled then
				continue
			end

			nextSelectionDown = nextSelectionDown or v18.Root
			table.insert(v6, { Root = v18.Root, X = v12, Y = v8 })
		end
	end

	for _, v7 in v6 do
		for k, v8 in {
			NextSelectionLeft = { -1, 0 },
			NextSelectionRight = { 1, 0 },
			NextSelectionUp = { 0, -1 },
			NextSelectionDown = { 0, 1 }
		} do
			local root = v7.Root
			local v9 = 1e999

			for _, v10 in v6 do
				local v11 = v10.X - v7.X
				local v12 = v10.Y - v7.Y
				local v13 = v11 * v8[1] + v12 * v8[2]
				local v14 = v13 + math.abs(v11 * v8[2] - v12 * v8[1]) * 3

				if not (v13 > 0.001 and v14 < v9) then
					continue
				end

				root = v10.Root
				v9 = v14
			end

			v7.Root[k] = root
		end
	end

	p.Close.Root.NextSelectionDown = nextSelectionDown
	return result, nextSelectionDown
end

return View