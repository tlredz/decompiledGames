local Samples = script.Parent:WaitForChild("Samples")

local function hexToColor3(color) -- 4 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return Color3.fromHex(color)
	end)
	return success and result
end

local PaletteInterface = {}
PaletteInterface.__index = PaletteInterface

function PaletteInterface.new(colorPicker, instance)
	local self = setmetatable({}, PaletteInterface)
	self.ColorPicker = colorPicker
	self.Instance = instance
	self.Colors = {}
	self:Init()
	return self
end

function PaletteInterface:GetColor(p)
	local color = self.Colors[p]
	return color and color.color
end

function PaletteInterface.GetColor3(p, p2)
	local color = p.Colors[p2]

	if color then
		color = hexToColor3(color.color) -- inferred equivalent call
	end

	return color
end

function PaletteInterface:SetColor(p, color)
	if typeof(color) == "Color3" then
		color = color:ToHex()
	end

	local color2 = self.Colors[p]

	if not color2 then
		self:AddColor(color)
		return
	end

	color2.color = color
	color2.updateVisual()
end

function PaletteInterface.GetColors(p)
	local colors = {}

	for k, color in p.Colors do
		colors[k] = color.color
	end

	return colors
end

function PaletteInterface.GetColors3(p)
	local result = {}

	for k, color in p.Colors do
		result[k] = hexToColor3(color.color) -- inferred equivalent call
	end

	return result
end

function PaletteInterface:SetColors(items)
	for k, item in items do
		if typeof(item) == "Color3" then
			item = item:ToHex() or item
		end

		local color = self.Colors[k]

		if color then
			color.color = item
			color.updateVisual()
		else
			self:AddColor(item)
		end
	end
end

function PaletteInterface:AddColor(color)
	if #self.Colors >= 32 then
		print("Palette limit")
		return
	end

	if typeof(color) == "Color3" then
		color = color:ToHex()
	end

	local clone = Samples:WaitForChild("PaletteItemSample"):Clone()
	clone.Parent = self.Instance:WaitForChild("List")
	clone.Visible = true
	local v = { instance = clone, color = color }

	function v.updateVisual()
		local preview = clone.Preview
		preview.BackgroundColor3 = hexToColor3(v.color) -- inferred equivalent call
		clone.Hex.Text = string.format("#%s", v.color)
		clone.Index.Text = table.find(self.Colors, v) or ""
	end

	clone:WaitForChild("Delete"):WaitForChild("Button").MouseButton1Down:Connect(function()
		self:RemoveColor(table.find(self.Colors, v))
	end)
	clone:WaitForChild("Button").MouseButton1Down:Connect(function()
		self.ColorPicker:SetColor(hexToColor3(v.color)) -- inferred equivalent call
	end)
	table.insert(self.Colors, v)
	v.updateVisual()
end

function PaletteInterface:RemoveColor(p)
	local color = self.Colors[p]

	if color then
		if color.instance then
			color.instance:Destroy()
		end

		table.remove(self.Colors, p)

		if p <= #self.Colors then
			for i = p, #self.Colors do
				self.Colors[i].updateVisual()
			end
		end
	end
end

function PaletteInterface.SetVisible(p, visible)
	p.Instance.Visible = visible
end

function PaletteInterface:Init()
	self.Instance:WaitForChild("Close").MouseButton1Down:Connect(function()
		self.ColorPicker:SetPaletteVisible(false)
	end)
	self.Instance:WaitForChild("Save").MouseButton1Down:Connect(function()
		self:AddColor(self.ColorPicker:GetColor())
	end)
end

return PaletteInterface