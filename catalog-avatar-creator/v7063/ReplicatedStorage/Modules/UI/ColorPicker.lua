local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local PaletteInterface = require(script:WaitForChild("PaletteInterface"))
local PickerInterface = require(script:WaitForChild("PickerInterface"))
local BuiltinSliders = require(script:WaitForChild("BuiltinSliders"))
local MouseMovement = require(script:WaitForChild("MouseMovement"))
local Styling = require(script:WaitForChild("Styling"))
local Slider = require(script:WaitForChild("Slider"))
require(script:WaitForChild("Types"))
local Samples = script:WaitForChild("Samples")
local v = { CIRCLE = "Circle", SQUARE = "Square", TRIANGLE = "Triangle" }
local v2 = { HSV = 0, RGB = 1 }
local v3 = {
	Parent = nil,
	Position = nil,
	Size = 0.6,
	TopbarEnabled = true,
	PaletteEnabled = true,
	Draggable = true,
	Resizable = true,
	DisplayOrder = 1,
	ZIndex = 1,
	TransparencyEnabled = false,
	UserCanClose = true,
	PickerMode = v.CIRCLE,
	ColorSpace = v2.HSV,
	Style = {}
}
local function deepCopy(items)
	local result = {}

	for k, item in pairs(items) do
		if type(item) == "table" then
			result[k] = deepCopy(item)
		else
			result[k] = item
		end
	end

	return result
end

local function reconcile(p, items)
	local result = deepCopy(p)

	for k, item in pairs(items) do
		if p[k] == nil then
			if typeof(item) == "table" then
				item = deepCopy(item)
			end

			result[k] = item
		elseif typeof(p[k]) == "table" then
			result[k] = reconcile(p[k], item)
		end
	end

	return result
end

local ColorPicker = {}
ColorPicker.__index = ColorPicker
ColorPicker.PICKER_MODE = v
ColorPicker.COLOR_SPACE = v2

function ColorPicker.new(options)
	local self = setmetatable({}, ColorPicker)
	self.Color = { Hue = 0, Saturation = 0, Value = 1, Transparency = 0 }
	self.Params = reconcile(options or {}, v3)
	self._sliders = {}
	self:Init()
	return self
end

function ColorPicker:GetMousePos()
	local height = GuiService.TopbarInset.Height
	return UserInputService:GetMouseLocation() - Vector2.new(0, height)
end

function ColorPicker:GetMousePosUDim()
	local v4 = self:GetMousePos() / self.UI.AbsoluteSize
	return UDim2.fromScale(v4.X, v4.Y)
end

function ColorPicker:SetHSV(hue, saturation, p)
	local color = self.Color
	local color2 = self.Color
	local color3 = self.Color
	color.Hue = hue
	color2.Saturation = saturation
	color3.Value = p
	self:_updateColorVisuals()
	self:_fireColorChanged()
end

function ColorPicker:GetHSV()
	return self.Color.Hue, self.Color.Saturation, self.Color.Value
end

function ColorPicker:SetColor(color: Color3)
	local color2 = self.Color
	local color3 = self.Color
	local color4 = self.Color
	local hsv, saturation, v4 = color:ToHSV()
	color2.Hue = hsv
	color3.Saturation = saturation
	color4.Value = v4
	self:_updateColorVisuals()
	self:_fireColorChanged()
end

function ColorPicker:GetColor()
	return Color3.fromHSV(self:GetHSV())
end

function ColorPicker:SetTransparency(transparency)
	self.Color.Transparency = transparency
	self:_updateColorVisuals()
	self:_fireColorChanged()
end

function ColorPicker:GetTransparency()
	return self.Color.Transparency
end

function ColorPicker:SetVisible(visible)
	self.Instance.Visible = visible
end

function ColorPicker:GetVisible()
	return self.Instance.Visible
end

function ColorPicker:SetPickerMode(pickerMode)
	for _, child in self.Instance:WaitForChild("Settings"):WaitForChild("PickerMode"):GetChildren() do
		local v4 = child.Name == pickerMode
		child.Icon.ImageTransparency = v4 and 0 or 0.5
	end

	self.PickerMode = pickerMode
	self.PickerInterface:SetPickerMode(pickerMode)
	self.PickerInterface:UpdateVisual()
end

function ColorPicker:_updateColorVisuals()
	local color = self:GetColor()
	local middle = self.Instance:WaitForChild("Middle")
	local colorPreview = middle:WaitForChild("ColorPreview")
	colorPreview.BackgroundColor3 = color
	self.PickerInterface:UpdateVisual()

	for _, slider in self._sliders do
		if slider:GetVisible() then
			slider:UpdateVisual()
		end
	end

	local input = middle:WaitForChild("Options"):WaitForChild("Hex"):WaitForChild("Input")
	input.Text = string.format("#%s", self:GetColor():ToHex())
end

