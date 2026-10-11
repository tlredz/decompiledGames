local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local AnimalCatalog = require(Shared.AnimalCatalog)
local AnimalVariants = require(Shared.AnimalVariants)
local AnimalRarities = require(Shared.AnimalRarities)
local FormatNumber = require(Shared.FormatNumber)
local Style = require(script.Parent.Parent.UI.SidePanels.Style)
local AnimalPortrait = require(script.Parent.Parent.UI.AnimalPortrait)
local PortraitQueue = require(script.Parent.Parent.UI.PortraitQueue)
return {
	new = function(parent, p, callback)
		local panel = Style.panel({ Parent = parent, Name = p.Id, ZIndex = 20 }, "Row")
		local label = Style.label({
			Parent = panel.Content,
			Position = UDim2.fromScale(0.285, 0.08),
			Size = UDim2.fromScale(0.345, 0.45),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 25
		})
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = 90
		uiGradient.Parent = label
		local label2 = Style.label({
			Parent = panel.Content,
			Position = UDim2.fromScale(0.285, 0.56),
			Size = UDim2.fromScale(0.345, 0.3),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 25
		})
		local frame = Style.frame(
			panel.Content,
			"PetPortrait",
			UDim2.fromScale(0.015, 0.025),
			UDim2.fromScale(0.25, 0.95),
			24
		)
		local v = nil
		local v2 = nil
		local button = Style.button({
			Parent = panel.Content,
			Name = "Toggle",
			Text = p.Equipped and "Unequip" or "Equip",
			Tone = p.Equipped and "Red" or "Green",
			Position = UDim2.fromScale(0.82, 0.5),
			Size = UDim2.fromScale(0.32, 0.63),
			UseAspectRatio = false,
			ZIndex = 28,
			OnActivated = function()
				callback("Toggle", v.Id)
			end
		}, p.Equipped and "Red" or "Green")
		button.Root:SetAttribute("CollectionId", p.Id)
		local v3 = { Toggle = button, Primary = button.Root }

		function v3:Update(data)
			if not v or v.Species ~= data.Species or v.Variant ~= data.Variant then
				local v4 = AnimalCatalog[data.Species]
				label.Text = AnimalVariants.displayName(v4.DisplayName, data.Variant)
				local color = AnimalRarities.Colors[v4.Rarity]
				uiGradient.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.5), color)

				if v2 then
					v2:Destroy()
				end

				v2 = AnimalPortrait.mount(frame, data.Species, true, data.Variant, nil, PortraitQueue.add)
			end

			if not v or v.Income ~= data.Income then
				label2.Text = "($" .. FormatNumber(data.Income) .. "/s)"
			end

			if not v or v.Equipped ~= data.Equipped then
				button:SetText(data.Equipped and "Unequip" or "Equip")
				Style.setButtonPalette(button, data.Equipped and "Red" or "Green")
			end

			v = data
		end

		v3:Update(p)
		return v3
	end
}