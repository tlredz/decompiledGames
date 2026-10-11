local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Utilities = ReplicatedStorage.Utilities
local Packages = ReplicatedStorage.Packages
local Signal = require(Packages.Signal)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
local remoteFunction = GetRemoteFunction("SaveColorToPalette")
local remoteFunction2 = GetRemoteFunction("RemoveColorFromPalette")
local colorPicker = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI"):WaitForChild("Templates"):WaitForChild("ColorPicker")
local colorWheel = colorPicker:WaitForChild("ColorWheel")
local colorTemplate = colorPicker:FindFirstChild("ColorTemplate")
local ColorWheelUtil = {}
ColorWheelUtil.__index = ColorWheelUtil
Color3.fromRGB(134, 136, 136)

local function CheckRGBvals(p: number?)
	local v = tonumber(p)

	if v == nil then
		return nil
	end

	if v > 255 then
		return 255
	end

	if v < 0 or v > 255 then
		return nil
	end

	return v
end

function ColorWheelUtil.Switch(data, p: string)
	local v = p or data.Current

	for k, v2 in pairs(data.List) do
		v2.Visible = k == v
	end

	for _, button in data.ChooseFrame:GetChildren() do
		if not button:IsA("ImageButton") then
			continue
		end

		local selected = button:FindFirstChild("Selected")
		selected.Visible = button.Name == v
	end
end

function ColorWheelUtil:UpdateInputs(color: Color3?)
	local v = color or self.currentColor
	self.Inputs.HEX.input.Text = v:ToHex()
end

function ColorWheelUtil:SetCurrentColor(currentColor: Color3, flag: boolean)
	if currentColor == self.currentColor then
		return
	end

	self.currentColor = currentColor
	self:UpdateInputs()
	self.ColorChangedEvent:Fire(self.currentColor, flag)
end

function ColorWheelUtil:UpdateFromInput(p: string, color: Color3)
	local v = nil
	local v2 = nil
	local v3 = nil
	local color2 = nil
	local flag = true

	if p == "HEX" then
		local color3 = nil

		if pcall(function()
			color3 = Color3.fromHex(self.Inputs.HEX.input.Text)
		end) then
			v = math.round(color3.R * 255)
			v2 = math.round(color3.G * 255)
			v3 = math.round(color3.B * 255)
		else
			flag = false
		end
	elseif p == "FromSaved" then
		v = color.R * 255
		v2 = color.G * 255
		v3 = color.B * 255
	end

	if flag then
		color2 = Color3.fromRGB(v, v2, v3)
	end

	self:ApplyColor(color2)
	self:_InputLost()
end

function ColorWheelUtil:_UpdateForPalette(p: number, p2: number)
	local guiInset, _ = GuiService:GetGuiInset()
	local v = math.clamp(
		math.floor(p - self.ColorPicker.AbsolutePosition.X - guiInset.X),
		0,
		self.ColorPicker.AbsoluteSize.X
	)
	local v2 = math.clamp(
		math.floor(p2 - self.ColorPicker.AbsolutePosition.Y - guiInset.Y),
		0,
		self.ColorPicker.AbsoluteSize.Y
	)
	local v3 = v / self.ColorPicker.AbsoluteSize.X
	local v4 = v2 / self.ColorPicker.AbsoluteSize.Y
	self.ColorPicker.Dragger.Position = UDim2.fromScale(v3, v4)
	self.Hue = 1 - v3
	self.Saturation = 1 - v4
	self.DarknessPicker.Value.ImageColor3 = Color3.fromHSV(self.Hue, self.Saturation, 1)
	self:SetCurrentColor(Color3.fromHSV(self.Hue, self.Saturation, self.Value))
end

function ColorWheelUtil:_UpdateForDarkness(p: number, _: number)
	local guiInset, _ = GuiService:GetGuiInset()
	local v = math.clamp(
		math.floor(p - self.DarknessPicker.AbsolutePosition.X - guiInset.X),
		0,
		self.DarknessPicker.AbsoluteSize.X
	) / self.DarknessPicker.AbsoluteSize.X
	self.DarknessPicker.Dragger.Position = UDim2.fromScale(v, 0.5)
	self.Value = 1 - v
	self:SetCurrentColor(Color3.fromHSV(self.Hue, self.Saturation, self.Value))
end

function ColorWheelUtil:ApplyColor(color: Color3, flag: boolean)
	local hsv, saturation, v = color:ToHSV()
	self.Hue = hsv
	self.Saturation = saturation
	self.Value = v
	self:SetCurrentColor(Color3.fromHSV(self.Hue, self.Saturation, self.Value), flag)
	self.ColorPicker.Dragger.Position = UDim2.fromScale(1 - self.Hue, 1 - self.Saturation)
	self.DarknessPicker.Dragger.Position = UDim2.fromScale(1 - self.Value, 0.5)
	self.DarknessPicker.Value.ImageColor3 = Color3.fromHSV(self.Hue, self.Saturation, 1)
