local ContextActionService = game:GetService("ContextActionService")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local VRService = game:GetService("VRService")
local Players = game:GetService("Players")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local Satchel = {
	["OpenClose"] = nil,
	IsOpen = false,
	StateChanged = Instance.new("BindableEvent"),
	ModuleName = "Backpack",
	KeepVRTopbarOpen = true,
	VRIsExclusive = true,
	VRClosesNonExclusive = true,
	BackpackEmpty = Instance.new("BindableEvent")
}
Satchel.BackpackEmpty.Name = "BackpackEmpty"
Satchel.BackpackItemAdded = Instance.new("BindableEvent")
Satchel.BackpackItemAdded.Name = "BackpackAdded"
Satchel.BackpackItemRemoved = Instance.new("BindableEvent")
Satchel.BackpackItemRemoved.Name = "BackpackRemoved"
local name = "All"
local script2 = script
local preferredTransparency = GuiService.PreferredTransparency or 1
local v = not script2:GetAttribute("OutlineEquipBorder") or false
local insetIconPadding = script2:GetAttribute("InsetIconPadding")
local backgroundTransparency = script2:GetAttribute("BackgroundTransparency") or 0.3
local backgroundTransparency3 = backgroundTransparency * preferredTransparency
local udim = UDim.new(0, 8)
local backgroundColor3 = script2:GetAttribute("BackgroundColor3") or Color3.new(25 / 255, 27 / 255, 29 / 255)
local equipBorderColor3 = script2:GetAttribute("EquipBorderColor3") or Color3.new(0, 162 / 255, 1)
local backgroundTransparency2 = script2:GetAttribute("BackgroundTransparency") or 0.3
local backgroundTransparency4 = backgroundTransparency2 * preferredTransparency
local equipBorderSizePixel = script2:GetAttribute("EquipBorderSizePixel") or 5
local cornerRadius = script2:GetAttribute("CornerRadius") or UDim.new(0, 8)
local color = Color3.new(1, 1, 1)
local cornerRadius2 = cornerRadius - UDim.new(0, 5) or UDim.new(0, 3)
local backgroundColor3_2 = script2:GetAttribute("BackgroundColor3") or Color3.new(25 / 255, 27 / 255, 29 / 255)
local textColor3 = script2:GetAttribute("TextColor3") or Color3.new(1, 1, 1)
local textStrokeTransparency = script2:GetAttribute("TextStrokeTransparency") or 0.5
local textStrokeColor3 = script2:GetAttribute("TextStrokeColor3") or Color3.new(0, 0, 0)
local color2 = Color3.new(25 / 255, 27 / 255, 29 / 255)
local backgroundTransparency5 = preferredTransparency * 0.2
local color3 = Color3.new(1, 1, 1)
local udim2 = UDim.new(0, 3)
local fontFace = script2:GetAttribute("FontFace") or Font.new("rbxasset://fonts/families/BuilderSans.json")
local textSize = script2:GetAttribute("TextSize") or 16
local value = Enum.KeyCode.Backspace.Value
local value2 = Enum.KeyCode.Zero.Value
local v2 = 60
local v3 = {
	[Enum.UserInputType.MouseButton1] = true,
	[Enum.UserInputType.MouseButton2] = true,
	[Enum.UserInputType.MouseButton3] = true,
	[Enum.UserInputType.MouseMovement] = true,
	[Enum.UserInputType.MouseWheel] = true
}
local v4 = {
	[Enum.UserInputType.Gamepad1] = true,
	[Enum.UserInputType.Gamepad2] = true,
	[Enum.UserInputType.Gamepad3] = true,
	[Enum.UserInputType.Gamepad4] = true,
	[Enum.UserInputType.Gamepad5] = true,
	[Enum.UserInputType.Gamepad6] = true,
	[Enum.UserInputType.Gamepad7] = true,
	[Enum.UserInputType.Gamepad8] = true
}
local v5 = true
local v6 = true
local topbarplus = require(script.Parent.topbarplus)
local v7 = topbarplus.new():setName("Inventory"):setImage("rbxasset://textures/ui/TopBar/inventoryOn.png", "Selected"):setImage(
	"rbxasset://textures/ui/TopBar/inventoryOff.png",
	"Deselected"
):setImageScale(1):setCaption("Inventory"):bindToggleKey(Enum.KeyCode.Backquote):autoDeselect(false):setOrder(-1)
local backpackPaintButtons = PlayerGui:WaitForChild("HUD"):WaitForChild("BackpackPaintButtons")
local v8 = true
task.spawn(function()
	local childAddedConnection = nil
	childAddedConnection = backpackPaintButtons.ChildAdded:Connect(function(child)
		print("t")

		if child.Name == "BackpackButton" then
			child.MouseButton1Down:Connect(function()
				if v6 == false then
					return
				end

				if not GuiService.MenuIsOpen then
					if v8 == false then
						v7:deselect()
					else
						v7:select()
					end

					print("open/close")
				end
			end)
			childAddedConnection:Disconnect()
		end
	end)
end)
v7.toggled:Connect(function()
	if not GuiService.MenuIsOpen then
		v8 = not v8
		Satchel.OpenClose()
	end
end)
local screenGui = Instance.new("ScreenGui")
screenGui.DisplayOrder = 120
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.Name = "BackpackGui"
screenGui.Parent = PlayerGui
local isTenFootInterface = GuiService:IsTenFootInterface()

if isTenFootInterface then
	v2 = 100
	textSize = 24
end

local v9 = false
local v10 = UserInputService.TouchEnabled and workspace.CurrentCamera.ViewportSize.X < 1024
local v11 = v10 and 42 or v2
local LocalPlayer = Players.LocalPlayer
local frame = nil
local frame2 = nil
local frame3 = nil
local textButton = nil
local scrollingFrame = nil
local frame4 = nil
local frame5 = nil
local fn
local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local Backpack = LocalPlayer:WaitForChild("Backpack")
local v12 = {}
local v13 = nil
local v14 = {}
local v15 = {}
local v16 = {}
local v17 = 0
local v18 = nil
local v19 = false
local v20 = false
local v21 = false
local flag = false
local connections = {}
local flag2 = false
local VREnabled = VRService.VREnabled
local v22 = VREnabled and 4 or v10 and 6 or 10
local v23 = VREnabled and 3 or v10 and 2 or 4
local v24 = nil

local function EvaluateBackpackPanelVisibility(flag3: boolean)
	return flag3 and v7.enabled and v5 and VRService.VREnabled
end

local function ShowVRBackpackPopup() end

local function FindLowestEmpty()
	for i = 1, v22 do
		local v25 = v12[i]

		if not v25.Tool then
			return v25
		end
	end

	return nil
end

local function isInventoryEmpty() -- 1 equivalent call inferred from this helper
	for i = v22 + 1, #v12 do
		local v25 = v12[i]

		if v25 and v25.Tool then
			return false
		end
	end

	return true
end

Satchel.IsInventoryEmpty = isInventoryEmpty

local function UseGazeSelection()
	return false
end

local function AdjustHotbarFrames()
	local visible = frame3.Visible
	local v25 = visible and v22 or v17
	local count = 0

	for i = 1, v22 do
		local v26 = v12[i]

		if v26.Tool or visible then
			count += 1
			v26:Readjust(count, v25)
			v26.Frame.Visible = true
		else
			v26.Frame.Visible = false
		end
	end
end

