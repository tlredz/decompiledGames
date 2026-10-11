local GuiService = game:GetService("GuiService")
local Theme = require(script.Parent:WaitForChild("Theme"))
local Animator = require(script:WaitForChild("Animator"))
local InputHint = require(script:WaitForChild("InputHint"))
local View = require(script:WaitForChild("View"))
local Audio = require(script.Parent.Parent.Audio)
local Button = {}
Button.__index = Button

local function addConnection(object, p) -- 11 equivalent calls inferred from this helper
	table.insert(object._connections, p)
	return p
end

local function inputSource(p)
	if p == nil then
		return "Programmatic"
	end

	if p.UserInputType == Enum.UserInputType.Touch then
		return "Touch"
	end

	if p.UserInputType == Enum.UserInputType.MouseButton1 then
		return "Pointer"
	end

	if p.UserInputType.Name:find("Gamepad") or p.KeyCode == Enum.KeyCode.ButtonA then
		return "Gamepad"
	end

	return "Keyboard"
end

local function isPressInput(pressedInput)
	return pressedInput.UserInputType == Enum.UserInputType.MouseButton1
		or pressedInput.UserInputType == Enum.UserInputType.Touch
		or pressedInput.KeyCode == Enum.KeyCode.ButtonA
		or pressedInput.KeyCode == Enum.KeyCode.Return
		or pressedInput.KeyCode == Enum.KeyCode.Space
end

local function clearPressConnection(p) -- 3 equivalent calls inferred from this helper
	if p._pressConnection then
		p._pressConnection:Disconnect()
		p._pressConnection = nil
	end

	p._pressedInput = nil
end

local function refreshSelection(data) -- 4 equivalent calls inferred from this helper
	local visible = data._selectable and data._enabled and not data._loading and data.Root.Visible
	data.Root.Interactable = data._enabled and not data._loading
	data.Root.Selectable = visible

	if not visible and GuiService.SelectedObject == data.Root then
		GuiService.SelectedObject = nil
	end
end

local function refreshAnimation(data)
	data._animator:SetState({
		Enabled = data._enabled,
		Loading = data._loading,
		Locked = data._locked,
		Pressed = data._pressed,
		Hovered = data._hovered,
		Focused = data._focused,
		Toggled = data._toggled
	})
end

local function refreshOverrideText(data) -- 5 equivalent calls inferred from this helper
	if data._loading then
		return
	end

	local inputHint = data._inputHint
	local v

	if data._locked then
		v = data._lockedText
	end

	inputHint:SetOverrideText(v)
end

local function releasePress(p) -- 7 equivalent calls inferred from this helper
	clearPressConnection(p) -- inferred equivalent call

	if not p._pressed then
		return
	end

	p._pressed = false
	refreshAnimation(p)
end

local function beginPress(object, pressedInput)
	if object._destroyed or not object._enabled or object._loading or not isPressInput(pressedInput) then
		return
	end

	clearPressConnection(object) -- inferred equivalent call
	object._pressedInput = pressedInput
	object._pressed = true
	refreshAnimation(object)
	object._pressConnection = pressedInput.Changed:Connect(function(p)
		if p == "UserInputState" and pressedInput.UserInputState == Enum.UserInputState.End then
			releasePress(object) -- inferred equivalent call
		end
	end)
end

local function applyVariant(data)
	local recipe = Theme.getRecipe(data._variant)
	local tone = Theme.getTone(data._toneOverride or recipe.Tone)
	View.applyStyle(data._refs, recipe, tone)

	if not data._textExplicit then
		data._inputHint:SetBaseText(recipe.DefaultText)
	end

	if not data._iconExplicit then
		local setIcon = View.setIcon
		local refs = data._refs
		local v

		if data._variant == "Purchase" then
			v = Theme.Assets.Robux
		end

		setIcon(refs, v)
	end

	data._inputHint:Refresh()
	refreshAnimation(data)
end

local function startLoadingText(state)
	state._loadingToken += 1
	local loadingToken = state._loadingToken

	if state._loading then
		task.spawn(function()
			local v = 0

			while not state._destroyed and state._loading and state._loadingToken == loadingToken do
				state._inputHint:SetOverrideText(state._loadingText .. string.rep(".", v))
				v = (v + 1) % 4
				task.wait(0.32)
			end
		end)
		return
	end

	refreshOverrideText(state) -- inferred equivalent call
end

