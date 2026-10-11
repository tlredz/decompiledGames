game:GetService("UserInputService")
game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Utilities = ReplicatedStorage.Utilities
local Packages = ReplicatedStorage.Packages
local ui = ReplicatedStorage.Client.UI
local Signal = require(Packages.Signal)
local Maid = require(Utilities.Maid)
local ColorWheelUtil = require(ReplicatedStorage.Utilities.ColorWheelUtil)
local ColorPaletteUtil = require(ReplicatedStorage.Utilities.ColorPaletteUtil)
local FabricPicker = require(ReplicatedStorage.Utilities.FabricPicker)
require(ui.Common.AutomaticScrollingFrame)
require(ReplicatedStorage.Utilities.Sound)
local InputObject = require(script.InputObject)
require(ReplicatedStorage.Packages.Janitor)
require(ReplicatedStorage.Client.Controllers.NotificationController)
require(ReplicatedStorage.Client.Controllers.DataController)
require(ReplicatedStorage.Utilities.GetRemoteEvent)
require(ReplicatedStorage.Content.Item.Item)
require(ReplicatedStorage.Content.Item.Registry)
local LocalPlayer = game.Players.LocalPlayer
TweenInfo.new(0.5)
local editorTemplate = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI"):WaitForChild("Templates"):WaitForChild("Editor"):WaitForChild("EditorTemplate")
local EditorMenuUtil = {}
EditorMenuUtil.__index = EditorMenuUtil

function EditorMenuUtil:CheckRequirements(p, p2, visible)
	if not (self.Requirements[p] and self.Requirements[p][p2]) then
		return
	end

	local v = self.Requirements[p][p2]

	for k, v2 in pairs(self.Inputs[p]) do
		if table.find(v, k) then
			v2.Frame.Visible = visible
		end
	end
end

function EditorMenuUtil.CheckIfEdited(p)
	for _, input in pairs(p.Inputs) do
		for _, v in pairs(input) do
			if v:GetValue() ~= v.Default then
				return true
			end
		end
	end

	return false
end

function EditorMenuUtil:SwitchPage(currentOption: string?, p: string?)
	self.CurrentOption = currentOption

	for _, child in self.Pages:GetChildren() do
		child.Visible = child.Name == self.CurrentOption
	end

	for _, button in self.Choices:GetChildren() do
		if not button:IsA("ImageButton") then
			continue
		end

		local selected = button:FindFirstChild("Selected")
		selected.Visible = button.Name == self.CurrentOption
	end

	self.Ovre.TextLabel.Text = p or self.Title or currentOption
end

function EditorMenuUtil:SwitchSubmenuPage(p: string?)
	for _, child in self.ColorMenu.Sections:GetChildren() do
		child.Visible = child.Name == p
	end

	for _, button in self.ColorMenu.Choices:GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end

		local selected = button:FindFirstChild("Selected")
		selected.Visible = button.Name == p
	end
end

local v = { DepthOfField = "Depth of Field", ColorCorrection = "Color Correction" }

function EditorMenuUtil:ToggleColorPicker(visible: boolean, p: string, menuRef, p2)
	self.Frame.Reset.Visible = not visible

	if visible then
		self.MenuRef = menuRef
		TweenService:Create(self.ColorMenu, TweenInfo.new(p2 and 0 or 0.35, Enum.EasingStyle.Linear), {
			Position = UDim2.fromScale(0.5, 0.5)
		}):Play()
		TweenService:Create(self.MenuRef, TweenInfo.new(p2 and 0 or 0.5, Enum.EasingStyle.Linear), {
			Position = UDim2.fromScale(-1.5, 0.5)
		}):Play()
		self.Ovre.TextLabel.Text = v[self.CurrentOption] or self.CurrentOption

		if p and p ~= self.Ovre.TextLabel.Text then
			self.Ovre.TextLabel.Text = self.Ovre.TextLabel.Text .. "(" .. p .. ")"
		end
	else
		if self.MenuRef then
			TweenService:Create(self.MenuRef, TweenInfo.new(p2 and 0 or 0.5, Enum.EasingStyle.Linear), {
				Position = UDim2.fromScale(0.5, 0.5)
			}):Play()
			self.MenuRef = nil

			if self.ColoringConn then
				self.ColoringConn:Disconnect()
				self.ColoringConn = nil
			end
		end

		TweenService:Create(self.ColorMenu, TweenInfo.new(p2 and 0 or 0.45, Enum.EasingStyle.Linear), {
			Position = UDim2.fromScale(1.5, 0.5)
		}):Play()
		self.Ovre.TextLabel.Text = v[self.CurrentOption] or self.CurrentOption
		task.delay(p2 and 0.15 or 0.5, function()
			self:UnloadSubMenu()
		end)
	end

	if self.Ovre:FindFirstChild("Left") then
		self.Ovre.Left.Visible = visible
	end
