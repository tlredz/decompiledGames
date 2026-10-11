local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Client = ReplicatedStorage.Client
local Utilities = ReplicatedStorage.Utilities
local Packages = ReplicatedStorage.Packages
local DataController = require(Client.Controllers.DataController)
local NotificationController = require(Client.Controllers.NotificationController)
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local GetRemoteFunction = require(Utilities.GetRemoteFunction)
local Janitor = require(Packages.Janitor)
local Signal = require(Packages.Signal)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local Registry = require(ReplicatedStorage.Content.PaletteSlot.Registry)
local DefaultPalette = require(script.DefaultPalette)
local LocalPlayer = Players.LocalPlayer
local ColorPalette = ReplicatedStorage.Assets.UI.Templates.ColorPicker.ColorPalette
local Palette = ColorPalette.Palette
local Template = ColorPalette.Template
local PaletteSaveTemplate = ColorPalette.PaletteSaveTemplate
local remoteEvent = GetRemoteEvent("ColorPaletteEvent")
local remoteFunction = GetRemoteFunction("ColorPaletteFunction")
GetRemoteFunction("GetShareCode")
local ColorPaletteUtil = {}
ColorPaletteUtil.__index = ColorPaletteUtil
local count = 0

for _, _ in pairs(Registry:GetAll()) do
	count += 1
end

function ColorPaletteUtil:_cleanup()
	for _, colorButton in self.ColorButtons do
		colorButton:Destroy()
	end

	table.clear(self.ColorButtons)
end

function ColorPaletteUtil:_populate(list)
	self:_cleanup()

	for i, name in ipairs(list) do
		local clone = Template:Clone()
		clone.Name = name
		clone.ImageColor3 = Color3.fromHex(name)
		clone.LayoutOrder = i
		clone.Parent = self.Colors
		clone.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })
			local imageColor3 = clone.ImageColor3
			self.ColorUsed:Fire(imageColor3, clone)
		end)
		table.insert(self.ColorButtons, clone)
	end
end

function ColorPaletteUtil:SwapPalette(currentPalette: string?)
	if currentPalette and currentPalette ~= "Default" then
		local savedPalette = DataController:WaitForMyReplica().Data.ColorPalettes.SavedPalettes[currentPalette]
		self.Topbar.Dropdown.TextLabel.Text = savedPalette.Name
		self.CurrentPalette = currentPalette
		self:_populate(savedPalette.Palette)
		remoteEvent:FireServer("SwapPalette", currentPalette)
		self.Topbar.Buttons.Edit.Visible = self.CanEdit and true or false
	else
		self.Topbar.Dropdown.TextLabel.Text = "Default"
		self.CurrentPalette = "Default"
		self:_populate(DefaultPalette)
		remoteEvent:FireServer("SwapPalette", "Default")
		self.Topbar.Buttons.Edit.Visible = false
	end

	self.PaletteSwapped:Fire(currentPalette)
end

function ColorPaletteUtil:_SetupButtons()
	self.Janitor:Add(self.Topbar.Dropdown.Activated:Connect(function()
		self.Topbar.Palettes.Visible = not self.Topbar.Palettes.Visible
	end), "Disconnect")
	self.Janitor:Add(self.Topbar.Buttons.Rename.Activated:Connect(function()
		if self.CurrentPalette == "Default" then
			NotificationController:Notify("You can't edit this color palette!")
			return
		end

		self.Frame.Actions.Visible = true

		for _, colorButton in self.ColorButtons do
			colorButton.Edit.Visible = false
		end
	end), "Disconnect")
	self.Janitor:Add(self.Topbar.Buttons.Share.Activated:Connect(function()
		NotificationController:Notify("Coming soon!")
	end), "Disconnect")
	self.Janitor:Add(self.Topbar.Palettes.ScrollingFrame.Default.Activated:Connect(function()
		self.CurrentPalette = "Default"
		self.Topbar.Palettes.Visible = false
		self:SwapPalette()
	end), "Disconnect")
	self.Janitor:Add(self.Topbar.Palettes.ScrollingFrame.Create.Activated:Connect(function()
		local v = DataController:WaitForMyReplica()

		if #v.Data.ColorPalettes.SavedPalettes >= #v.Data.ColorPalettes.UnlockedSlots then
			if not table.find(v.Data.ColorPalettes.UnlockedSlots, "Robux-4") then
				NotificationController:Notify("No Palette Slot Available")
				local MarketplaceService = game:GetService("MarketplaceService")
				MarketplaceService:PromptProductPurchase(LocalPlayer, 3568779572)
			end
		else
			local v2, v3 = remoteFunction:InvokeServer("Create", self.CurrentPalette)

			if v2 then
				warn(v2, v3)
				self.Topbar.Palettes.Visible = false
			end
		end
	end), "Disconnect")
	self.Janitor:Add(self.Frame.ImportPalette.Confirm.Activated:Connect(function()
		self.Frame.ImportPalette.Visible = false
		self.Prompt:Fire("Import", self.Frame.ImportPalette.TextBox.Text)
	end), "Disconnect")
	self.Janitor:Add(self.Frame.ImportPalette.Close.Activated:Connect(function()
		self.Frame.ImportPalette.Visible = false
	end), "Disconnect")
	self.Janitor:Add(self.Frame.Actions.Confirm.Activated:Connect(function()
		if self.CurrentPalette == "Default" then
			return
		end

		task.wait(0.05)
		local text = self.Frame.Actions.TextBox.Text
		remoteEvent:FireServer("Rename", self.CurrentPalette, text)

		for _, colorButton in self.ColorButtons do
			colorButton.Edit.Visible = true
		end

		self.Frame.Actions.Visible = false
	end), "Disconnect")
	self.Janitor:Add(self.Frame.Actions.Delete.Activated:Connect(function()
		self.Prompt:Fire("Delete", self.CurrentPalette)
		self.Frame.Actions.Visible = false
	end), "Disconnect")
	self.Janitor:Add(self.Frame.Actions.Close.Activated:Connect(function()
		self.Frame.Actions.Visible = false

		for _, colorButton in self.ColorButtons do
			colorButton.Edit.Visible = true
		end
	end), "Disconnect")