function ColorPicker:Create()
	self.UI = self.Params.Parent or Instance.new("ScreenGui")

	if not self.Params.Parent then
		self.UI.Name = "COLOR_PICKER_UI"
		self.UI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		self.UI.DisplayOrder = self.Params.DisplayOrder
		self.UI.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
	end

	self.Instance = Samples:WaitForChild("ColorPickerSample"):Clone()
	self.Instance.Name = "ColorPickerUI"
	self.Instance.ZIndex = self.Params.ZIndex
	local instance = self.Instance
	local size

	if typeof(self.Params.Size) == "UDim2" then
		size = self.Params.Size
	else
		size = UDim2.fromScale(self.Params.Size, self.Params.Size)
	end

	instance.Size = size
	self.Instance.Position = self.Params.Position or self:GetMousePosUDim()
	self.Instance.Parent = self.UI
	self.Instance.Visible = true
end

function ColorPicker:_createSlider(p, p2, p3)
	local v4 = Slider.new(self, p, p2, p3)
	self._sliders[p] = v4

	if self.Params.Style then
		Styling.stylizeSlider(v4.Instance, self.Params.Style)
	end

	return v4
end

function ColorPicker:_setSliderVisible(p, p2)
	local slider = self._sliders[p]

	if slider then
		slider:SetVisible(p2)
	elseif BuiltinSliders[p] and p2 then
		BuiltinSliders[p](self)
	end
end

function ColorPicker:_updateSliders()
	local v4 = self.ColorSpace == 0
	self:_setSliderVisible("Hue", v4)
	self:_setSliderVisible("Saturation", v4)
	self:_setSliderVisible("Value", v4)
	self:_setSliderVisible("Red", not v4)
	self:_setSliderVisible("Green", not v4)
	self:_setSliderVisible("Blue", not v4)
end

function ColorPicker:SetColorSpace(colorSpace)
	local colorSpace2 = self.Instance:WaitForChild("Middle"):WaitForChild("Options"):WaitForChild("ColorSpace")
	self.ColorSpace = colorSpace

	for _, child in colorSpace2:GetChildren() do
		child.Selection.Visible = v2[child.Name] == colorSpace
	end

	self:_updateSliders()
end

function ColorPicker:UpdateBackground()
	local background = self.Instance:WaitForChild("Background")
	local v4 = 0
	local total = 1

	if self.Params.TopbarEnabled then
		v4 -= 0.11
		total += 0.11
	end

	if self.Params.TransparencyEnabled then
		total += 0.084
	end

	background.Position = UDim2.fromScale(0, v4)
	background.Size = UDim2.fromScale(1, total)
end

function ColorPicker:SetPaletteVisible(p)
	if not self.PaletteInterface then
		print("ColorPicker:SetPaletteVisible - Palette not enabled")
		return
	end

	self.PaletteInterface:SetVisible(p)
	local picker = self.Instance:WaitForChild("Picker")
	local settings = self.Instance:WaitForChild("Settings")
	picker.Visible = not p
	settings.Visible = not p
end

function ColorPicker.GetPaletteColor(p, p2, p3)
	if not p.PaletteInterface then
		print("ColorPicker:GetPaletteColor - Palette not enabled")
		return
	end

	if p3 then
		return (p.PaletteInterface:GetColor3(p2))
	end

	return (p.PaletteInterface:GetColor(p2))
end

function ColorPicker.GetPaletteColors(p, p2)
	if not p.PaletteInterface then
		print("ColorPicker:GetPaletteColors - Palette not enabled")
		return
	end

	if p2 then
		return (p.PaletteInterface:GetColors3())
	end

	return (p.PaletteInterface:GetColors())
end

function ColorPicker.SetPaletteColor(p, p2, p3)
	if p.PaletteInterface then
		p.PaletteInterface:SetColor(p2, p3)
	else
		print("ColorPicker:SetPaletteColor - Palette not enabled")
	end
end

function ColorPicker.SetPaletteColors(p, p2)
	if p.PaletteInterface then
		p.PaletteInterface:SetColors(p2)
	else
		print("ColorPicker:SetPaletteColors - Palette not enabled")
	end
end

function ColorPicker.AddPaletteColor(p, p2)
	if p.PaletteInterface then
		p.PaletteInterface:AddColor(p2)
	else
		print("ColorPicker:AddPaletteColor - Palette not enabled")
	end
end

function ColorPicker.AddPaletteColors(p, items)
	if not p.PaletteInterface then
		print("ColorPicker:AddPaletteColors - Palette not enabled")
		return
	end

	for _, item in items do
		p.PaletteInterface:AddColor(item)
	end
end

function ColorPicker.GetPosition(p)
	return p.Instance.Position
end

function ColorPicker.SetPosition(p, position)
	p.Instance.Position = position
end

function ColorPicker.GetSize(p)
	return p.Instance.Size
end

function ColorPicker.SetSize(p, udim)
	local instance = p.Instance

	if typeof(udim) == "number" then
		udim = UDim2.fromScale(udim, udim)
	end

	instance.Size = udim
end

function ColorPicker:_fireColorChanged()
	self._colorChangedEvent:Fire(self:GetColor(), self:GetTransparency())
end