end

function EditorMenuUtil:UnloadSubMenu()
	self._SubmenuMaid:DoCleaning()
	self.Loaded = false
end

function EditorMenuUtil:BuildSubMenu()
	self.Loaded = true
	self.ColorWheel = ColorWheelUtil.new()
	self.ColorWheel.Frame.Parent = self.ColorMenu.Sections
	self.ColorWheel.Frame.Visible = true
	self._SubmenuMaid:GiveTask(self.ColorWheel)
	self.ColorPaletteObject = ColorPaletteUtil.new()
	self.ColorPaletteObject.Frame.AnchorPoint = Vector2.new(0.5, 0.5)
	self.ColorPaletteObject.Frame.Position = UDim2.fromScale(0.5, 0.5)
	self.ColorPaletteObject.Frame.Size = UDim2.fromScale(1, 1.05)
	self.ColorPaletteObject.Frame.Parent = self.ColorMenu.Sections
	self.ColorPaletteObject.ColorUsed:Connect(function(p)
		self.ColorWheel:ApplyColor(p)
	end)
	self._SubmenuMaid:GiveTask(self.ColorPaletteObject)
	self.FabricPickerObject = FabricPicker.new()
	self.FabricPickerObject.Frame.Parent = self.ColorMenu.Sections
	self._SubmenuMaid:GiveTask(self.FabricPickerObject)
	self:SwitchSubmenuPage("ColorWheel")
end

function EditorMenuUtil:RequestColor(object, p, p2, flag: boolean)
	if not self.Loaded then
		self:BuildSubMenu()
	end

	self.ColorMenu.Choices.Fabrics.Visible = p2.AllowFabrics or false

	if p then
		self.ColorWheel:ApplyColor(p.BackgroundColor3)
	end

	self:ToggleColorPicker(true, p2.Name, self.Sections, flag)
	self.ColoringConn = self.ColorWheel.ColorChangedEvent:Connect(function(p3)
		object:SetValue(p3, true)
	end)
	self.FabricConn = self.FabricPickerObject.FabricSelectedEvent:Connect(function(p3)
		object:SetValue(p3, true)
	end)
end

