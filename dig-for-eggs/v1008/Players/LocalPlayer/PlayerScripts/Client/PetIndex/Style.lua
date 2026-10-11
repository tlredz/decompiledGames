local UI = require(script.Parent.Parent.UI)
local Style = {}
local fromRGB = Color3.fromRGB
local v = {
	Common = { fromRGB(154, 154, 157), fromRGB(87, 87, 92) },
	Uncommon = { fromRGB(102, 255, 107), fromRGB(21, 203, 51) },
	Rare = { fromRGB(44, 125, 255), fromRGB(0, 53, 219) },
	Epic = { fromRGB(248, 95, 255), fromRGB(170, 16, 223) },
	Legendary = { fromRGB(255, 241, 74), fromRGB(237, 177, 0) },
	Mythic = { fromRGB(255, 105, 101), fromRGB(204, 24, 51) },
	Cosmic = { fromRGB(99, 255, 244), fromRGB(0, 132, 196) },
	Secret = { fromRGB(96, 86, 130), fromRGB(24, 20, 43) },
	Eternal = { fromRGB(255, 133, 228), fromRGB(170, 33, 144) },
	Divine = { fromRGB(255, 246, 179), fromRGB(215, 172, 59) },
	Godly = { fromRGB(226, 251, 255), fromRGB(96, 186, 240) },
	Transcendent = { fromRGB(255, 210, 246), fromRGB(190, 80, 205) },
	Zero = { fromRGB(65, 68, 79), fromRGB(7, 7, 11) },
	Astronomical = { fromRGB(173, 204, 255), fromRGB(53, 40, 139) },
	Dark = { fromRGB(39, 39, 48), fromRGB(22, 22, 29) },
	Well = { fromRGB(20, 20, 27), fromRGB(13, 13, 19) },
	Gold = { fromRGB(255, 241, 74), fromRGB(237, 177, 0) },
	Blue = { fromRGB(91, 223, 255), fromRGB(25, 153, 230) },
	Green = { fromRGB(73, 240, 83), fromRGB(17, 164, 49) },
	Reward = { fromRGB(21, 33, 29), fromRGB(17, 67, 32) },
	Neutral = { fromRGB(215, 215, 217), fromRGB(135, 135, 141) },
	Hero = { fromRGB(147, 147, 151), fromRGB(28, 28, 32) }
}

function Style.gradient(p)
	local v2 = v[p] or v.Common
	return ColorSequence.new(v2[1], v2[2])
end

function Style:label()
	self.StrokeColor = Color3.new(0, 0, 0)
	self.StrokeThickness = 0.065
	return UI.Panel.label(self)
end

function Style.surface(data, p, p2)
	data.Gradient.Color = Style.gradient(p)
	local outline = data.Outline
	local outline2 = data.Outline
	outline.Color = fromRGB(5, 5, 9)
	outline2.Thickness = 0.015
	data.Outline.LineJoinMode = Enum.LineJoinMode.Miter
	data.Highlight.Visible = false
	data.Stud.Visible = p2 ~= false
	local stud = data.Stud
	local stud2 = data.Stud
	stud.Image = UI.Theme.Assets.CardStud
	stud2.ImageTransparency = 0.78
	local stud3 = data.Stud
	local stud4 = data.Stud
	local tile = Enum.ScaleType.Tile
	local udim = UDim2.fromScale(1, 1)
	stud3.ScaleType = tile
	stud4.TileSize = udim

	for _, v2 in {
		"Corner",
		"StudCorner",
		"HighlightCorner",
		"ShadowCorner",
		"StateOverlayCorner",
		"FocusCorner"
	} do
		if data[v2] then
			data[v2].CornerRadius = UDim.new(0.012, 0)
		end
	end
end

function Style:panel(p, p2)
	self.ContentPadding = self.ContentPadding or 0
	self.CornerRadius = 0.012
	local v2 = UI.Panel.create(self)
	Style.surface(v2, p, p2)
	return v2
end

function Style:button(p, p2)
	local refs = self._refs
	Style.surface(refs, p, p2)
	local shadow = refs.Shadow
	local closeMask = refs.CloseMask
	shadow.Visible = false
	closeMask.Visible = false
	refs.StudBaseTransparency = 0.78
	refs.LabelStroke.Color = Color3.new(0, 0, 0)
	local focusStroke = refs.FocusStroke
	local focusStroke2 = refs.FocusStroke
	local color = Color3.new(1, 1, 1)
	local miter = Enum.LineJoinMode.Miter
	focusStroke.Color = color
	focusStroke2.LineJoinMode = miter
	refs.FocusRing.Size = UDim2.fromScale(1, 1)
	return refs
end

function Style.frame(parent, name, p, p2, p3, p4, value)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	local udim = UDim2.fromScale(p, p2)
	local udim2 = UDim2.fromScale(p3, p4)
	frame.Position = udim
	frame.Size = udim2
	frame.ZIndex = value or 20
	frame.Parent = parent
	return frame
end

return Style