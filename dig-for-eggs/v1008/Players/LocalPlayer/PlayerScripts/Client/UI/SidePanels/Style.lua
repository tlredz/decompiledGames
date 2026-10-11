local Panel = require(script.Parent.Parent.Panel)
local Button = require(script.Parent.Parent.Button)
local Theme = require(script.Parent.Parent.Theme)
local HudButtons = require(script.Parent.Parent.HudButtons)
local fromRGB = Color3.fromRGB
local v = {
	Header = { fromRGB(247, 222, 182), fromRGB(194, 162, 118) },
	Dark = { fromRGB(52, 53, 66), fromRGB(32, 33, 43) },
	Row = { fromRGB(38, 39, 49), fromRGB(24, 25, 32) },
	Red = { fromRGB(255, 91, 100), fromRGB(233, 24, 39) },
	Orange = { fromRGB(255, 188, 86), fromRGB(245, 112, 28) },
	Green = { fromRGB(142, 255, 37), fromRGB(40, 220, 9) },
	Gold = { fromRGB(255, 248, 103), fromRGB(255, 191, 26) },
	Purple = { fromRGB(210, 91, 255), fromRGB(105, 38, 214) }
}

local function surface(data, p, thickness)
	local v2 = v[p] or v.Dark
	data.Gradient.Color = ColorSequence.new(v2[1], v2[2])
	local outline = data.Outline
	local outline2 = data.Outline
	outline.Color = fromRGB(8, 8, 12)
	outline2.Thickness = thickness
	data.Outline.LineJoinMode = Enum.LineJoinMode.Miter
	data.Highlight.Visible = false
	local stud = data.Stud
	local stud2 = data.Stud
	stud.Image = Theme.Assets.CardStud
	stud2.ImageTransparency = 0.84
	local stud3 = data.Stud
	local stud4 = data.Stud
	local tile = Enum.ScaleType.Tile
	local udim = UDim2.fromScale(0.25, 0.25)
	stud3.ScaleType = tile
	stud4.TileSize = udim

	for _, v3 in {
		"Corner",
		"StudCorner",
		"HighlightCorner",
		"ShadowCorner",
		"StateOverlayCorner",
		"FocusCorner"
	} do
		if data[v3] then
			data[v3].CornerRadius = UDim.new(0.025, 0)
		end
	end
end

local Style = {}

function Style:panel(p)
	self.ContentPadding = self.ContentPadding or 0
	local v2 = Panel.create(self)
	surface(v2, p, 0.012)
	return v2
end

function Style.button(p, p2)
	local v2 = Button.new(p)
	surface(v2._refs, p2, 0.035)
	local v3 = p.Variant == "Icon"
	v2._refs.StudBaseTransparency = 0.84
	v2._refs.Stud.ImageTransparency = v2._refs.StudBaseTransparency

	if v3 then
		HudButtons.applyStyle(v2)
	end

	v2._refs.LabelStroke.Color = Color3.new(0, 0, 0)
	v2._refs.Shadow.Visible = false
	return v2
end

function Style:setButtonPalette(p)
	local v2 = v[p] or v.Dark
	self._refs.Gradient.Color = ColorSequence.new(v2[1], v2[2])
end

function Style:label()
	self.StrokeColor = Color3.new(0, 0, 0)
	self.StrokeThickness = 0.065
	self.TextColor = self.TextColor or Color3.new(1, 1, 1)
	return Panel.label(self)
end

function Style.frame(parent, name, position, size, value)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Position = position
	frame.Size = size
	frame.ZIndex = value or 15
	frame.Parent = parent
	return frame
end

return Style