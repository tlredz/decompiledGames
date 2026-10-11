local Players = game:GetService("Players")
local ControllerMenu = require(script.Parent.Parent.ControllerMenu)
local Style = require(script.Parent.Style)
local HudIcons = require(script.Parent.Parent.HudIcons)
local HudButtons = require(script.Parent.Parent.HudButtons)
local NotificationBadge = require(script.Parent.Parent.NotificationBadge)
local v = nil
local v2 = {}
local Dock = {
	setDrawerVisible = function(p, p2)
		v2[p] = p2 and true or nil

		if v then
			v.Visible = next(v2) == nil
		end
	end
}

local function getContainer()
	if v then
		return v
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "CollectionButtons"
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = 12
	local sibling = Enum.ZIndexBehavior.Sibling
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	screenGui.ZIndexBehavior = sibling
	screenGui.Parent = playerGui
	v = Style.frame(
		screenGui,
		"RightButtons",
		UDim2.new(0.99, -6, 0.5, 0),
		HudButtons.size(UDim2.new(0.03, 26, 0.16, 26)),
		10
	)
	v.AnchorPoint = Vector2.new(1, 0.5)
	v.Visible = next(v2) == nil
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	local fitWithinMaxSize = Enum.AspectType.FitWithinMaxSize
	local parent = v
	uiAspectRatioConstraint.AspectRatio = 0.46
	uiAspectRatioConstraint.AspectType = fitWithinMaxSize
	uiAspectRatioConstraint.Parent = parent
	return v
end

Dock.badge = NotificationBadge.new
Dock.getContainer = getContainer

function Dock.add(name, onActivated, p)
	local v3 = name == "Eggs"
	local v4 = name == "Rebirth"
	local button = Style.button({
		Parent = getContainer(),
		Name = name,
		Variant = "Icon",
		Text = "",
		Icon = HudIcons[name],
		Position = UDim2.fromScale(0.5, v4 and -0.31 or v3 and 0.23 or 0.77),
		Size = UDim2.fromScale(0.96, 0.44),
		AspectRatio = 1,
		ZIndex = 12,
		Visible = p ~= false,
		OnActivated = onActivated
	}, v4 and "Purple" or v3 and "Red" or "Orange")
	ControllerMenu.register(name, button)
	return button
end

return Dock