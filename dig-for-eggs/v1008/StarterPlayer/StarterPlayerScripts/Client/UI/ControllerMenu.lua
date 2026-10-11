local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local Button = require(script.Parent.Button)
local Menu = require(script.Parent.Menu)
local HudButtons = require(script.Parent.HudButtons)
local InputMode = require(script.Parent.InputMode)
local GuideTargets = require(script.Parent.GuideTargets)
local View = require(script.View)
local ControllerMenu = {}
local v = {}
local v2 = nil
local flag = false

local function available(p) -- 3 equivalent calls inferred from this helper
	return p ~= nil and p.Root.Parent ~= nil and p.Root.Visible and p.Root.Interactable
end

local function resolve(p)
	if p == "Travel" then
		p = available(v.Surface) and "Surface" or "DigSite" -- inferred equivalent call
	end

	return v[p], p
end

local function blocked() -- 2 equivalent calls inferred from this helper
	return GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() ~= nil or GuideTargets.isFocused()
end

local function activate(p)
	if
		not (v2 and v2.IsOpen)
		or GuiService.MenuIsOpen
		or UserInputService:GetFocusedTextBox() ~= nil
		or GuideTargets.isFocused()
	then
		return
	end

	if p == "Travel" then
		p = available(v.Surface) and "Surface" or "DigSite" -- inferred equivalent call
	end

	local v3 = v[p]

	if not available(v3) then -- inferred equivalent call
		return
	end

	v2:Hide()
	v3:Activate("Gamepad")
end

local function render(name) -- 1 equivalent call inferred from this helper
	local v3, v4 = View.create(v2, resolve, available, activate)
	local v5 = name and v3[name]
	local v6 = v2
	local v7

	if v5 and v5.Root.Selectable then
		v7 = v5.Root
	else
		v7 = v4 or v2.Close.Root
	end

	v6:Select(v7)
end

function ControllerMenu.refresh()
	if not (v2 and v2.IsOpen) then
		return
	end

	local selectedObject = GuiService.SelectedObject
	local name

	if selectedObject and selectedObject:IsDescendantOf(v2.Body) then
		name = selectedObject.Name
	end

	if not v2:Show("QUICK MENU", InputMode.getGamepadGlyph(Enum.KeyCode.ButtonL2), "Blue", View.Geometry) then
		return
	end

	render(name) -- inferred equivalent call
end

function ControllerMenu.register(p, p2)
	v[p] = p2
	p2.Root.Destroying:Connect(function()
		if v[p] == p2 then
			v[p] = nil
			ControllerMenu.refresh()
		end
	end)
	ControllerMenu.refresh()
end

function ControllerMenu.start()
	if flag then
		return
	end

	flag = true
	v2 = Menu.new({
		Name = "ControllerQuickMenu",
		Title = "QUICK MENU",
		Icon = "",
		HeaderTone = "Blue",
		DisplayOrder = 65
	})
	v2.Root.SelectionGroup = true

	for _, v3 in {
		"SelectionBehaviorUp",
		"SelectionBehaviorDown",
		"SelectionBehaviorLeft",
		"SelectionBehaviorRight"
	} do
		v2.Root[v3] = Enum.SelectionBehavior.Stop
	end

	local function toggle()
		if blocked() then -- inferred equivalent call
			return
		end

		if v2.IsOpen then
			v2:Hide()
		elseif v2:Show("QUICK MENU", InputMode.getGamepadGlyph(Enum.KeyCode.ButtonL2), "Blue", View.Geometry) then
			local _, v3 = View.create(v2, resolve, available, activate)
			v2:Select(v3 or v2.Close.Root)
		end
	end

	local v3 = Button.new({
		Parent = HudButtons.getContainer(Players.LocalPlayer:WaitForChild("PlayerGui")),
		Name = "ControllerMenu",
		Text = "MENU",
		Tone = "Purple",
		AnchorPoint = Vector2.zero,
		LayoutOrder = 6,
		Size = HudButtons.ButtonSize,
		AspectRatio = 3,
		GamepadKeyCode = Enum.KeyCode.ButtonL2,
		OnActivated = toggle
	})
	HudButtons.applyStyle(v3)

	local function refreshInput() -- 1 equivalent call inferred from this helper
		local v4 = InputMode.get() == Enum.PreferredInput.Gamepad
		v3:SetVisible(v4)

		if not v4 then
			v2:Hide()
		end
	end

	InputMode.Changed:Connect(refreshInput)
	UserInputService.GamepadDisconnected:Connect(function()
		v2:Hide()
	end)
	refreshInput() -- inferred equivalent call
	ContextActionService:BindActionAtPriority("ControllerQuickMenu", function(_, p)
		if blocked() then -- inferred equivalent call
			return Enum.ContextActionResult.Pass
		end

		if p == Enum.UserInputState.Begin then
			toggle()
		end

		return Enum.ContextActionResult.Sink
	end, false, 4000, Enum.KeyCode.ButtonL2)
	ContextActionService:BindActionAtPriority("MenuWorldControls", function(_, p)
		if p == Enum.UserInputState.End or p == Enum.UserInputState.Cancel then
			return Enum.ContextActionResult.Pass
		end

		if Menu.blocksWorldInput() then
			return Enum.ContextActionResult.Sink
		end

		return Enum.ContextActionResult.Pass
	end, false, 2500, Enum.KeyCode.ButtonR2, Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonY, Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1)
end

return ControllerMenu