local function destroyInternal(state, flag: boolean)
	if state._destroyed then
		return
	end

	state._destroyed = true
	state._loadingToken += 1
	clearPressConnection(state) -- inferred equivalent call

	for _, connection in state._connections do
		connection:Disconnect()
	end

	table.clear(state._connections)
	state._inputHint:Destroy()
	state._animator:Destroy()
	state._event:Destroy()

	if flag then
		View.destroy(state._refs)
	elseif state._refs.Aspect.Parent == nil then
		state._refs.Aspect:Destroy()
	end
end

function Button.new(instance)
	assert(instance.Parent ~= nil, "Button.new requires Parent")
	local variant = instance.Variant or "Primary"
	local recipe = Theme.getRecipe(variant)
	local create = View.create
	local v = {
		Parent = instance.Parent,
		Name = instance.Name,
		Size = 0,
		Position = 0,
		AnchorPoint = 0,
		LayoutOrder = 0,
		SelectionOrder = 0,
		ZIndex = 0,
		Visible = 0,
		AspectRatio = 0,
		UseAspectRatio = 0,
		GroupIconWithText = 0,
		IconTextGap = 0,
		TextXAlignment = 0
	}
	local size = instance.Size

	if not size then
		if recipe.Shape == "Square" then
			size = Theme.Button.DefaultSquareSize
		else
			size = Theme.Button.DefaultSize
		end
	end

	v.Size = size
	v.Position = instance.Position
	v.AnchorPoint = instance.AnchorPoint
	v.LayoutOrder = instance.LayoutOrder
	v.SelectionOrder = instance.SelectionOrder
	v.ZIndex = instance.ZIndex
	v.Visible = instance.Visible
	v.AspectRatio = instance.AspectRatio
	v.UseAspectRatio = instance.UseAspectRatio
	v.GroupIconWithText = instance.GroupIconWithText
	v.IconTextGap = instance.IconTextGap
	v.TextXAlignment = instance.TextXAlignment
	local refs = create(v)
	local bindableEvent = Instance.new("BindableEvent")
	bindableEvent.Name = "Activated"
	local text = instance.Text or recipe.DefaultText
	local inputHint = InputHint.new(refs, text, {
		GamepadKeyCode = instance.GamepadKeyCode,
		KeyboardKeyCode = instance.KeyboardKeyCode,
		KeyboardText = instance.KeyboardText,
		TouchText = instance.TouchText
	})
	local object = setmetatable({
		Root = refs.Root,
		Instance = refs.Root,
		Activated = bindableEvent.Event,
		_refs = refs,
		_animator = Animator.new(refs),
		_inputHint = inputHint,
		_event = bindableEvent,
		_connections = {},
		_pressConnection = nil,
		_pressedInput = nil,
		_variant = variant,
		_toneOverride = instance.Tone,
		_textExplicit = instance.Text ~= nil,
		_iconExplicit = instance.Icon ~= nil,
		_enabled = instance.Enabled == nil or instance.Enabled,
		_loading = instance.Loading == true,
		_locked = instance.Locked == true,
		_toggled = instance.Toggled == true,
		_hovered = false,
		_pressed = false,
		_focused = false,
		_selectable = instance.Selectable == nil or instance.Selectable,
		_destroyed = false,
		_loadingToken = 0,
		_loadingText = instance.LoadingText or "LOADING",
		_lockedText = instance.LockedText or "LOCKED"
	}, Button)
	refs.Root.SelectionImageObject = refs.SelectionImage
	local setIcon = View.setIcon
	local icon = instance.Icon

	if not icon then
		if variant == "Purchase" then
			icon = Theme.Assets.Robux
		else
			icon = nil
		end
	end

	setIcon(refs, icon)
	View.setBadge(refs, instance.BadgeText)
	applyVariant(object)
	refreshSelection(object) -- inferred equivalent call
	refreshOverrideText(object) -- inferred equivalent call

	if object._loading then
		object._loadingToken += 1
		local loadingToken = object._loadingToken

		if object._loading then
			task.spawn(function()
				local v2 = 0

				while not object._destroyed and object._loading and object._loadingToken == loadingToken do
					object._inputHint:SetOverrideText(object._loadingText .. string.rep(".", v2))
					v2 = (v2 + 1) % 4
					task.wait(0.32)
				end
			end)
		else
			refreshOverrideText(object) -- inferred equivalent call
		end
	end

	addConnection(object, refs.Root.MouseEnter:Connect(function() -- inferred equivalent call
		if object._enabled and not object._loading then
			Audio.play("Hover")
		end

		object._hovered = true
		refreshAnimation(object)
	end))
	addConnection(object, refs.Root.MouseLeave:Connect(function() -- inferred equivalent call
		object._hovered = false
		refreshAnimation(object)
	end))
	addConnection(object, refs.Root.InputBegan:Connect(function(input) -- inferred equivalent call
		beginPress(object, input)
	end))
	addConnection(object, refs.Root.InputEnded:Connect(function(input) -- inferred equivalent call
		if input == object._pressedInput then
			releasePress(object) -- inferred equivalent call
		end
	end))
	addConnection(object, refs.Root.SelectionGained:Connect(function() -- inferred equivalent call
		if object._enabled and not object._loading then
			Audio.play("Hover")
		end

		object._focused = true
		refreshAnimation(object)
	end))
	addConnection(object, refs.Root.SelectionLost:Connect(function() -- inferred equivalent call
		object._focused = false
		releasePress(object) -- inferred equivalent call
		refreshAnimation(object)
	end))
	addConnection(object, refs.Root.Activated:Connect(function(p) -- inferred equivalent call
		Button.Activate(object, inputSource(p), p)
	end))
	addConnection(object, refs.Root.Destroying:Connect(function() -- inferred equivalent call
		destroyInternal(object, false)
	end))

	if refs.ContentMeasure then
		local function layout()
			View.layoutContent(refs)
		end

		addConnection(object, refs.ContentMeasure:GetPropertyChangedSignal("TextBounds"):Connect(layout)) -- inferred equivalent call
		addConnection(object, refs.Root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)) -- inferred equivalent call
	end

	if instance.OnActivated then
		addConnection(object, bindableEvent.Event:Connect(instance.OnActivated)) -- inferred equivalent call
	end

	return object
