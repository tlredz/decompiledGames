local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local AnimalRarities = require(Shared.AnimalRarities)
local FormatNumber = require(Shared.FormatNumber)
local WorldLabel = require(script.Parent.Parent.UI.WorldLabel)
local VariantStyle = require(script.Parent.VariantStyle)
local Nameplate = {}

function Nameplate.updateIncome(p, instance, p2, p3)
	local income = p.Income
	local text

	if p3 and p3 > 1 then
		text = "$" .. FormatNumber(p2 * p3) .. "/s · 5x RATE"
	else
		text = "$" .. FormatNumber(p2) .. "/s" .. VariantStyle.bonus(instance:GetAttribute("Variant") or "Default")
	end

	income.Text = text
end

function Nameplate.create(instance, data)
	local variant = instance:GetAttribute("Variant") or "Default"
	local primaryPart = instance.PrimaryPart
	local _, v = instance:GetBoundingBox()
	local v2 = math.clamp(v.Y / 12, 1, 1.75)
	local v3 = WorldLabel.create({
		Name = "AnimalInfo",
		Adornee = primaryPart,
		Parent = instance,
		Offset = WorldLabel.topOffset(instance, primaryPart, v2 * 1.35),
		Lines = {
			{ Name = "AnimalName", Text = data.DisplayName },
			{
				Name = "Rarity",
				Text = data.Rarity,
				Color = AnimalRarities.Colors[data.Rarity],
				Height = 0.8,
				Width = 0.8
			},
			{
				Name = "Income",
				Text = "$" .. FormatNumber(data.IncomePerSecond) .. "/s" .. VariantStyle.bonus(variant),
				Color = WorldLabel.CashColor,
				Width = 0.9
			}
		}
	})
	v3.AlwaysOnTop = false
	v3.Size = UDim2.fromScale(v3.Size.X.Scale * v2, v3.Size.Y.Scale * v2)
	VariantStyle.apply(v3.AnimalName, variant)
	return v3
end

return Nameplate