end

function ColorWheelUtil.GetColor(p)
	return p.currentColor
end

function ColorWheelUtil:_SetupMaid()
	self._janitor:Add(self.ColorPicker.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			self.isPaletteDragging = true
			self.WheelScrolling.ScrollingEnabled = false
			self.WheelScrolling.Active = false
			local mouseLocation = UserInputService:GetMouseLocation()
			self:_UpdateForPalette(mouseLocation.X, mouseLocation.Y)
		end
	end), "Disconnect")
	self._janitor:Add(self.ColorPicker.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			self.isPaletteDragging = false
			self.WheelScrolling.ScrollingEnabled = true
			self.WheelScrolling.Active = true
			self:_InputLost()
		end
	end), "Disconnect")
	self._janitor:Add(self.DarknessPicker.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			self.isDarknessDragging = true
			self.WheelScrolling.ScrollingEnabled = false
			self.WheelScrolling.Active = false
			self:_UpdateForDarkness(input.Position.X, input.Position.Y)
		end
	end), "Disconnect")
	self._janitor:Add(self.DarknessPicker.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			self.isDarknessDragging = false
			self.WheelScrolling.ScrollingEnabled = true
			self.WheelScrolling.Active = true
			self:_InputLost()
		end
	end), "Disconnect")
	self._janitor:Add(UserInputService.InputChanged:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if self.isDarknessDragging then
				self:_UpdateForDarkness(input.Position.X, input.Position.Y)
			end

			if self.isPaletteDragging then
				self:_UpdateForPalette(input.Position.X, input.Position.Y + GuiService:GetGuiInset().Y)
			end
		end
	end), "Disconnect")
	self._janitor:Add(UserInputService.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			self.isDarknessDragging = false
			self.isPaletteDragging = false
		end
	end), "Disconnect")
	self._janitor:Add(self.Inputs.HEX.input.FocusLost:Connect(function()
		self:UpdateFromInput("HEX")
	end), "Disconnect")
end

function ColorWheelUtil:HandleColorHistory(color: Color3)
	local hex = color:ToHex()

	if table.find(self.LAST_COLORS, hex) then
		warn("???")
		return
	end

	for _, v in self.RECENT_COLOR_BUTTONS do
		v:Destroy()
	end

	self.RECENT_JANITOR:Cleanup()

	if #self.LAST_COLORS >= 30 then
		table.remove(self.LAST_COLORS, 1)
	end

	table.insert(self.LAST_COLORS, hex)

	for i = #self.LAST_COLORS, 1, -1 do
		local v = self.LAST_COLORS[i]
		local color2 = Color3.fromHex(v)
		local clone = colorTemplate:Clone()
		clone.Visible = true
		clone.Delete:Destroy()
		clone.ImageColor3 = color2
		self.RECENT_JANITOR:Add(clone.Activated:Connect(function()
			self:ApplyColor(color2)
		end), "Disconnect")
		clone.Parent = self.RecentColors
		table.insert(self.RECENT_COLOR_BUTTONS, clone)
	end
end

function ColorWheelUtil:_InputLost()
	self:HandleColorHistory(self.currentColor)
end

function ColorWheelUtil:SwitchSavedPaletteMode(savedPaletteMode: string)
	self.SavedPaletteMode = savedPaletteMode
	self.SavedPaletteModeChanged:Fire(savedPaletteMode)
end

function ColorWheelUtil:RemoveColorFromPalette(p, p2: string)
	local v = remoteFunction2:InvokeServer(p, p2)

	if v then
		NotificationController:Notify(v.Response, 3)
	end
end

function ColorWheelUtil:CreateColorTemplate(p)
	local color = Color3.new(unpack(p.Color))
	local clone = colorTemplate:Clone()
	clone.Name = color:ToHex()
	local savedPaletteModeChangedConnection = self.SavedPaletteModeChanged:Connect(function(p2: string)
		if p2 == "Delete" then
			clone.Delete.Visible = true
		elseif p2 == "Add" then
			clone.Delete.Visible = false
		end
	end)
	clone.ImageTransparency = 0
	clone.Visible = true
	clone.Delete.Visible = self.SavedPaletteMode == "Delete"
	clone.ImageColor3 = color
	self._janitor:Add(clone.Activated:Connect(function()
		if self.SavedPaletteMode == "Add" then
			self:ApplyColor(color)
			return
		end

		self:RemoveColorFromPalette(p, "Save")
		clone:Destroy()
		savedPaletteModeChangedConnection:Disconnect()
	end))
	clone.Destroying:Connect(function()
		savedPaletteModeChangedConnection:Disconnect()
	end)
	clone.Parent = self.SavedColors
	return clone
