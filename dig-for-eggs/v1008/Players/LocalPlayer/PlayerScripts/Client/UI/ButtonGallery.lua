local Players = game:GetService("Players")
local Button = require(script.Parent:WaitForChild("Button"))
local Theme = require(script.Parent:WaitForChild("Theme"))
local class = {}
class.__index = class
local ButtonGallery = {}

local function scaledStroke(parent, color: Color3, thickness: number, value: number?) -- 2 equivalent calls inferred from this helper
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.LineJoinMode = Enum.LineJoinMode.Round
	uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	uiStroke.Thickness = thickness
	uiStroke.Transparency = value or 0
	uiStroke.Parent = parent
	return uiStroke
end

local function createRow(scrollingFrame, layoutOrder: number)
	local frame = Instance.new("Frame")
	frame.Name = `Row{layoutOrder}`
	frame.BackgroundTransparency = 1
	frame.LayoutOrder = layoutOrder
	frame.Size = UDim2.fromScale(1, 0.2)
	frame.Parent = scrollingFrame
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.Padding = UDim.new(0.025, 0)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Parent = frame
	return frame
end

local function spacer(scrollingFrame, layoutOrder: number) -- 2 equivalent calls inferred from this helper
	local frame = Instance.new("Frame")
	frame.Name = "ScrollPadding"
	frame.BackgroundTransparency = 1
	frame.LayoutOrder = layoutOrder
	frame.Size = UDim2.fromScale(1, 0.035)
	frame.Parent = scrollingFrame
	return frame
end

function class:Destroy()
	if self.Destroyed then
		return
	end

	self.Destroyed = true

	for _, button in self.Buttons do
		button:Destroy()
	end

	table.clear(self.Buttons)

	if self.ScreenGui then
		self.ScreenGui:Destroy()
	else
		self.Root:Destroy()
	end
end