local function UpdateScrollingFrameCanvasSize() -- 5 equivalent calls inferred from this helper
	local v25 = math.floor(scrollingFrame.AbsoluteSize.X / (v11 + 5))
	local v26 = math.ceil((#frame5:GetChildren() - 1) / v25) * (v11 + 5) + 5
	scrollingFrame.CanvasSize = UDim2.fromOffset(0, v26)
end

local function AdjustInventoryFrames()
	for i = v22 + 1, #v12 do
		local v25 = v12[i]
		v25.Frame.LayoutOrder = v25.Index
		v25.Frame.Visible = v25.Tool ~= nil
	end

	UpdateScrollingFrameCanvasSize() -- inferred equivalent call
end

local function UpdateBackpackLayout()
	frame2.Size = UDim2.new(0, v22 * (v11 + 5) + 5, 0, v11 + 5 + 5)
	frame2.Position = UDim2.new(0.5, -frame2.Size.X.Offset / 2, 1, -frame2.Size.Y.Offset)
	frame3.Size = UDim2.new(0, frame2.Size.X.Offset, 0, frame2.Size.Y.Offset * v23 + 40 + (VREnabled and 80 or 0))
	frame3.Position = UDim2.new(0.5, -frame3.Size.X.Offset / 2, 1, frame2.Position.Y.Offset - frame3.Size.Y.Offset)
	scrollingFrame.Size = UDim2.new(1, scrollingFrame.ScrollBarThickness + 1, 1, -40 - (VREnabled and 80 or 0))
	scrollingFrame.Position = UDim2.fromOffset(0, 40 + (VREnabled and 40 or 0))
	AdjustHotbarFrames()
	AdjustInventoryFrames()
end

local function Clamp(p: number, p2: number, p3: number) -- 2 equivalent calls inferred from this helper
	return (math.min(p2, (math.max(p, p3))))
end

local function CheckBounds(p, p2: number, p3: number) -- 2 equivalent calls inferred from this helper
	local absolutePosition = p.AbsolutePosition
	local absoluteSize = p.AbsoluteSize
	return absolutePosition.X < p2
		and p2 <= absolutePosition.X + absoluteSize.X
		and absolutePosition.Y < p3
		and p3 <= absolutePosition.Y + absoluteSize.Y
end

local function GetOffset(frame6, point: Vector2) -- 1 equivalent call inferred from this helper
	return (frame6.AbsolutePosition + frame6.AbsoluteSize / 2 - point).Magnitude
end

local function DisableActiveHopper() -- 5 equivalent calls inferred from this helper
	v18:ToggleSelect()
	v14[v18]:UpdateEquipView()
	v18 = nil
end

local function UnequipAllTools() -- 5 equivalent calls inferred from this helper
	if humanoid then
		humanoid:UnequipTools()

		if v18 then
			DisableActiveHopper() -- inferred equivalent call
		end
	end
end

local function EquipNewTool(tool) -- 1 equivalent call inferred from this helper
	UnequipAllTools() -- inferred equivalent call
	humanoid:EquipTool(tool)
end

local function IsEquipped(tool) -- 4 equivalent calls inferred from this helper
	return tool and tool.Parent == character
end

local function MakeSlot(frame6, p: number?)
	local v25 = p or #v12 + 1
	local v26 = { ["Tool"] = nil, Index = v25, Frame = nil }
	local textButton2 = nil
	local frame7 = nil
	local imageLabel = nil
	local textLabel = nil
	local changedConnection = nil
	local childAddedConnection = nil
	local uiStroke = nil
	local textLabel2 = nil
	local textLabel3 = nil
	local playerValues = LocalPlayer:WaitForChild("PlayerValues", 20)

	local function UpdateSlotFading() -- 2 equivalent calls inferred from this helper
		textButton2.SelectionImageObject = nil
		textButton2.BackgroundTransparency = textButton2.Draggable and 0 or backgroundTransparency4
	end

	function v26:Readjust(p2: number, p3: number)
		local halfOffset = frame2.Size.X.Offset / 2
		local v27 = v11 + 5
		local v28 = p2 - (p3 / 2 + 0.5)
		textButton2.Position = UDim2.fromOffset(halfOffset - v11 / 2 + v27 * v28, 5)
	end

	function v26:Fill(tool)
		if not tool then
			return self:Clear()
		end

		self.Tool = tool

		local function assignToolData()
			local textureId = tool.TextureId
			local decalColor = tool:GetAttribute("DecalColor")
			local category = tool:GetAttribute("Category")
			local blockPack = tool:GetAttribute("BlockPack")
			tool:GetAttribute("Order")
			imageLabel.Image = textureId

			if decalColor then
				imageLabel.ImageColor3 = decalColor
			else
				imageLabel.ImageColor3 = Color3.fromRGB(255, 255, 255)
			end

			if blockPack then
				if playerValues and playerValues:FindFirstChild((tostring(blockPack))) then
					textButton2.BackgroundColor3 = backgroundColor3
				else
					textButton2.BackgroundColor3 = Color3.fromRGB(136, 15, 15)
				end
			end

			if category then
				textButton2:SetAttribute("Category", category)
			else
				textButton2:SetAttribute("Category", "All")
			end

			if name == "All" then
				textButton2.Visible = true
			elseif tostring(textButton2:GetAttribute("Category")) == tostring(name) then
				textButton2.Visible = true
			else
				textButton2.Visible = false
			end

			if textureId == "" then
				textLabel.Visible = true
			else
				textLabel.Visible = false
			end

			textLabel.Text = tool.Name

			if textLabel2 and tool:IsA("Tool") then
				textLabel2.Text = tool.ToolTip
				textLabel2.Size = UDim2.fromOffset(0, 16)
				textLabel2.Position = UDim2.new(0.5, 0, 0, -5)
			end
		end

		assignToolData()

		if changedConnection then
			changedConnection:Disconnect()
			changedConnection = nil
		end

		if childAddedConnection then
			childAddedConnection:Disconnect()
			childAddedConnection = nil
		end

		changedConnection = tool.Changed:Connect(function(p2: string)
			if p2 == "TextureId" or p2 == "Name" or p2 == "ToolTip" then
				assignToolData()
			end
		end)

		if playerValues then
			childAddedConnection = playerValues.ChildAdded:Connect(function()
				assignToolData()
			end)
		end

		local v27 = self.Index <= v22
		local visible = frame3.Visible

		if (not v27 or visible) and not UserInputService.VREnabled then
			textButton2.Draggable = true
		end

		self:UpdateEquipView()

		if v27 then
			v17 += 1

			if v20 and v17 >= 1 and not v9 then
				v9 = true
				ContextActionService:BindAction(
					"BackpackHotbarEquip",
					fn,
					false,
					Enum.KeyCode.ButtonL1,
					Enum.KeyCode.ButtonR1
				)
			end
		end

		v14[tool] = self
		local flag3 = true
		local v28

		for i = 1, v22 do
			v28 = v12[i]

			if v28.Tool then
				continue
			end

			flag3 = false
			break
		end

		if flag3 then
			v28 = nil
		end

		v13 = v28
	end

	function v26:Clear()
		if not self.Tool then
			return
		end

		if changedConnection then
			changedConnection:Disconnect()
			changedConnection = nil
		end

		if childAddedConnection then
			childAddedConnection:Disconnect()
			childAddedConnection = nil
		end

		textButton2.BackgroundColor3 = backgroundColor3
		imageLabel.Image = ""
		textLabel.Text = ""

		if textLabel2 then
			textLabel2.Text = ""
			textLabel2.Visible = false
		end

		textButton2.Draggable = false
		self:UpdateEquipView(true)

		if self.Index <= v22 then
			v17 -= 1

			if v17 < 1 then
				v9 = false
				ContextActionService:UnbindAction("BackpackHotbarEquip")
			end
		end

		v14[self.Tool] = nil
		self.Tool = nil
		local flag3 = true
		local v27

		for i = 1, v22 do
			v27 = v12[i]

			if v27.Tool then
				continue
			end

			flag3 = false
			break
		end

		if flag3 then
			v27 = nil
		end

		v13 = v27
	end

	function v26:UpdateEquipView(flag3: boolean?)
		if flag3 then
			if uiStroke then
				uiStroke.Parent = nil
			end
		elseif IsEquipped(self.Tool) then -- inferred equivalent call
			v24 = v26

			if not uiStroke then
				uiStroke = Instance.new("UIStroke")
				uiStroke.Name = "Border"
				uiStroke.Thickness = equipBorderSizePixel
				uiStroke.Color = equipBorderColor3
				uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			end

			if v == true then
				uiStroke.Parent = imageLabel
			else
				uiStroke.Parent = textButton2
			end
		elseif uiStroke then
			uiStroke.Parent = nil
		end

		UpdateSlotFading() -- inferred equivalent call
	end

	function v26:IsEquipped()
		local tool = self.Tool
		return tool and tool.Parent == character
	end

	function v26:Delete()
		textButton2:Destroy()
		table.remove(v12, self.Index)
		local v27 = #v12

		for i = self.Index, v27 do
			v12[i]:SlideBack()
		end

		UpdateScrollingFrameCanvasSize() -- inferred equivalent call
	end

	function v26:Swap(object)
		local tool = self.Tool
		local tool2 = object.Tool
		self:Clear()

		if tool2 then
			object:Clear()
			self:Fill(tool2)
		end

		if tool then
			object:Fill(tool)
		else
			object:Clear()
		end
	end

	function v26:SlideBack()
		self.Index -= 1
		textButton2.Name = self.Index
		textButton2.LayoutOrder = self.Index
	end

	function v26:TurnNumber(visible: boolean)
		if textLabel3 then
			textLabel3.Visible = visible
		end
	end

	function v26:SetClickability(flag3: boolean)
		if self.Tool then
			if UserInputService.VREnabled then
				textButton2.Draggable = false
			else
				textButton2.Draggable = not flag3
			end

			UpdateSlotFading() -- inferred equivalent call
		end
	end

	function v26:CheckTerms(items)
		local total = 0

		local function checkEm(text: string, k) -- 2 equivalent calls inferred from this helper
			local _, v27 = text:lower():gsub(k, "")
			total += v27
		end

		local tool = self.Tool

		if not tool then
			return total
		end

		for k in pairs(items) do
			checkEm(textLabel.Text, k) -- inferred equivalent call

			if tool:IsA("Tool") then
				checkEm(textLabel2 and textLabel2.Text or "", k) -- inferred equivalent call
			end
		end

		return total
	end

	function v26:Select()
		local tool = v26.Tool

		if tool then
			if IsEquipped(tool) then -- inferred equivalent call
				UnequipAllTools() -- inferred equivalent call
			elseif tool.Parent == Backpack then
				EquipNewTool(tool) -- inferred equivalent call
			end
		end
	end

	textButton2 = Instance.new("TextButton")
	textButton2.Name = tostring(v25)
	textButton2.BackgroundColor3 = backgroundColor3
	textButton2.BorderColor3 = color
	textButton2.Text = ""
	textButton2.BorderSizePixel = 0
	textButton2.Size = UDim2.fromOffset(v11, v11)
	textButton2.Active = true
	textButton2.Draggable = false
	textButton2.BackgroundTransparency = backgroundTransparency4
	textButton2.MouseButton1Click:Connect(function()
		changeSlot(v26)
	end)
	local uiCorner = Instance.new("UICorner")
	uiCorner.Name = "Corner"
	uiCorner.CornerRadius = cornerRadius
	uiCorner.Parent = textButton2
	v26.Frame = textButton2
	local frame8 = Instance.new("Frame")
	frame8.Name = "SelectionObjectClipper"
	frame8.BackgroundTransparency = 1
	frame8.Visible = false
	frame8.Parent = textButton2
	local imageLabel2 = Instance.new("ImageLabel")
	imageLabel2.Name = "Selector"
	imageLabel2.BackgroundTransparency = 1
	imageLabel2.Size = UDim2.fromScale(1, 1)
	imageLabel2.Image = "rbxasset://textures/ui/Keyboard/key_selection_9slice.png"
	imageLabel2.ScaleType = Enum.ScaleType.Slice
	imageLabel2.SliceCenter = Rect.new(12, 12, 52, 52)
	imageLabel2.Parent = frame8
	imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Name = "Icon"
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)

	if insetIconPadding == true then
		imageLabel.Size = UDim2.new(1, -equipBorderSizePixel * 2, 1, -equipBorderSizePixel * 2)
	else
		imageLabel.Size = UDim2.fromScale(1, 1)
	end

	imageLabel.Parent = textButton2
	local uiCorner2 = Instance.new("UICorner")
	uiCorner2.Name = "Corner"

	if insetIconPadding == true then
		uiCorner2.CornerRadius = cornerRadius - UDim.new(0, equipBorderSizePixel)
	else
		uiCorner2.CornerRadius = cornerRadius
	end

	uiCorner2.Parent = imageLabel
	textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Name = "ToolName"
	textLabel.Text = ""
	textLabel.TextColor3 = textColor3
	textLabel.TextStrokeTransparency = textStrokeTransparency
	textLabel.TextStrokeColor3 = textStrokeColor3
	textLabel.FontFace = Font.new(fontFace.Family, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
	textLabel.TextSize = textSize
	textLabel.Size = UDim2.new(1, -equipBorderSizePixel * 2, 1, -equipBorderSizePixel * 2)
	textLabel.Position = UDim2.fromScale(0.5, 0.5)
	textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	textLabel.TextWrapped = true
	textLabel.TextTruncate = Enum.TextTruncate.AtEnd
	textLabel.Parent = textButton2
	v26.Frame.LayoutOrder = v26.Index

	if v25 <= v22 then
		textLabel2 = Instance.new("TextLabel")
		textLabel2.Name = "ToolTip"
		textLabel2.Text = ""
		textLabel2.Size = UDim2.fromScale(1, 1)
		textLabel2.TextColor3 = textColor3
		textLabel2.TextStrokeTransparency = textStrokeTransparency
		textLabel2.TextStrokeColor3 = textStrokeColor3
		textLabel2.FontFace = Font.new(fontFace.Family, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
		textLabel2.TextSize = textSize
		textLabel2.ZIndex = 2
		textLabel2.TextWrapped = false
		textLabel2.TextYAlignment = Enum.TextYAlignment.Center
		textLabel2.BackgroundColor3 = backgroundColor3_2
		textLabel2.BackgroundTransparency = backgroundTransparency4
		textLabel2.AnchorPoint = Vector2.new(0.5, 1)
		textLabel2.BorderSizePixel = 0
		textLabel2.Visible = false
		textLabel2.AutomaticSize = Enum.AutomaticSize.X
		textLabel2.Parent = textButton2
		local uiCorner3 = Instance.new("UICorner")
		uiCorner3.Name = "Corner"
		uiCorner3.CornerRadius = cornerRadius2
		uiCorner3.Parent = textLabel2
		local uiPadding = Instance.new("UIPadding")
		uiPadding.PaddingLeft = UDim.new(0, 4)
		uiPadding.PaddingRight = UDim.new(0, 4)
		uiPadding.PaddingTop = UDim.new(0, 4)
		uiPadding.PaddingBottom = UDim.new(0, 4)
		uiPadding.Parent = textLabel2
		textButton2.MouseEnter:Connect(function()
			if textLabel2.Text ~= "" then
				textLabel2.Visible = true
			end
		end)
		textButton2.MouseLeave:Connect(function()
			textLabel2.Visible = false
		end)

		function v26:MoveToInventory()
			if v26.Index <= v22 then
				local tool = v26.Tool
				self:Clear()
				local slot = MakeSlot(frame5)
				slot:Fill(tool)

				if IsEquipped(tool) and humanoid then -- inferred equivalent call
					humanoid:UnequipTools()

					if v18 then
						DisableActiveHopper() -- inferred equivalent call
					end
				end

				if flag then
					slot.Frame.Visible = false
					slot.Parent = frame3
				end
			end
		end

		if v25 < 10 or v25 == v22 then
			local v27

			if v25 < 10 then
				v27 = v25 or 0
			else
				v27 = 0
			end

			textLabel3 = Instance.new("TextLabel")
			textLabel3.BackgroundTransparency = 1
			textLabel3.Name = "Number"
			textLabel3.TextColor3 = textColor3
			textLabel3.TextStrokeTransparency = textStrokeTransparency
			textLabel3.TextStrokeColor3 = textStrokeColor3
			textLabel3.TextSize = textSize
			textLabel3.Text = tostring(v27)
			textLabel3.FontFace = Font.new(fontFace.Family, Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
			textLabel3.Size = UDim2.fromScale(0.4, 0.4)
			textLabel3.Visible = false
			textLabel3.Parent = textButton2
			v15[value2 + v27] = v26.Select
		end
	end

	local position = textButton2.Position
	local v27 = 0
	local parent = nil
	textButton2.DragBegin:Connect(function(udim3: UDim2)
		v16[textButton2] = true
		position = udim3
		textButton2.BorderSizePixel = 2
		v7:lock()
		v6 = false
		textButton2.ZIndex = 2
		imageLabel.ZIndex = 2
		textLabel.ZIndex = 2
		textButton2.Parent.ZIndex = 2

		if textLabel3 then
			textLabel3.ZIndex = 2
		end

		parent = textButton2.Parent

		if parent == frame5 then
			local udim4 = UDim2.new(
				0,
				textButton2.AbsolutePosition.X - frame3.AbsolutePosition.X,
				0,
				textButton2.AbsolutePosition.Y - frame3.AbsolutePosition.Y
			)
			textButton2.Parent = frame3
			textButton2.Position = udim4
			frame7 = Instance.new("Frame")
			frame7.Name = "FakeSlot"
			frame7.LayoutOrder = textButton2.LayoutOrder
			frame7.Size = textButton2.Size
			frame7.BackgroundTransparency = 1
			frame7.Parent = frame5
		end
	end)
	textButton2.DragStopped:Connect(function(p2: number, p3: number)
		if frame7 then
			frame7:Destroy()
		end

		local now = os.clock()
		textButton2.Position = position
		textButton2.Parent = parent
		textButton2.BorderSizePixel = 0
		v7:unlock()
		v6 = true
		textButton2.ZIndex = 1
		imageLabel.ZIndex = 1
		textLabel.ZIndex = 1
		parent.ZIndex = 1

		if textLabel3 then
			textLabel3.ZIndex = 1
		end

		v16[textButton2] = nil

		if not v26.Tool then
			return
		end

		if CheckBounds(frame3, p2, p3) then -- inferred equivalent call
			if v26.Index <= v22 then
				v26:MoveToInventory()
			end

			if v22 < v26.Index and now - v27 < 0.5 then
				if v13 then
					local tool = v26.Tool
					v26:Clear()
					v13:Fill(tool)
					v26:Delete()
				end

				now = 0
			end
		elseif CheckBounds(frame2, p2, p3) then -- inferred equivalent call
			local v28 = { 1e999, nil }

			for i = 1, v22 do
				local v29 = v12[i]
				local offset = GetOffset(v29.Frame, Vector2.new(p2, p3)) -- inferred equivalent call

				if offset < v28[1] then
					v28 = { offset, v29 }
				end
			end

			local v29 = v28[2]

			if v29 ~= v26 then
				v26:Swap(v29)

				if v22 < v26.Index then
					local tool = v26.Tool

					if tool then
						if IsEquipped(tool) and humanoid then -- inferred equivalent call
							humanoid:UnequipTools()

							if v18 then
								DisableActiveHopper() -- inferred equivalent call
							end
						end

						if flag then
							v26.Frame.Visible = false
							v26.Frame.Parent = frame3
						end
					else
						v26:Delete()
					end
				end
			end
		elseif v26.Index <= v22 then
			v26:MoveToInventory()
		end

		v27 = now
	end)
	textButton2.Parent = frame6
	v12[v25] = v26

	if v22 < v25 then
		UpdateScrollingFrameCanvasSize() -- inferred equivalent call

		if frame3.Visible and not flag then
			local v28 = scrollingFrame.CanvasSize.Y.Offset - scrollingFrame.AbsoluteSize.Y
			scrollingFrame.CanvasPosition = Vector2.new(0, (math.max(0, v28)))
		end
	end

	return v26
end

local function OnChildAdded(child)
	if child:IsA("Tool") or child:IsA("HopperBin") then
		local _ = child.Parent == character

		if v18 and child.Parent == character then
			DisableActiveHopper() -- inferred equivalent call
		end

		if not v19 and child.Parent == character and not v14[child] then
			local starterGear = LocalPlayer:FindFirstChild("StarterGear")

			if starterGear and starterGear:FindFirstChild(child.Name) then
				v19 = true

				for i = (v13 or MakeSlot(frame5)).Index, 1, -1 do
					local v25 = v12[i]
					local v26 = i - 1

					if v26 > 0 then
						v12[v26]:Swap(v25)
					else
						v25:Fill(child)
					end
				end

				for _, tool in pairs(character:GetChildren()) do
					if tool:IsA("Tool") and tool ~= child then
						tool.Parent = Backpack
					end
				end

				AdjustHotbarFrames()
				return
			end
		end

		local v25 = v14[child]

		if v25 then
			v25:UpdateEquipView()
		else
			local v26 = v13 or MakeSlot(frame5)
			v26:Fill(child)

			if v26.Index <= v22 and not frame3.Visible then
				AdjustHotbarFrames()
			end

			if child:IsA("HopperBin") and child.Active then
				UnequipAllTools() -- inferred equivalent call
				v18 = child
			end
		end

		Satchel.BackpackItemAdded:Fire()
	elseif child:IsA("Humanoid") and child.Parent == character then
		humanoid = child
	end
end

local function OnChildRemoved(instance)
	if not (instance:IsA("Tool") or instance:IsA("HopperBin")) then
		return
	end

	local parent = instance.Parent

	if parent == character or parent == Backpack then
		return
	end

	local v25 = v14[instance]

	if v25 then
		v25:Clear()

		if v22 < v25.Index then
			v25:Delete()
		elseif not frame3.Visible then
			AdjustHotbarFrames()
		end
	end

	if instance == v18 then
		v18 = nil
	end

	Satchel.BackpackItemRemoved:Fire()

	if isInventoryEmpty() then -- inferred equivalent call
		Satchel.BackpackEmpty:Fire()
	end
end

local function setCategorybackOnDeath()
	for _, button in ipairs(frame4:GetChildren()) do
		if not button:IsA("TextButton") then
			continue
		end

		local uiStroke = button:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			uiStroke.Enabled = tostring(button) == tostring(name)
		end
	end
end

local function OnCharacterAdded(character2)
	for i = #v12, 1, -1 do
		local v25 = v12[i]

		if v25.Tool then
			v25:Clear()
		end

		if v22 < i then
			v25:Delete()
		end
	end

	v18 = nil

	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	connections = {}
	character = character2
	table.insert(connections, character2.ChildRemoved:Connect(OnChildRemoved))
	table.insert(connections, character2.ChildAdded:Connect(OnChildAdded))

	for _, child in pairs(character2:GetChildren()) do
		OnChildAdded(child)
	end

	Backpack = LocalPlayer:WaitForChild("Backpack")
	table.insert(connections, Backpack.ChildRemoved:Connect(OnChildRemoved))
	table.insert(connections, Backpack.ChildAdded:Connect(OnChildAdded))

	for _, child in pairs(Backpack:GetChildren()) do
		OnChildAdded(child)
	end

	AdjustHotbarFrames()
	setCategorybackOnDeath()
end

local function OnInputBegan(p, flag3: boolean)
	local chatInputBarConfiguration = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
	local v25 = p.UserInputType == Enum.UserInputType.Keyboard
		and not v21
		and not chatInputBarConfiguration.IsFocused
		and (v20 or p.KeyCode.Value == value)
		and v15[p.KeyCode.Value]

	if v25 then
		v25(flag3)
	end

	local userInputType = p.UserInputType

	if
		not flag3
		and (userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch)
		and frame3.Visible
	then
		v7:deselect()
	end
end

local function OnUISChanged()
	if UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
		for i = 1, v22 do
			v12[i]:TurnNumber(false)
		end
	elseif UserInputService:GetLastInputType() == Enum.UserInputType.Keyboard then
		for i = 1, v22 do
			v12[i]:TurnNumber(true)
		end
	else
		for _, v25 in pairs(v3) do
			if UserInputService:GetLastInputType() ~= v25 then
				continue
			end

			for i = 1, v22 do
				v12[i]:TurnNumber(true)
			end

			return
		end

		for _, v25 in pairs(v4) do
			if UserInputService:GetLastInputType() ~= v25 then
				continue
			end

			for i = 1, v22 do
				v12[i]:TurnNumber(false)
			end

			return
		end
	end
end

local v25 = nil
local lastTime = nil

local function fn2() end

function unbindAllGamepadEquipActions()
	ContextActionService:UnbindAction("BackpackHasGamepadFocus")
	ContextActionService:UnbindAction("BackpackCloseInventory")
end

fn = function(_: string, p, p2)
	if p ~= Enum.UserInputState.Begin then
		return
	end

	if
		v25
		and (v25.KeyCode == Enum.KeyCode.ButtonR1 and p2.KeyCode == Enum.KeyCode.ButtonL1 or v25.KeyCode == Enum.KeyCode.ButtonL1 and p2.KeyCode == Enum.KeyCode.ButtonR1)
		and os.clock() - lastTime <= 0.06
	then
		UnequipAllTools() -- inferred equivalent call
		v25 = p2
		lastTime = os.clock()
	else
		v25 = p2
		lastTime = os.clock()
		task.delay(0.06, function()
			if v25 ~= p2 then
				return
			end

			local v26 = p2.KeyCode == Enum.KeyCode.ButtonL1 and -1 or 1

			for i = 1, v22 do
				if not v12[i]:IsEquipped() then
					continue
				end

				local v27 = v26 + i
				local v28 = false

				if v22 < v27 then
					v27 = 1
					v28 = true
				elseif v27 < 1 then
					v27 = v22
					v28 = true
				end

				local v29 = v27

				while not v12[v27].Tool do
					v27 += v26

					if v27 == v29 then
						return
					end

					if v22 < v27 then
						v27 = 1
						v28 = true
					elseif v27 < 1 then
						v27 = v22
						v28 = true
					end
				end

				if not v28 then
					v12[v27]:Select()
					return
				end

				UnequipAllTools() -- inferred equivalent call
				v24 = nil
				return
			end

			if v24 and v24.Tool then
				v24:Select()
				return
			end

			for i = v26 == -1 and (v22 or 1) or 1, v26 == -1 and 1 or v22, v26 do
				if not v12[i].Tool then
					continue
				end

				v12[i]:Select()
				break
			end
		end)
	end
end

function getGamepadSwapSlot()
	for i = 1, #v12 do
		if v12[i].Frame.BorderSizePixel > 0 then
			return v12[i]
		end
	end
end

function changeSlot(object)
	local v26 = not VRService.VREnabled or frame3.Visible

	if object.Frame == GuiService.SelectedObject and v26 then
		local gamepadSwapSlot = getGamepadSwapSlot()

		if gamepadSwapSlot then
			gamepadSwapSlot.Frame.BorderSizePixel = 0

			if gamepadSwapSlot ~= object then
				object:Swap(gamepadSwapSlot)
				textButton.SelectionImageObject.Visible = false

				if v22 < object.Index and not object.Tool then
					if GuiService.SelectedObject == object.Frame then
						GuiService.SelectedObject = gamepadSwapSlot.Frame
					end

					object:Delete()
				end

				if v22 < gamepadSwapSlot.Index and not gamepadSwapSlot.Tool then
					if GuiService.SelectedObject == gamepadSwapSlot.Frame then
						GuiService.SelectedObject = object.Frame
					end

					gamepadSwapSlot:Delete()
				end
			end
		else
			local size = object.Frame.Size
			local position = object.Frame.Position
			object.Frame:TweenSizeAndPosition(
				size + UDim2.fromOffset(10, 10),
				position - UDim2.fromOffset(5, 5),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Quad,
				0.1,
				true,
				function()
					object.Frame:TweenSizeAndPosition(
						size,
						position,
						Enum.EasingDirection.In,
						Enum.EasingStyle.Quad,
						0.1,
						true
					)
				end
			)
			object.Frame.BorderSizePixel = 3
			textButton.SelectionImageObject.Visible = true
		end
	else
		object:Select()
		textButton.SelectionImageObject.Visible = false
	end
end

function vrMoveSlotToInventory()
	if not VRService.VREnabled then
		return
	end

	local gamepadSwapSlot = getGamepadSwapSlot()

	if gamepadSwapSlot and gamepadSwapSlot.Tool then
		gamepadSwapSlot.Frame.BorderSizePixel = 0
		gamepadSwapSlot:MoveToInventory()
		textButton.SelectionImageObject.Visible = false
	end
end

function enableGamepadInventoryControl()
	local function fn3()
		if getGamepadSwapSlot() then
			local gamepadSwapSlot = getGamepadSwapSlot()

			if gamepadSwapSlot then
				gamepadSwapSlot.Frame.BorderSizePixel = 0
			end
		elseif frame3.Visible then
			v7:deselect()
		end
	end

	ContextActionService:BindAction("BackpackHasGamepadFocus", fn2, false, Enum.UserInputType.Gamepad1)
	ContextActionService:BindAction(
		"BackpackCloseInventory",
		fn3,
		false,
		Enum.KeyCode.ButtonB,
		Enum.KeyCode.ButtonStart
	)
	GuiService.SelectedObject = frame2:FindFirstChild("1")
end

function disableGamepadInventoryControl()
	unbindAllGamepadEquipActions()

	for i = 1, v22 do
		local v26 = v12[i]

		if v26 and v26.Frame then
			v26.Frame.BorderSizePixel = 0
		end
	end

	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(frame) then
		GuiService.SelectedObject = nil
	end
end

local function bindBackpackHotbarAction()
	if v20 and not v9 then
		v9 = true
		ContextActionService:BindAction("BackpackHotbarEquip", fn, false, Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1)
	end
end

local function unbindBackpackHotbarAction() -- 2 equivalent calls inferred from this helper
	disableGamepadInventoryControl()
	v9 = false
	ContextActionService:UnbindAction("BackpackHotbarEquip")
end

function gamepadDisconnected()
	flag2 = false
	disableGamepadInventoryControl()
end

function gamepadConnected()
	flag2 = true
	GuiService:AddSelectionParent("BackpackSelection", frame)

	if v17 >= 1 and v20 and not v9 then
		v9 = true
		ContextActionService:BindAction("BackpackHotbarEquip", fn, false, Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1)
	end

	if frame3.Visible then
		enableGamepadInventoryControl()
	end
end

local function OnIconChanged(flag3: boolean)
	local core = flag3 and StarterGui:GetCore("TopbarEnabled")
	v20 = core
	frame.Visible = core

	if core then
		if v17 >= 1 and v20 and not v9 then
			v9 = true
			ContextActionService:BindAction(
				"BackpackHotbarEquip",
				fn,
				false,
				Enum.KeyCode.ButtonL1,
				Enum.KeyCode.ButtonR1
			)
		end
	else
		unbindBackpackHotbarAction() -- inferred equivalent call
	end
end

local function MakeVRRoundButton(name2: string, image: string)
	local imageButton = Instance.new("ImageButton")
	imageButton.BackgroundTransparency = 1
	imageButton.Name = name2
	imageButton.Size = UDim2.fromOffset(40, 40)
	imageButton.Image = "rbxasset://textures/ui/Keyboard/close_button_background.png"
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "Icon"
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = UDim2.fromScale(0.5, 0.5)
	imageLabel.Position = UDim2.fromScale(0.25, 0.25)
	imageLabel.Image = image
	imageLabel.Parent = imageButton
	local imageLabel2 = Instance.new("ImageLabel")
	imageLabel2.BackgroundTransparency = 1
	imageLabel2.Name = "Selection"
	imageLabel2.Size = UDim2.fromScale(0.9, 0.9)
	imageLabel2.Position = UDim2.fromScale(0.05, 0.05)
	imageLabel2.Image = "rbxasset://textures/ui/Keyboard/close_button_selection.png"
	imageButton.SelectionImageObject = imageLabel2
	return imageButton, imageLabel, imageLabel2
end

frame = Instance.new("Frame")
frame.BackgroundTransparency = 1
frame.Name = "Backpack"
frame.Size = UDim2.fromScale(1, 1)
frame.Visible = false
frame.Parent = screenGui
frame2 = Instance.new("Frame")
frame2.BackgroundTransparency = 1
frame2.Name = "Hotbar"
frame2.Size = UDim2.fromScale(1, 1)
frame2.Parent = frame

for i = 1, v22 do
	local slot = MakeSlot(frame2, i)
	slot.Frame.Visible = false

	if not v13 then
		v13 = slot
	end
end

local imageLabel = Instance.new("ImageLabel")
imageLabel.BackgroundTransparency = 1
imageLabel.Name = "LeftBumper"
imageLabel.Size = UDim2.fromOffset(40, 40)
imageLabel.Position = UDim2.new(0, -imageLabel.Size.X.Offset, 0.5, -imageLabel.Size.Y.Offset / 2)
local imageLabel2 = Instance.new("ImageLabel")
imageLabel2.BackgroundTransparency = 1
imageLabel2.Name = "RightBumper"
imageLabel2.Size = UDim2.fromOffset(40, 40)
imageLabel2.Position = UDim2.new(1, 0, 0.5, -imageLabel2.Size.Y.Offset / 2)
frame3 = Instance.new("Frame")
frame3.Name = "Inventory"
frame3.Size = UDim2.fromScale(1, 1)
frame3.BackgroundTransparency = backgroundTransparency3
frame3.BackgroundColor3 = backgroundColor3
frame3.Active = true
frame3.Visible = false
frame3.Parent = frame
local uiCorner = Instance.new("UICorner")
uiCorner.Name = "Corner"
uiCorner.CornerRadius = udim
uiCorner.Parent = frame3
textButton = Instance.new("TextButton")
textButton.Name = "VRInventorySelector"
textButton.Position = UDim2.new(0, 0, 0, 0)
textButton.Size = UDim2.fromScale(1, 1)
textButton.BackgroundTransparency = 1
textButton.Text = ""
textButton.Parent = frame3
local imageLabel3 = Instance.new("ImageLabel")
imageLabel3.BackgroundTransparency = 1
imageLabel3.Name = "Selector"
imageLabel3.Size = UDim2.fromScale(1, 1)
imageLabel3.Image = "rbxasset://textures/ui/Keyboard/key_selection_9slice.png"
imageLabel3.ScaleType = Enum.ScaleType.Slice
imageLabel3.SliceCenter = Rect.new(12, 12, 52, 52)
imageLabel3.Visible = false
textButton.SelectionImageObject = imageLabel3
textButton.MouseButton1Click:Connect(function()
	vrMoveSlotToInventory()
end)
scrollingFrame = Instance.new("ScrollingFrame")
scrollingFrame.BackgroundTransparency = 1
scrollingFrame.Name = "ScrollingFrame"
scrollingFrame.Size = UDim2.fromScale(1, 1)
scrollingFrame.Selectable = false
scrollingFrame.ScrollingDirection = Enum.ScrollingDirection.Y
scrollingFrame.BorderSizePixel = 0
scrollingFrame.ScrollBarThickness = 8
scrollingFrame.ScrollBarImageColor3 = Color3.new(1, 1, 1)
scrollingFrame.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollingFrame.Parent = frame3
frame5 = Instance.new("Frame")
frame5.BackgroundTransparency = 1
frame5.Name = "UIGridFrame"
frame5.Selectable = false
frame5.Size = UDim2.new(1, -10, 1, 0)
frame5.Position = UDim2.fromOffset(5, 0)
frame5.Parent = scrollingFrame
local uiGridLayout = Instance.new("UIGridLayout")
uiGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiGridLayout.CellSize = UDim2.fromOffset(v11, v11)
uiGridLayout.CellPadding = UDim2.fromOffset(5, 5)
uiGridLayout.Parent = frame5
frame4 = Instance.new("Frame")
frame4.Name = "Inventory"
frame4.BackgroundTransparency = 1
frame4.BackgroundColor3 = backgroundColor3
frame4.Active = true
frame4.Visible = true
frame4.Parent = frame3

if v10 then
	frame4.Size = UDim2.new(0.45, 0, 0, 35)
else
	frame4.Size = UDim2.new(0.65, 0, 0, 35)
end

frame4.Position = UDim2.new(0, 5, 0, 5)
local uiListLayout = Instance.new("UIListLayout")
uiListLayout.FillDirection = Enum.FillDirection.Horizontal
uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
uiListLayout.Padding = UDim.new(0, 5)
uiListLayout.Parent = frame4

for _, v26 in ipairs({
	{ name = "All" },
	{ name = "Stone" },
	{ name = "Wool" },
	{ name = "Wood" }
}) do
	local textButton2 = Instance.new("TextButton")
	textButton2.Name = v26.name
	textButton2.BackgroundColor3 = Color3.fromRGB(25, 27, 29)
	textButton2.BorderColor3 = color
	textButton2.BorderSizePixel = 0
	textButton2.Size = UDim2.fromScale(0.23, 0.9)
	textButton2.BackgroundTransparency = backgroundTransparency4
	textButton2.Parent = frame4
	textButton2.Text = ""
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = Color3.new(1, 1, 1)
	uiStroke.Enabled = false
	uiStroke.Thickness = 1
	uiStroke.Parent = textButton2
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	local uiCorner_2 = Instance.new("UICorner")
	uiCorner_2.Parent = textButton2
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Text = v26.name
	textLabel.TextColor3 = textColor3
	textLabel.TextStrokeTransparency = textStrokeTransparency
	textLabel.TextStrokeColor3 = textStrokeColor3
	textLabel.FontFace = Font.new(fontFace.Family, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
	textLabel.TextScaled = true
	textLabel.Size = UDim2.new(1, -equipBorderSizePixel * 2, 1, -equipBorderSizePixel * 2)
	textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	textLabel.Position = UDim2.fromScale(0.5, 0.5)
	textLabel.TextWrapped = true
	textLabel.TextTruncate = Enum.TextTruncate.AtEnd
	textLabel.Parent = textButton2

	if v26.name == "All" then
		uiStroke.Enabled = true
	end

	local v27 = v26
	textButton2.MouseButton1Click:Connect(function()
		for _, button in ipairs(frame4:GetChildren()) do
			if not button:IsA("TextButton") then
				continue
			end

			local uiStroke2 = button:FindFirstChildOfClass("UIStroke")

			if uiStroke2 then
				uiStroke2.Enabled = button == textButton2
			end
		end

		name = v27.name

		for _, button in ipairs(frame5:GetChildren()) do
			if not button:IsA("TextButton") then
				continue
			end

			if v27.name == "All" then
				button.Visible = true
			elseif button:GetAttribute("Category") == v27.name then
				button.Visible = true
			else
				button.Visible = false
			end
		end
	end)
end

local vrRoundButton = MakeVRRoundButton("ScrollUpButton", "rbxasset://textures/ui/Backpack/ScrollUpArrow.png")
vrRoundButton.Size = UDim2.fromOffset(34, 34)
vrRoundButton.Position = UDim2.new(0.5, -vrRoundButton.Size.X.Offset / 2, 0, 43)
vrRoundButton.Icon.Position = vrRoundButton.Icon.Position - UDim2.fromOffset(0, 2)
vrRoundButton.MouseButton1Click:Connect(function()
	scrollingFrame.CanvasPosition = Vector2.new(
		scrollingFrame.CanvasPosition.X,
		Clamp( -- inferred equivalent call
			0,
			scrollingFrame.CanvasSize.Y.Offset - scrollingFrame.AbsoluteWindowSize.Y,
			scrollingFrame.CanvasPosition.Y - (v11 + 5)
		)
	)
end)
local vrRoundButton2 = MakeVRRoundButton("ScrollDownButton", "rbxasset://textures/ui/Backpack/ScrollUpArrow.png")
vrRoundButton2.Rotation = 180
vrRoundButton2.Icon.Position = vrRoundButton2.Icon.Position - UDim2.fromOffset(0, 2)
vrRoundButton2.Size = UDim2.fromOffset(34, 34)
vrRoundButton2.Position = UDim2.new(0.5, -vrRoundButton2.Size.X.Offset / 2, 1, -vrRoundButton2.Size.Y.Offset - 3)
vrRoundButton2.MouseButton1Click:Connect(function()
	scrollingFrame.CanvasPosition = Vector2.new(
		scrollingFrame.CanvasPosition.X,
		Clamp( -- inferred equivalent call
			0,
			scrollingFrame.CanvasSize.Y.Offset - scrollingFrame.AbsoluteWindowSize.Y,
			scrollingFrame.CanvasPosition.Y + (v11 + 5)
		)
	)
end)
scrollingFrame.Changed:Connect(function(p: string)
	if p == "AbsoluteWindowSize" or p == "CanvasPosition" or p == "CanvasSize" then
		local visible = scrollingFrame.CanvasPosition.Y ~= 0
		local visible2 = scrollingFrame.CanvasPosition.Y < scrollingFrame.CanvasSize.Y.Offset - scrollingFrame.AbsoluteWindowSize.Y
		vrRoundButton.Visible = visible
		vrRoundButton2.Visible = visible2
	end
end)
UpdateBackpackLayout()
local frame6 = Instance.new("Frame")
frame6.Name = "GamepadHintsFrame"
frame6.Size = UDim2.fromOffset(frame2.Size.X.Offset, isTenFootInterface and 95 or 60)
frame6.BackgroundTransparency = backgroundTransparency3
frame6.BackgroundColor3 = backgroundColor3
frame6.Visible = false
frame6.Parent = frame
local uiListLayout2 = Instance.new("UIListLayout")
uiListLayout2.Name = "Layout"
uiListLayout2.Padding = UDim.new(0, 25)
uiListLayout2.FillDirection = Enum.FillDirection.Horizontal
uiListLayout2.HorizontalAlignment = Enum.HorizontalAlignment.Center
uiListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout2.Parent = frame6
local uiCorner2 = Instance.new("UICorner")
uiCorner2.Name = "Corner"
uiCorner2.CornerRadius = udim
uiCorner2.Parent = frame6

local function addGamepadHint(imageForKeyCode: string, text: string)
	local frame7 = Instance.new("Frame")
	frame7.Name = "HintFrame"
	frame7.AutomaticSize = Enum.AutomaticSize.XY
	frame7.BackgroundTransparency = 1
	frame7.Parent = frame6
	local uiListLayout3 = Instance.new("UIListLayout")
	uiListLayout3.Name = "Layout"
	uiListLayout3.Padding = isTenFootInterface and UDim.new(0, 20) or UDim.new(0, 12)
	uiListLayout3.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout3.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout3.Parent = frame7
	local imageLabel4 = Instance.new("ImageLabel")
	imageLabel4.Name = "HintImage"
	imageLabel4.Size = isTenFootInterface and UDim2.fromOffset(60, 60) or UDim2.fromOffset(30, 30)
	imageLabel4.BackgroundTransparency = 1
	imageLabel4.Image = imageForKeyCode
	imageLabel4.Parent = frame7
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "HintText"
	textLabel.AutomaticSize = Enum.AutomaticSize.XY
	textLabel.FontFace = Font.new(fontFace.Family, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
	textLabel.TextSize = isTenFootInterface and 32 or 19
	textLabel.BackgroundTransparency = 1
	textLabel.Text = text
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.TextYAlignment = Enum.TextYAlignment.Center
	textLabel.TextWrapped = true
	textLabel.Parent = frame7
	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
	uiTextSizeConstraint.MaxTextSize = textLabel.TextSize
	uiTextSizeConstraint.Parent = textLabel
end

addGamepadHint(UserInputService:GetImageForKeyCode(Enum.KeyCode.ButtonX), "Remove From Hotbar")
addGamepadHint(UserInputService:GetImageForKeyCode(Enum.KeyCode.ButtonA), "Select/Swap")
addGamepadHint(UserInputService:GetImageForKeyCode(Enum.KeyCode.ButtonB), "Close Backpack")

local function resizeGamepadHintsFrame()
	frame6.Size = UDim2.new(frame2.Size.X.Scale, frame2.Size.X.Offset, 0, isTenFootInterface and 95 or 60)
	frame6.Position = UDim2.new(
		frame2.Position.X.Scale,
		frame2.Position.X.Offset,
		frame3.Position.Y.Scale,
		frame3.Position.Y.Offset - frame6.Size.Y.Offset - 5
	)
	local children = frame6:GetChildren()
	local guiObjects = {}
	local total = 0

	for _, guiObject in pairs(children) do
		if guiObject:IsA("GuiObject") then
			table.insert(guiObjects, guiObject)
		end
	end

	for i = 1, #guiObjects do
		if not guiObjects[i]:IsA("GuiObject") then
			continue
		end

		guiObjects[i].Size = UDim2.new(1, 0, 1, -5)
		guiObjects[i].Position = UDim2.new(0, 0, 0, 0)
		total += guiObjects[i].HintText.Position.X.Offset + guiObjects[i].HintText.TextBounds.X
	end

	local v26 = (frame6.AbsoluteSize.X - total) / (#guiObjects - 1)

	for i = 1, #guiObjects do
		guiObjects[i].Position = i == 1 and UDim2.new(0, 0, 0, 0)
			or UDim2.new(0, guiObjects[i - 1].Position.X.Offset + guiObjects[i - 1].Size.X.Offset + v26, 0, 0)
		guiObjects[i].Size = UDim2.new(
			0,
			guiObjects[i].HintText.Position.X.Offset + guiObjects[i].HintText.TextBounds.X,
			1,
			-5
		)
	end
end

local frame7 = Instance.new("Frame")
frame7.Name = "Search"
frame7.BackgroundColor3 = color2
frame7.BackgroundTransparency = backgroundTransparency5
frame7.Size = UDim2.new(0, 140, 0, 30)
frame7.Position = UDim2.new(1, -frame7.Size.X.Offset - 5, 0, 5)
frame7.Parent = frame3
local uiCorner3 = Instance.new("UICorner")
uiCorner3.Name = "Corner"
uiCorner3.CornerRadius = udim2
uiCorner3.Parent = frame7
local uiStroke = Instance.new("UIStroke")
uiStroke.Name = "Border"
uiStroke.Color = color3
uiStroke.Thickness = 1
uiStroke.Transparency = 0.8
uiStroke.Parent = frame7
local textBox = Instance.new("TextBox")
textBox.BackgroundTransparency = 1
textBox.Name = "TextBox"
textBox.Text = ""
textBox.TextColor3 = textColor3
textBox.TextStrokeTransparency = textStrokeTransparency
textBox.TextStrokeColor3 = textStrokeColor3
textBox.FontFace = Font.new(fontFace.Family, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
textBox.PlaceholderText = "Search"
textBox.TextColor3 = textColor3
textBox.TextTransparency = textStrokeTransparency
textBox.TextStrokeColor3 = textStrokeColor3
textBox.ClearTextOnFocus = false
textBox.TextTruncate = Enum.TextTruncate.AtEnd
textBox.TextSize = textSize
textBox.TextXAlignment = Enum.TextXAlignment.Left
textBox.TextYAlignment = Enum.TextYAlignment.Center
textBox.Size = UDim2.new(0, 104, 0, 14)
textBox.AnchorPoint = Vector2.new(0, 0.5)
textBox.Position = UDim2.new(0, 8, 0.5, 0)
textBox.ZIndex = 2
textBox.Parent = frame7
local textButton2 = Instance.new("TextButton")
textButton2.Name = "X"
textButton2.Text = ""
textButton2.Size = UDim2.fromOffset(30, 30)
textButton2.Position = UDim2.new(1, -textButton2.Size.X.Offset, 0.5, -textButton2.Size.Y.Offset / 2)
textButton2.ZIndex = 4
textButton2.Visible = false
textButton2.BackgroundTransparency = 1
textButton2.Parent = frame7
local imageButton = Instance.new("ImageButton")
imageButton.Name = "X"
imageButton.Image = "rbxasset://textures/ui/InspectMenu/x.png"
imageButton.BackgroundTransparency = 1
imageButton.Size = UDim2.new(0, frame7.Size.Y.Offset - 20, 0, frame7.Size.Y.Offset - 20)
imageButton.AnchorPoint = Vector2.new(0.5, 0.5)
imageButton.Position = UDim2.fromScale(0.5, 0.5)
imageButton.ZIndex = 1
imageButton.BorderSizePixel = 0
imageButton.Parent = textButton2

local function search()
	local v26 = {}

	for k in textBox.Text:gmatch("%S+") do
		v26[k:lower()] = true
	end

	local v27 = {}

	for i = v22 + 1, #v12 do
		local v28 = v12[i]
		table.insert(v27, { v28, (v28:CheckTerms(v26)) })
		v28.Frame.Visible = false
		v28.Frame.Parent = frame3
	end

	table.sort(v27, function(a, b)
		return a[2] > b[2]
	end)
	flag = true
	local count = 0

	for _, v28 in ipairs(v27) do
		local v29 = v28[1]

		if not (v28[2] > 0) then
			continue
		end

		v29.Frame.Visible = true
		v29.Frame.Parent = frame5
		v29.Frame.LayoutOrder = v22 + count
		count += 1
	end

	scrollingFrame.CanvasPosition = Vector2.new(0, 0)
	UpdateScrollingFrameCanvasSize() -- inferred equivalent call
	textButton2.ZIndex = 3
end

local function clearResults()
	if textButton2.ZIndex > 0 then
		flag = false

		for i = v22 + 1, #v12 do
			local v26 = v12[i]
			v26.Frame.LayoutOrder = v26.Index
			v26.Frame.Parent = frame5
			v26.Frame.Visible = true
		end

		textButton2.ZIndex = 0
	end

	UpdateScrollingFrameCanvasSize() -- inferred equivalent call
end

local function reset() -- 2 equivalent calls inferred from this helper
	clearResults()
	textBox.Text = ""
end

local function onChanged(p: string)
	if p == "Text" then
		local text = textBox.Text

		if text == "" then
			textBox.TextTransparency = textStrokeTransparency
			clearResults()
		elseif text ~= "" then
			textBox.TextTransparency = 0
			search()
		end

		textButton2.Visible = text ~= "" and text ~= ""
	end
end

local function focusLost(flag3: boolean)
	if flag3 then
		search()
	end
end

textButton2.MouseButton1Click:Connect(reset)
textBox.Changed:Connect(onChanged)
textBox.FocusLost:Connect(focusLost)
Satchel.StateChanged.Event:Connect(function(flag3: boolean)
	if not flag3 then
		reset() -- inferred equivalent call
	end
end)

v15[Enum.KeyCode.Escape.Value] = function(p)
	if p then
		reset() -- inferred equivalent call
	end
end

local function detectGamepad(p)
	if p == Enum.UserInputType.Gamepad1 and not UserInputService.VREnabled then
		frame7.Visible = false
	else
		frame7.Visible = true
	end
end

UserInputService.LastInputTypeChanged:Connect(detectGamepad)
GuiService.MenuOpened:Connect(function()
	screenGui.Enabled = false
	v7:setEnabled(false)
	v6 = false
end)
GuiService.MenuClosed:Connect(function()
	screenGui.Enabled = true
	v7:setEnabled(true)
	v6 = true
end)

local function fn3(_: string, p, _)
	if not (p == Enum.UserInputState.Begin and GuiService.SelectedObject) then
		return
	end

	for i = 1, v22 do
		if not (v12[i].Frame == GuiService.SelectedObject and v12[i].Tool) then
			continue
		end

		v12[i]:MoveToInventory()
		break
	end
end

local function openClose()
	if not next(v16) then
		frame3.Visible = not frame3.Visible
		local visible = frame3.Visible
		AdjustHotbarFrames()
		frame2.Active = not frame2.Active

		for i = 1, v22 do
			v12[i]:SetClickability(not visible)
		end
	end

	if frame3.Visible then
		if flag2 then
			if v4[UserInputService:GetLastInputType()] then
				resizeGamepadHintsFrame()
				frame6.Visible = not UserInputService.VREnabled
			end

			enableGamepadInventoryControl()
		end
	else
		if flag2 then
			frame6.Visible = false
		end

		disableGamepadInventoryControl()
	end

	if frame3.Visible then
		ContextActionService:BindAction("BackpackRemoveSlot", fn3, false, Enum.KeyCode.ButtonX)
	else
		ContextActionService:UnbindAction("BackpackRemoveSlot")
	end

	Satchel.IsOpen = frame3.Visible
	Satchel.StateChanged:Fire(frame3.Visible)
end

StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
Satchel.OpenClose = openClose

while not LocalPlayer do
	task.wait()
	LocalPlayer = Players.LocalPlayer
end

LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	OnCharacterAdded(LocalPlayer.Character)
end

UserInputService.InputBegan:Connect(OnInputBegan)
UserInputService.TextBoxFocused:Connect(function()
	v21 = true
end)
UserInputService.TextBoxFocusReleased:Connect(function()
	v21 = false
end)

v15[value] = function()
	if v18 and humanoid then
		humanoid:UnequipTools()

		if v18 then
			DisableActiveHopper() -- inferred equivalent call
		end
	end
end

UserInputService.LastInputTypeChanged:Connect(OnUISChanged)
OnUISChanged()

if UserInputService:GetGamepadConnected(Enum.UserInputType.Gamepad1) then
	gamepadConnected()
end

UserInputService.GamepadConnected:Connect(function(p)
	if p == Enum.UserInputType.Gamepad1 then
		gamepadConnected()
	end
end)
UserInputService.GamepadDisconnected:Connect(function(p)
	if p == Enum.UserInputType.Gamepad1 then
		gamepadDisconnected()
	end
end)

function Satchel.SetBackpackEnabled(_, flag3: boolean)
	v5 = flag3
end

function Satchel.IsOpened(_)
	return Satchel.IsOpen
end

function Satchel.GetBackpackEnabled(_)
	return v5
end

function Satchel.GetStateChangedEvent(_)
	return Satchel.StateChanged
end

RunService.Heartbeat:Connect(function()
	local core = v5 and StarterGui:GetCore("TopbarEnabled")
	v20 = core
	frame.Visible = core

	if core then
		if v17 >= 1 and v20 and not v9 then
			v9 = true
			ContextActionService:BindAction(
				"BackpackHotbarEquip",
				fn,
				false,
				Enum.KeyCode.ButtonL1,
				Enum.KeyCode.ButtonR1
			)
		end
	else
		unbindBackpackHotbarAction() -- inferred equivalent call
	end
end)

local function OnPreferredTransparencyChanged()
	local preferredTransparency2 = GuiService.PreferredTransparency
	backgroundTransparency3 = backgroundTransparency * preferredTransparency2
	frame3.BackgroundTransparency = backgroundTransparency3
	backgroundTransparency4 = backgroundTransparency2 * preferredTransparency2

	for _, v26 in ipairs(v12) do
		v26.Frame.BackgroundTransparency = backgroundTransparency4
	end

	backgroundTransparency5 = preferredTransparency2 * 0.2
	frame7.BackgroundTransparency = backgroundTransparency5
end

GuiService:GetPropertyChangedSignal("PreferredTransparency"):Connect(OnPreferredTransparencyChanged)
return Satchel