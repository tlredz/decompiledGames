local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UnfathomableEggConfig = require(ReplicatedStorage.Shared.UnfathomableEggConfig)
local ProductPrices = require(script.Parent.Parent.ProductPrices)
local View = require(script.View)
local Effects = require(script.Effects)
local Unfathomable = {}

function Unfathomable.create(p, p2, p3, p4)
	local v = View.create(p, p4)
	Unfathomable.refresh(v, {})
	Effects.attach(v, p2, p3)
	return v
end

function Unfathomable.refresh(p, p2)
	local visible

	if p2.UnfathomableAllowed == true then
		visible = Players.LocalPlayer:GetAttribute(UnfathomableEggConfig.AllowedAttribute) == true
	else
		visible = false
	end

	p.Root.Visible = visible

	if visible then
		View.mountPets(p)
	end

	for _, button in p.Buttons do
		local v

		if visible then
			v = ProductPrices.get(button.Item)
		end

		button.Button:SetVisible(visible)
		button.Button:SetEnabled(visible and v ~= nil)
		button.Button:SetText(not v and "..." or tostring(v))
	end
end

return Unfathomable