function ButtonGallery.mount(screenGui)
	local screenGui2

	if screenGui == nil or screenGui:IsA("PlayerGui") then
		local parent = screenGui or Players.LocalPlayer:WaitForChild("PlayerGui")
		screenGui = Instance.new("ScreenGui")
		screenGui.Name = "UIButtonGallery"
		screenGui.DisplayOrder = 1000
		screenGui.IgnoreGuiInset = true
		screenGui.ResetOnSpawn = false
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		screenGui.Parent = parent
		screenGui2 = screenGui
	end

	assert(screenGui ~= nil, "ButtonGallery requires a GUI parent")
	local frame = Instance.new("Frame")
	frame.Name = "ButtonGallery"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = Color3.fromRGB(24, 34, 43)
	frame.BorderSizePixel = 0
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(0.76, 0.72)
	frame.Parent = screenGui
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.035, 0)
	uiCorner.Parent = frame
	scaledStroke(frame, Color3.fromRGB(0, 17, 71), 0.012) -- inferred equivalent call
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1.55
	uiAspectRatioConstraint.AspectType = Enum.AspectType.FitWithinMaxSize
	uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Width
	uiAspectRatioConstraint.Parent = frame
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "Title"
	textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	textLabel.BackgroundTransparency = 1
	textLabel.FontFace = Theme.Fonts.Bold
	textLabel.Position = UDim2.fromScale(0.45, 0.085)
	textLabel.Size = UDim2.fromScale(0.78, 0.1)
	textLabel.Text = "BUTTON FRAMEWORK"
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.TextScaled = true
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.Parent = frame
	scaledStroke(textLabel, Color3.fromRGB(0, 17, 71), 0.055) -- inferred equivalent call
	local scrollingFrame = Instance.new("ScrollingFrame")
	scrollingFrame.Name = "Variants"
	scrollingFrame.Active = true
	scrollingFrame.AnchorPoint = Vector2.new(0.5, 0)
	scrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scrollingFrame.BackgroundTransparency = 1
	scrollingFrame.BorderSizePixel = 0
	scrollingFrame.CanvasSize = UDim2.fromScale(0, 0)
	scrollingFrame.Position = UDim2.fromScale(0.5, 0.16)
	scrollingFrame.ScrollBarImageColor3 = Color3.fromRGB(0, 238, 255)
	scrollingFrame.ScrollBarThickness = 6
	scrollingFrame.Size = UDim2.fromScale(0.92, 0.79)
	scrollingFrame.Parent = frame
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.Padding = UDim.new(0.025, 0)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = scrollingFrame
	spacer(scrollingFrame, -100) -- inferred equivalent call
	local buttons = {}
	local object = setmetatable({
		Root = frame,
		ScreenGui = screenGui2,
		Buttons = buttons,
		Destroyed = false
	}, class)
	table.insert(buttons, (Button.new({
		Parent = frame,
		Name = "Close",
		Variant = "Close",
		Position = UDim2.fromScale(0.94, 0.085),
		Size = UDim2.fromScale(0.075, 0.11),
		OnActivated = function()
			class.Destroy(object)
		end
	})))
	local row = createRow(scrollingFrame, 1)

	for k, v in {
		{ Variant = "Primary", Text = "DIG" },
		{ Variant = "Secondary", Text = "SURFACE" },
		{ Variant = "Danger", Text = "DELETE" }
	} do
		table.insert(buttons, (Button.new({
			Parent = row,
			Name = v.Variant,
			Variant = v.Variant,
			Text = v.Text,
			Size = UDim2.fromScale(0.3, 0.82),
			LayoutOrder = k,
			UseAspectRatio = false
		})))
	end

	local row2 = createRow(scrollingFrame, 2)
	table.insert(buttons, (Button.new({
		Parent = row2,
		Name = "Purchase",
		Variant = "Purchase",
		Text = "342",
		Size = UDim2.fromScale(0.42, 0.72),
		LayoutOrder = 1,
		UseAspectRatio = false
	})))
	table.insert(buttons, (Button.new({
		Parent = row2,
		Name = "Icon",
		Variant = "Icon",
		Icon = Theme.Assets.SampleIcon,
		Size = UDim2.fromScale(0.12, 0.82),
		LayoutOrder = 2
	})))
	table.insert(buttons, (Button.new({
		Parent = row2,
		Name = "CloseSample",
		Variant = "Close",
		Size = UDim2.fromScale(0.12, 0.82),
		LayoutOrder = 3
	})))
	local row3 = createRow(scrollingFrame, 3)
	table.insert(buttons, (Button.new({
		Parent = row3,
		Name = "Disabled",
		Text = "DISABLED",
		Enabled = false,
		Size = UDim2.fromScale(0.3, 0.82),
		LayoutOrder = 1,
		UseAspectRatio = false
	})))
	table.insert(buttons, (Button.new({
		Parent = row3,
		Name = "Loading",
		Text = "LOAD",
		Loading = true,
		Size = UDim2.fromScale(0.3, 0.82),
		LayoutOrder = 2,
		UseAspectRatio = false
	})))
	table.insert(buttons, (Button.new({
		Parent = row3,
		Name = "Locked",
		Variant = "Secondary",
		Text = "UNLOCK",
		Locked = true,
		BadgeText = "NEW",
		Size = UDim2.fromScale(0.3, 0.82),
		LayoutOrder = 3,
		UseAspectRatio = false
	})))
	local row4 = createRow(scrollingFrame, 4)
	local v = Button.new({
		Parent = row4,
		Name = "Selected",
		Variant = "Purchase",
		Tone = "Gold",
		Text = "SELECTED",
		Toggled = true,
		Size = UDim2.fromScale(0.44, 0.78),
		LayoutOrder = 1,
		UseAspectRatio = false
	})
	v:SetIcon(nil)
	table.insert(buttons, v)
	table.insert(buttons, (Button.new({
		Parent = row4,
		Name = "Gamepad",
		Variant = "Secondary",
		Text = "ACTION",
		GamepadKeyCode = Enum.KeyCode.ButtonX,
		TouchText = "ACTION",
		Size = UDim2.fromScale(0.44, 0.78),
		LayoutOrder = 2,
		UseAspectRatio = false
	})))
	spacer(scrollingFrame, 100) -- inferred equivalent call
	return object
end

return ButtonGallery