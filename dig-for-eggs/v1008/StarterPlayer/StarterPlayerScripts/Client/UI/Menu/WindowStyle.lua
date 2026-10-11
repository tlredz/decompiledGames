local Theme = require(script.Parent.Parent.Theme)
local WindowStyle = {
	Geometry = { Size = UDim2.new(0.65, 100, 0.45, 91), AspectRatio = 1.73 }
}
local v = {
	Blue = { Color3.fromRGB(105, 235, 255), Color3.fromRGB(18, 171, 229) },
	Green = { Color3.fromRGB(105, 255, 127), Color3.fromRGB(18, 196, 67) },
	Purple = { Color3.fromRGB(218, 156, 255), Color3.fromRGB(133, 57, 219) },
	Gold = { Color3.fromRGB(255, 228, 105), Color3.fromRGB(229, 163, 18) }
}
local object = setmetatable({}, { __mode = "k" })

function WindowStyle.restore(p)
	local v2 = object[p]

	if not v2 then
		return
	end

	for i = #v2, 1, -1 do
		v2[i]()
	end

	object[p] = nil
end

function WindowStyle.apply(data, text, p)
	WindowStyle.restore(data)
	local v2 = {}
	object[data] = v2

	local function set(p2, items)
		local v3 = {}

		for k, item in items do
			v3[k] = p2[k]
			p2[k] = item
		end

		table.insert(v2, function()
			for k, v4 in v3 do
				p2[k] = v4
			end
		end)
	end

	local function decoration(instance) -- 2 equivalent calls inferred from this helper
		table.insert(v2, function()
			instance:Destroy()
		end)
		return instance
	end

	local root = data.Root
	local parent = data.Title.Parent
	set(root, { BackgroundColor3 = Color3.fromRGB(33, 33, 42), BackgroundTransparency = 0 })

	for _, uiStroke in root:GetChildren() do
		if not uiStroke:IsA("UIStroke") then
			continue
		end

		set(uiStroke, {
			Color = Color3.fromRGB(5, 5, 9),
			Thickness = 0.008,
			Transparency = 0,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		})
		local uiGradient = uiStroke:FindFirstChildOfClass("UIGradient")

		if uiGradient then
			set(uiGradient, { Enabled = false })
		end
	end

	set(parent, {
		Size = UDim2.fromScale(1, 0.145),
		Position = UDim2.fromScale(0.5, 0.0725),
		ClipsDescendants = true
	})
	local v3 = v[p] or v.Blue
	set(data.HeaderGradient, {
		Color = ColorSequence.new(v3[1], v3[2]),
		Rotation = 90
	})
	set(data.HeaderOutline, { Color = Color3.new(0, 0, 0), Thickness = 0.02 })
	local visible = data.Icon.Visible or data.IconViewport.Visible
	local v4 = 0.11309999999999999 / data.Aspect.AspectRatio

	for _, v5 in { data.Icon, data.IconViewport } do
		set(v5, {
			Position = UDim2.fromScale(0.02 + v4 / 2, 0.5),
			Size = UDim2.fromScale(v4, 0.78)
		})
	end

	set(data.IconEffect, { Visible = false })
	local v5 = not visible and 0.02 or 0.02 + v4 + 0.015
	set(data.Title, {
		Text = text,
		Position = UDim2.fromScale(v5, 0.16),
		Size = UDim2.fromScale(0.88 - v5, 0.64)
	})
	set(data.TitleStroke, { Color = Color3.new(0, 0, 0), Thickness = 0.065 })

	for _, childName in { "InnerShadow", "Mask", "WhiteInset" } do
		local child = parent:FindFirstChild(childName)

		if child then
			set(child, { Visible = false })
		end
	end

	set(parent.Studs, { ImageTransparency = 0.82 })

	if not parent:FindFirstChild("Ribbon1") then
		for i = 1, 3 do
			local parent2 = decoration(Instance.new("Frame")) -- inferred equivalent call
			parent2.Name = "Ribbon" .. i
			parent2.BorderSizePixel = 0
			local udim = UDim2.fromScale(i * 0.16 + 0.245, 0)
			local udim2 = UDim2.fromScale(0.18, 1)
			parent2.Position = udim
			parent2.Size = udim2
			parent2.ZIndex = 4
			parent2.Parent = parent
			parent2.BackgroundColor3 = Color3.new(1, 1, 1)
			parent2.BackgroundTransparency = 0.89
			parent2.Active = false
			parent2.Selectable = false
			parent2.Interactable = false
			local uiGradient = Instance.new("UIGradient")
			uiGradient.Rotation = 42
			uiGradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.3, 1),
				NumberSequenceKeypoint.new(0.301, 0),
				NumberSequenceKeypoint.new(0.699, 0),
				NumberSequenceKeypoint.new(0.7, 1),
				NumberSequenceKeypoint.new(1, 1)
			})
			uiGradient.Parent = parent2
		end
	end

	set(data.Body.Parent, {
		Position = UDim2.fromScale(0.5, 0.5725),
		Size = UDim2.fromScale(0.997, 0.855)
	})
	set(data.Body, { Size = UDim2.fromScale(0.965, 0.94) })
	local bodyWhiteInset = root:FindFirstChild("BodyWhiteInset")

	if bodyWhiteInset then
		set(bodyWhiteInset, { Visible = false })
	end

	if not root:FindFirstChild("WindowTexture") then
		local v6 = decoration(Instance.new("ImageLabel")) -- inferred equivalent call
		v6.Name = "WindowTexture"
		v6.BackgroundTransparency = 1
		v6.Image = Theme.Assets.CardStud
		v6.ImageTransparency = 0.91
		local udim = UDim2.fromScale(1, 0.855)
		local udim2 = UDim2.fromScale(0, 0.145)
		v6.Size = udim
		v6.Position = udim2
		local tile = Enum.ScaleType.Tile
		local udim3 = UDim2.fromScale(0.2, 0.4)
		v6.ScaleType = tile
		v6.TileSize = udim3
		v6.ZIndex = 2
		v6.Parent = root
	end
end

return WindowStyle