function EditorMenuUtil:_Load()
	local template = self.Sections.Choices.Template
	local pageTemplate = self.Pages.PageTemplate
	self.Inputs = {}
	local viewportSize = workspace.CurrentCamera.ViewportSize
	math.min(viewportSize.X, viewportSize.Y)
	local v2 = nil

	for k, v3 in pairs(self.Config) do
		if v3.Default then
			v2 = k
		end

		local clone = template:Clone()
		clone.Name = v3.Alias or k

		if v3.Icon then
			clone.Icon.Image = v3.Icon
		elseif v3.ButtonText then
			clone.TextLabel.Text = v3.ButtonText
			clone.Image = "rbxassetid://131228001798512"
			clone.ScaleType = Enum.ScaleType.Stretch
			local selected = clone:FindFirstChild("Selected")
			selected.Image = "rbxassetid://96237872169064"
			clone.Icon.Visible = false
		end

		local v4 = k
		local v5 = v3
		clone.Activated:Connect(function()
			_G.Sounds.Click:Play()
			self:SwitchPage(v4, v5.Alias)
		end)
		clone.LayoutOrder = v3.LayoutOrder

		if v3.IconSize then
			clone.Icon.Size = v3.IconSize
		end

		if v3.ButtonSize then
			clone.Size = v3.ButtonSize
		end

		clone.Parent = self.Choices
		clone.Visible = true
		local v6 = tostring(k)
		self.Inputs[v6] = {}
		local clone2 = pageTemplate:Clone()

		for k2, property in pairs(v3.Properties) do
			local v7 = InputObject.new(property)
			v7:SetName(property.Alias or k2)
			v7.Frame.Name = k2
			v7.Frame.LayoutOrder = property.LayoutOrder or 1
			v7.Frame.Size = UDim2.new(1, -12, 0.296, 0)

			if property.Requirement then
				if not self.Requirements[k] then
					self.Requirements[k] = {}
				end

				if not self.Requirements[k][property.Requirement] then
					self.Requirements[k][property.Requirement] = {}
				end

				table.insert(self.Requirements[k][property.Requirement], k2)
			end

			v7.Frame.Parent = clone2
			local v8 = k
			local v9 = k2
			local v10 = property
			v7.Changed:Connect(function(p)
				self.ValueChanged:Fire(v8, v9, p)

				if v10.Type == "Toggle" then
					self:CheckRequirements(v8, v9, p)
				end
			end)

			if v7.RequestColorMenu then
				local name = k2
				local v11 = property
				v7.RequestColorMenu:Connect(function(p, _)
					self:RequestColor(v7, p, {
						Name = name,
						AllowFabrics = v11.AllowFabrics or false
					})
				end)
			end

			local v11 = tostring(k2)
			self.Inputs[v6][v11] = v7
		end

		if v3.Type == "PlayerList" then
			warn("Making list!")
		end

		clone2.Name = k
		clone2.Parent = self.Pages
	end

	if v2 then
		self:SwitchPage(v2)
	end

	self.Ovre.Left.Activated:Connect(function()
		self:ToggleColorPicker(false)
	end)

	for _, button in self.ColorMenu.Choices:GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end

		local v3 = button
		button.Activated:Connect(function()
			self:SwitchSubmenuPage(v3.Name)
		end)
	end
end

function EditorMenuUtil.GetPageData(_, _)
	return {}
end

function EditorMenuUtil.RestorePreviousSettings(p)
	for k, input in pairs(p.Inputs) do
		for k2, v2 in pairs(input) do
			if v2:GetValue() ~= v2.Default then
				p.ValueChanged:Fire(k, k2, v2:GetValue())
			end
		end
	end
end

function EditorMenuUtil:SetTitle(title: string)
	self.Title = title
	self.Ovre.TextLabel.Text = self.Title
end

function EditorMenuUtil:Destroy()
	self._SubmenuMaid:Destroy()
	self._maid:Destroy()
end

function EditorMenuUtil.new(config)
	local self = setmetatable({}, EditorMenuUtil)
	self.Config = config
	self._maid = Maid.new()
	self._SubmenuMaid = Maid.new()
	self.Requirements = {}
	self.ValueChanged = Signal.new()
	self._maid:GiveTask(self.ValueChanged)
	local clone = editorTemplate:Clone()
	self._maid:GiveTask(clone)
	self.Frame = clone
	self.Frame.Name = "Editor"
	self.ColorMenu = self.Frame:WaitForChild("Menu"):WaitForChild("ColorMenu")
	self.Ovre = self.Frame:WaitForChild("Ovre")
	self.Sections = self.Frame:WaitForChild("Menu"):WaitForChild("Sections")
	self.Choices = self.Sections:WaitForChild("Choices")
	self.Pages = self.Sections:WaitForChild("Pages")
	self:_Load()
	self.Edits = {}
	self.Hidden = true
	self.Frame.AnchorPoint = self.Hidden and Vector2.new(1, 0.5) or Vector2.new(0, 0.5)
	return self
end

return EditorMenuUtil