function ColorPicker:Init()
	self:Create()
	self._colorChangedEvent = Instance.new("BindableEvent")
	self.ColorChanged = self._colorChangedEvent.Event
	self._windowClosedEvent = Instance.new("BindableEvent")
	self.WindowClosed = self._windowClosedEvent.Event
	self.PickerInterface = PickerInterface.new(self, self.Instance:WaitForChild("Picker"))
	local settings = self.Instance:WaitForChild("Settings")
	local pickerMode = settings:WaitForChild("PickerMode")

	for _, child in pickerMode:GetChildren() do
		local v4 = child
		child:WaitForChild("Button").MouseButton1Down:Connect(function()
			self:SetPickerMode(v4.Name)
		end)
	end

	local options = self.Instance:WaitForChild("Middle"):WaitForChild("Options")

	for _, child in options:WaitForChild("ColorSpace"):GetChildren() do
		local v4 = child
		child:WaitForChild("Button").MouseButton1Down:Connect(function()
			self:SetColorSpace(v2[v4.Name])
		end)
	end

	local input = options:WaitForChild("Hex"):WaitForChild("Input")
	input.FocusLost:Connect(function()
		local success, result = pcall(function()
			return Color3.fromHex(input.Text)
		end)
		self:SetColor(success and result or Color3.new(1, 1, 1))
	end)

	if self.Params.TopbarEnabled then
		self.Topbar = Samples:WaitForChild("Topbar"):Clone()
		self.Topbar.Parent = self.Instance

		if self.Params.Draggable then
			self._dragMouseMovement = MouseMovement.new(function(p, p2)
				local v4 = ((self:GetMousePos() or Vector2.zero) - p) / self.UI.AbsoluteSize
				self.Instance.Position = p2 + UDim2.fromScale(v4.X, v4.Y)
			end)
			self.Topbar:WaitForChild("Button").MouseButton1Down:Connect(function()
				local mousePos = self:GetMousePos() or Vector2.zero
				local position = self.Instance.Position
				self._dragMouseMovement:Connect(mousePos, position)
			end)
		end

		if self.Params.UserCanClose then
			local clone = Samples:WaitForChild("TopbarCloseButton"):Clone()
			clone.Parent = self.Topbar
			clone.MouseButton1Down:Connect(function()
				self._windowClosedEvent:Fire()
				self:Destroy()
			end)
		end
	end

	local palette = settings:WaitForChild("Palette")

	if self.Params.PaletteEnabled then
		self.PaletteInterface = PaletteInterface.new(self, self.Instance:WaitForChild("Palette"))
		palette:WaitForChild("Button").MouseButton1Down:Connect(function()
			self:SetPaletteVisible(true)
		end)
	else
		pickerMode.Position = UDim2.fromScale(0, 0.5)
		palette.Visible = false
	end

	if self.Params.Resizable then
		local clone = Samples:WaitForChild("Resize"):Clone()
		clone.Frame.BackgroundTransparency = 1
		clone.Parent = self.Instance
		self._resizeMovement = MouseMovement.new(function(p, p2)
			local mousePos = self:GetMousePos()
			local absoluteSize = self.UI.AbsoluteSize
			local aspectRatio = self.Instance.UIAspectRatioConstraint.AspectRatio
			local v4 = (mousePos.X - p.X) * (absoluteSize.X / absoluteSize.Y) / aspectRatio
			local v5 = math.clamp(p2.X.Scale + v4 / absoluteSize.X, 0.3, 1)
			self.Instance.Size = UDim2.fromScale(v5, v5)
		end)
		local button = clone:WaitForChild("Button")
		button.MouseButton1Down:Connect(function()
			local mousePos = self:GetMousePos() or Vector2.zero
			local size = self.Instance.Size
			self._resizeMovement:Connect(mousePos, size)
		end)
		button.MouseEnter:Connect(function()
			TweenService:Create(clone.Frame, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				BackgroundTransparency = 0.4
			}):Play()
		end)
		button.MouseLeave:Connect(function()
			TweenService:Create(clone.Frame, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				BackgroundTransparency = 1
			}):Play()
		end)
	end

	if self.Params.Style then
		Styling.stylize(self, self.Params.Style)
	end

	self:SetPickerMode(self.Params.PickerMode)
	self:SetColorSpace(self.Params.ColorSpace)

	if self.Params.TransparencyEnabled then
		BuiltinSliders.Transparency(self)
	end

	self:UpdateBackground()
end

function ColorPicker:Destroy()
	if self._colorChangedEvent then
		self._colorChangedEvent:Destroy()
		self._colorChangedEvent = nil
	end

	if self._windowClosedEvent then
		self._windowClosedEvent:Destroy()
		self._windowClosedEvent = nil
	end

	if self._dragMouseMovement then
		self._dragMouseMovement:Destroy()
	end

	if self._resizeMovement then
		self._resizeMovement:Destroy()
	end

	if self.PickerInterface then
		self.PickerInterface:Destroy()
	end

	for _, slider in self._sliders do
		slider:Destroy()
	end

	if self.Instance then
		self.Instance:Destroy()
		self.Instance = nil
	end

	if not self.Params.Parent and self.UI then
		self.UI:Destroy()
		self.UI = nil
	end
end

return ColorPicker