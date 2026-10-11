local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ContextActionService = game:GetService("ContextActionService")
local Menu = require(script.Parent.Parent.Menu)
local Selection = require(script.Parent.Parent.Menu.Selection)
local Style = require(script.Parent.Style)
local Dock = require(script.Parent.Dock)
local PopupCursor = require(script.Parent.Parent.PopupCursor)
local Drawer = {}
Drawer.__index = Drawer
local udim = UDim2.fromScale(0.99, 0.5)
local udim2 = UDim2.fromScale(1.65, 0.5)

function Drawer.new(name, text)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = name
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = 45
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Enabled = false
	PopupCursor.attach(screenGui)
	screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local frame = Style.frame(screenGui, "Drawer", udim2, UDim2.new(0.22, 150, 0.32, 90), 10)
	frame.AnchorPoint = Vector2.new(1, 0.5)
	frame.Active = true
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	local fitWithinMaxSize = Enum.AspectType.FitWithinMaxSize
	uiAspectRatioConstraint.AspectRatio = 1.18
	uiAspectRatioConstraint.AspectType = fitWithinMaxSize
	uiAspectRatioConstraint.Parent = frame
	Style.panel({
		Parent = frame,
		Name = "Shell",
		Position = UDim2.fromScale(0.5, 0.43),
		Size = UDim2.fromScale(1, 0.86),
		ZIndex = 10
	}, "Dark")
	local panel = Style.panel({
		Parent = frame,
		Name = "Header",
		Position = UDim2.fromScale(0.5, 0.08),
		Size = UDim2.fromScale(0.994, 0.16),
		ZIndex = 14
	}, "Header")
	local label = Style.label({
		Parent = panel.Content,
		Name = "Title",
		Text = text,
		Position = UDim2.fromScale(0.025, 0.12),
		Size = UDim2.fromScale(0.53, 0.76),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 20
	})
	local object = setmetatable({
		Gui = screenGui,
		Root = frame,
		Header = panel.Content,
		Title = label,
		Body = Style.frame(frame, "Body", UDim2.fromScale(0.035, 0.19), UDim2.fromScale(0.93, 0.63), 16),
		Footer = Style.frame(frame, "Footer", UDim2.fromScale(0.015, 0.885), UDim2.fromScale(0.97, 0.115), 20),
		IsOpen = false,
		Dismissible = true,
		AllowsWorldInput = true,
		Revision = 0
	}, Drawer)
	object.Close = Style.button({
		Parent = frame,
		Name = "SlideClose",
		Variant = "Close",
		Text = ">",
		Tone = "Red",
		Position = UDim2.fromScale(-0.075, 0.43),
		Size = UDim2.fromScale(0.13, 0.17),
		AspectRatio = 1,
		ZIndex = 25,
		GamepadKeyCode = Enum.KeyCode.ButtonB,
		OnActivated = function()
			object:Hide()
		end
	}, "Red")
	object.Selection = Selection.new(screenGui, object.Close.Root)
	ContextActionService:BindActionAtPriority(name .. "Close", function(_, p)
		if not object.IsOpen then
			return Enum.ContextActionResult.Pass
		end

		if p == Enum.UserInputState.Begin then
			object:Hide()
		end

		return Enum.ContextActionResult.Sink
	end, false, 3000, Enum.KeyCode.ButtonB)
	return object
end

function Drawer:Show()
	if self.IsOpen then
		return true
	end

	if not Menu.acquire(self) then
		return false
	end

	self.Revision += 1
	local gui = self.Gui
	self.IsOpen = true
	gui.Enabled = true
	Dock.setDrawerVisible(self, true)

	if self.Animation then
		self.Animation:Cancel()
	end

	self.Animation = TweenService:Create(
		self.Root,
		TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{ Position = udim }
	)
	self.Animation:Play()
	self:Select(self.Close.Root)
	return true
end

function Drawer:Hide()
	if not self.IsOpen then
		return
	end

	local revision2 = self.Revision + 1
	self.IsOpen = false
	self.Revision = revision2
	local revision = self.Revision
	Menu.release(self)
	self.Selection:Clear()

	if self.Animation then
		self.Animation:Cancel()
	end

	self.Animation = TweenService:Create(
		self.Root,
		TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
		{ Position = udim2 }
	)
	self.Animation:Play()
	task.delay(0.24, function()
		if self.Revision ~= revision then
			return
		end

		self.Gui.Enabled = false
		Dock.setDrawerVisible(self, false)
	end)
end

function Drawer:Select(p)
	if self.IsOpen then
		self.Selection:Select(p)
	end
end

return Drawer