end

function ColorPaletteUtil:_BootReplica()
	local v = DataController:WaitForMyReplica()
	self:_BootSaves(v)
	self:SwapPalette(v.Data.ColorPalettes.Selected)
	self.Janitor:Add(v:ListenToArrayInsert({ "ColorPalettes", "SavedPalettes" }, function(p, _)
		self:UpdateSaves(v)
		self:SwapPalette(p)
	end), "Disconnect")
	self.Janitor:Add(v:ListenToArrayRemove({ "ColorPalettes", "SavedPalettes" }, function(p, _)
		if p == self.CurrentPalette then
			self:SwapPalette()
		end

		self:UpdateSaves(v)
	end), "Disconnect")
	self.Janitor:Add(v:ListenToChange({ "ColorPalettes", "SavedPalettes" }, function()
		self:UpdateSaves(v)
	end), "Disconnect")
end

function ColorPaletteUtil:UpdateSaves(p)
	local function clearOld() -- 1 equivalent call inferred from this helper
		for _, dropDownVisual in self.DropDownVisuals do
			dropDownVisual:Destroy()
		end
	end

	local function populate(layoutOrder: number, savedPalette)
		local clone = PaletteSaveTemplate:Clone()
		clone.TextLabel.Text = savedPalette.Name
		clone.LayoutOrder = layoutOrder
		clone.Parent = self.Topbar.Palettes.ScrollingFrame
		clone.Activated:Connect(function()
			self.Topbar.Palettes.Visible = false
			self:SwapPalette(layoutOrder)
		end)

		if layoutOrder == self.CurrentPalette then
			self.Topbar.Dropdown.TextLabel.Text = savedPalette.Name
		end

		table.insert(self.DropDownVisuals, clone)
	end

	clearOld() -- inferred equivalent call
	local savedPalettes = p.Data.ColorPalettes.SavedPalettes

	for i, savedPalette in ipairs(savedPalettes) do
		populate(i, savedPalette)
	end

	self.Topbar.Palettes.ScrollingFrame.Create.Visible = #savedPalettes < count
end

function ColorPaletteUtil:_BootSaves(p)
	self:UpdateSaves(p)
end

function ColorPaletteUtil:ToggleEditMode(editMode)
	self.EditMode = editMode

	for _, colorButton in self.ColorButtons do
		colorButton.Edit.Visible = self.EditMode
	end

	self.Topbar.Buttons.Edit.TextLabel.Text = editMode and "Done" or "Edit"
	self.Topbar.Buttons.Edit.Image = editMode and "rbxassetid://115980669479924" or "rbxassetid://131228001798512"
	self.Topbar.Buttons.Edit.TextLabel.UIStroke.Color = editMode and Color3.fromRGB(66, 66, 66)
		or Color3.fromRGB(254, 74, 215)
	self.Topbar.Buttons.Edit.TextLabel.UIGradient.Enabled = not editMode
	self.Topbar.Buttons.Rename.Visible = editMode and true or false
end

function ColorPaletteUtil:Destroy()
	self.Janitor:Destroy()
end

function ColorPaletteUtil.new()
	local object = setmetatable({}, ColorPaletteUtil)
	object.Janitor = Janitor.new()
	object.ColorUsed = Signal.new()
	object.Janitor:Add(object.ColorUsed)
	object.PaletteSwapped = Signal.new()
	object.Janitor:Add(object.PaletteSwapped)
	object.Prompt = Signal.new()
	object.Janitor:Add(object.Prompt)
	object.Frame = Palette:Clone()
	object.Janitor:Add(object.Frame)
	object.Topbar = object.Frame:WaitForChild("Topbar")
	object.Colors = object.Frame:WaitForChild("Colors")
	object.CurrentPalette = "Default"
	object.ColorButtons = {}
	object.DropDownVisuals = {}
	object:_SetupButtons()
	task.spawn(function()
		object:_BootReplica()
	end)
	return object
end

return ColorPaletteUtil