local UI = require(script.Parent.Parent.UI)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ShovelAppearance = require(ReplicatedStorage.Shared.ShovelAppearance)
local Style = require(script.Parent.Parent.PetIndex.Style)
local v = {
	Blue = { Color3.fromRGB(116, 239, 255), Color3.fromRGB(43, 155, 245) },
	Purple = { Color3.fromRGB(235, 171, 255), Color3.fromRGB(176, 100, 242) },
	Gold = { Color3.fromRGB(255, 235, 128), Color3.fromRGB(255, 183, 61) },
	Green = { Color3.fromRGB(172, 255, 136), Color3.fromRGB(63, 208, 121) }
}
local Style_2 = {}

function Style_2.apply(data)
	data.Root.BackgroundColor3 = Color3.fromRGB(33, 33, 42)
	data.Body.Size = UDim2.fromScale(0.975, 0.965)
	data.Close.Root.Position = UDim2.fromScale(0.948357, 0.0725)
end

function Style_2:card()
	self.StudTransparency = 0.85
	local v2 = UI.Panel.create(self)
	local v3 = v[self.Tone]
	v2.Gradient.Color = ColorSequence.new(v3[1], v3[2])
	v2.Outline.Thickness = 0.012
	v2.HighlightStroke.Transparency = 0.25
	return v2
end

function Style_2.caption(parent, text, p, p2, p3, p4)
	return UI.Panel.label({
		Parent = parent,
		Text = text,
		Position = UDim2.fromScale(p, p2),
		Size = UDim2.fromScale(p3, p4),
		TextColor = Color3.new(1, 1, 1),
		StrokeColor = Color3.new(0, 0, 0),
		StrokeThickness = 0.035,
		ZIndex = 20
	})
end

function Style_2.pet(data, p)
	local gradient = Style.gradient(p)
	local color = gradient.Keypoints[1].Value
	data.Gradient.Color = gradient
	data.Outline.Color = color
	data.HighlightStroke.Color = color
end

function Style_2.shovel(p, p2)
	local color = ShovelAppearance.Colors[p2.ShovelId]

	if p2.Tier == 1 then
		p.Gradient.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.2), color)
		return
	end

	local color2

	if p2.ShovelId == "Golden" then
		color2 = Color3.fromRGB(180, 100, 18)
	else
		color2 = Color3.fromRGB(104, 99, 145)
	end

	p.Gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, color:Lerp(Color3.new(1, 1, 1), 0.45)),
		ColorSequenceKeypoint.new(0.35, color),
		ColorSequenceKeypoint.new(0.65, color:Lerp(color2, 0.2)),
		ColorSequenceKeypoint.new(1, color2)
	})
	p.Gradient.Rotation = 35
end

return Style_2