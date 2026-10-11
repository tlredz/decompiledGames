local GuiService = game:GetService("GuiService")
local Theme = require(script.Parent.Theme)
local HudButtons = {
	OffsetPercent = 20,
	ButtonSize = UDim2.fromScale(1, 5 / 19)
}

function HudButtons.size(p, p2)
	local guiInset, v = GuiService:GetGuiInset()
	local v2 = 1920 - guiInset.X - v.X
	local v3 = 1080 - guiInset.Y - v.Y
	local v4 = p.X.Scale * v2 + p.X.Offset
	local v5 = p.Y.Scale * v3 + p.Y.Offset
	local v6 = (p2 or HudButtons.OffsetPercent) / 100
	return UDim2.new(v4 / v2 * (1 - v6), v4 * v6, v5 / v3 * (1 - v6), v5 * v6)
end

function HudButtons:applyBorderStyle()
	local refs = self._refs
	local outline = refs.Outline
	local outline2 = refs.Outline
	outline.Color = Color3.fromRGB(8, 8, 12)
	outline2.Thickness = 0.035
	refs.Outline.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	refs.Outline.LineJoinMode = Enum.LineJoinMode.Miter
	local highlight = refs.Highlight
	local shadow = refs.Shadow
	highlight.Visible = false
	shadow.Visible = false
	refs.LabelStroke.Color = Color3.new(0, 0, 0)

	for _, v in {
		"Corner",
		"StudCorner",
		"HighlightCorner",
		"ShadowCorner",
		"StateOverlayCorner",
		"FocusCorner"
	} do
		refs[v].CornerRadius = UDim.new(0.025, 0)
	end
end

function HudButtons:applyStyle()
	HudButtons.applyBorderStyle(self)
	local refs = self._refs
	local stud = refs.Stud
	local stud2 = refs.Stud
	local cardStud = Theme.Assets.CardStud
	local tile = Enum.ScaleType.Tile
	stud.Image = cardStud
	stud2.ScaleType = tile
	refs.Stud.TileSize = Theme.Studs.CardTileSize
	refs.StudBaseTransparency = Theme.Button.StudTransparency
	refs.Stud.ImageTransparency = refs.StudBaseTransparency
end

function HudButtons.getContainer(parent)
	local menuControls = parent:FindFirstChild("MenuControls")

	if menuControls then
		return menuControls:WaitForChild("Buttons")
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "MenuControls"
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = 12
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local frame = Instance.new("Frame")
	frame.Name = "Buttons"
	frame.BackgroundTransparency = 1
	local vector = Vector2.new(0, 0.5)
	local udim = UDim2.fromScale(0.015, 0.3275)
	frame.AnchorPoint = vector
	frame.Position = udim
	frame.Size = HudButtons.size(UDim2.fromScale(0.09375, 1))
	frame.Parent = screenGui
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 15 / 19
	uiAspectRatioConstraint.Parent = frame
	local uiListLayout = Instance.new("UIListLayout")
	local vertical = Enum.FillDirection.Vertical
	local layoutOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.FillDirection = vertical
	uiListLayout.SortOrder = layoutOrder
	local center = Enum.HorizontalAlignment.Center
	local center2 = Enum.VerticalAlignment.Center
	uiListLayout.HorizontalAlignment = center
	uiListLayout.VerticalAlignment = center2
	uiListLayout.Padding = UDim.new(2 / 19, 0)
	uiListLayout.Parent = frame
	screenGui.Parent = parent
	return frame
end

return HudButtons