end

function ColorWheelUtil:SaveColorToPalette(p: string)
	local v = remoteFunction:InvokeServer(self.currentColor, p)

	if v then
		NotificationController:Notify(v.Response, 3)
	end
end

function ColorWheelUtil:UpdateSaveColors()
	if #DataController:WaitForMyReplica().Data.Colors.Save >= 72 then
		self.SavedColors.SaveColor.Visible = false
	else
		self.SavedColors.SaveColor.Visible = true
	end
end

function ColorWheelUtil:_onPaletteAdded(_: number, p)
	self:CreateColorTemplate(p)
	self:UpdateSaveColors()
end

function ColorWheelUtil:_onPaletteRemoved()
	self:UpdateSaveColors()
end

function ColorWheelUtil:_BootSavedPalette()
	local v = DataController:WaitForMyReplica()

	for _, v2 in v.Data.Colors.Save do
		self:CreateColorTemplate(v2)
	end

	self.SavedColors.SaveColor.Activated:Connect(function()
		self:SaveColorToPalette("Save")
	end)
	self:UpdateSaveColors()
	self._janitor:Add(v:ListenToArrayInsert("Colors.Save", function(p: number, p2)
		self:_onPaletteAdded(p, p2)
	end), "Disconnect")
	self._janitor:Add(v:ListenToArrayRemove("Colors.Save", function()
		self:_onPaletteRemoved()
	end), "Disconnect")
end

function ColorWheelUtil:_initTabs()
	for _, button in self.Inputs.Options:GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end

		local v = button
		button.Activated:Connect(function()
			local name = v.Name
			self.WheelScrolling.RecentColors.Visible = name == "Recent"
			self.WheelScrolling.SavedColors.Visible = name == "Saved"

			for _, button2 in self.Inputs.Options:GetChildren() do
				if button2:IsA("GuiButton") then
					button2.Chosen.Visible = name == button2.Name
				end
			end
		end)
	end
end

function ColorWheelUtil:Destroy()
	self._janitor:Cleanup()
end

function ColorWheelUtil.new(p)
	local object = setmetatable({}, ColorWheelUtil)
	object._janitor = Janitor.new()
	local frame = p or colorWheel:Clone()
	object._janitor:Add(frame)
	object.Frame = frame
	object.Frame.Name = "ColorWheel"
	object.WheelScrolling = object.Frame:WaitForChild("WheelScrolling")
	object.SavedColors = object.WheelScrolling:WaitForChild("SavedColors")
	object.InputHolder = object.WheelScrolling:WaitForChild("InputHolder")
	object.ColorPicker = object.InputHolder:WaitForChild("_ColorPicker")
	object.DarknessPicker = object.InputHolder:WaitForChild("_DarknessPicker")
	object.Inputs = object.InputHolder:WaitForChild("inputs")
	object.ColorPreview = object.Inputs:FindFirstChild("ColorPreview")
	object.Hue = 1
	object.Saturation = 0
	object.Value = 1
	object.isPaletteDragging = false
	object.isDarknessDragging = false
	object.ColorChangedEvent = Signal.new()
	object.ColorChangedEvent:Connect(function(backgroundColor)
		object.ColorPreview.BackgroundColor3 = backgroundColor
	end)
	object._janitor:Add(object.ColorChangedEvent)
	object.LAST_COLORS = {}
	object.RECENT_COLOR_BUTTONS = {}
	object.RECENT_JANITOR = Janitor.new()
	object.RecentColors = object.WheelScrolling:WaitForChild("RecentColors")
	object:_initTabs()
	object.SavedPaletteMode = "Add"
	object.SavedPaletteModeChanged = Signal.new()
	object._janitor:Add(object.SavedPaletteModeChanged)
	task.spawn(function()
		object.SavedColors.SaveColor.Visible = false
		object:_BootSavedPalette()
	end)
	object:_SetupMaid()
	local uiGridLayout = object.WheelScrolling.SavedColors.UIGridLayout

	local function resizePadding()
		local count = 0

		for _, button in object.WheelScrolling.SavedColors:GetChildren() do
			if button:IsA("ImageButton") then
				count += 1
			end
		end

		local y = uiGridLayout.AbsoluteCellSize.Y
		local v = math.ceil(count / uiGridLayout.FillDirectionMaxCells)
		object.WheelScrolling.PaddingFrame.Size = UDim2.new(1, 0, 0, v * y / 1.5)
		object.WheelScrolling.PaddingFrame.Visible = true
	end

	resizePadding()
	object._janitor:Add(object.WheelScrolling.SavedColors.ChildAdded:Connect(resizePadding))
	return object
end

return ColorWheelUtil