end

function Button:Activate(value: string?, p)
	if self._destroyed or not self._enabled or self._loading then
		return false
	end

	releasePress(self) -- inferred equivalent call
	Audio.play(self._locked and "Error" or "Click")
	self._event:Fire(value or "Programmatic", p)
	return true
end

function Button:SetText(p: string)
	self._textExplicit = true
	self._inputHint:SetBaseText(p)
end

function Button:SetIcon(p: string?)
	self._iconExplicit = true
	View.setIcon(self._refs, p)
end

function Button:SetBadge(p: string?)
	View.setBadge(self._refs, p)
end

function Button:SetVariant(variant: string)
	self._variant = variant
	applyVariant(self)
end

function Button:SetTone(toneOverride: string?)
	self._toneOverride = toneOverride
	applyVariant(self)
end

function Button:SetEnabled(enabled: boolean)
	self._enabled = enabled

	if not enabled then
		self._focused = false
		releasePress(self) -- inferred equivalent call
	end

	refreshSelection(self) -- inferred equivalent call
	refreshAnimation(self)
end

function Button.SetDisabled(p, flag: boolean)
	Button.SetEnabled(p, not flag)
end

function Button:SetLoading(loading: boolean)
	if self._loading == loading then
		return
	end

	self._loading = loading

	if loading then
		self._focused = false
		releasePress(self) -- inferred equivalent call
	end

	refreshSelection(self) -- inferred equivalent call
	self._loadingToken += 1
	local loadingToken = self._loadingToken

	if self._loading then
		task.spawn(function()
			local v = 0

			while not self._destroyed and self._loading and self._loadingToken == loadingToken do
				self._inputHint:SetOverrideText(self._loadingText .. string.rep(".", v))
				v = (v + 1) % 4
				task.wait(0.32)
			end
		end)
	else
		refreshOverrideText(self) -- inferred equivalent call
	end

	refreshAnimation(self)
end

function Button:SetLocked(locked: boolean)
	self._locked = locked
	refreshOverrideText(self) -- inferred equivalent call
	refreshAnimation(self)
end

function Button:SetToggled(toggled: boolean)
	self._toggled = toggled
	refreshAnimation(self)
end

function Button.SetSelected(p, flag: boolean)
	Button.SetToggled(p, flag)
end

function Button:SetVisible(visible: boolean)
	self.Root.Visible = visible

	if not visible then
		self._hovered = false
		self._focused = false
		releasePress(self) -- inferred equivalent call
	end

	refreshSelection(self) -- inferred equivalent call
	refreshAnimation(self)
end

function Button:SetInputHint(p)
	self._inputHint:SetConfig(p)
end

function Button:Destroy()
	destroyInternal(self, true)
end

return Button