local InlineContent = {}

function InlineContent.create(parent, instance)
	local clone = instance:Clone()
	clone.Name = "ContentMeasure"
	clone.TextTransparency = 1

	for _, uiStroke in clone:GetChildren() do
		if uiStroke:IsA("UIStroke") then
			uiStroke:Destroy()
		end
	end

	clone.Parent = parent
	return clone
end

function InlineContent.layout(data, p, p2, p3)
	local absoluteSize = data.Root.AbsoluteSize

	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return
	end

	local v = absoluteSize.Y / absoluteSize.X
	local iconHeight = data.IconHeight or 0.66
	local v2 = math.min(0.2, iconHeight * v)
	local v3 = (data.IconTextGap or 0.14) * v
	local v4 = math.max(0.01, p2 - p - v2 - v3)
	local midpoint = (p + p2 + v2 + v3) / 2
	data.Label.Size = UDim2.fromScale(v4, p3)
	data.Label.Position = UDim2.fromScale(midpoint, 0.5)
	local contentMeasure = data.ContentMeasure
	local size = data.Label.Size
	local text = data.Label.Text
	contentMeasure.Size = size
	contentMeasure.Text = text
	contentMeasure.FontFace = data.Label.FontFace
	local v5 = math.min(contentMeasure.TextBounds.X / absoluteSize.X, v4)
	data.Icon.Size = UDim2.fromScale(v2, iconHeight)
	data.Icon.Position = UDim2.fromScale(midpoint - v5 / 2 - v3 - v2 / 2, 0.5)
end

return InlineContent