local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Packages = ReplicatedStorage.Packages
local LocalPlayer = Players.LocalPlayer
local Fusion = require(Packages.Fusion)
local Button = require(ReplicatedStorage.Client.UI.Common.Button)
local Signal = require(ReplicatedStorage.Packages.Signal)
local Computed = Fusion.Computed
local value = Fusion.Value
local Hydrate = Fusion.Hydrate
local Tween = Fusion.Tween
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local hud = PlayerGui:WaitForChild("HUD")
local Widgets = PlayerGui:WaitForChild("Widgets")
local v = { hud.ButtonList, hud.Left.Bar, hud.Right.Bar }
local InterfaceController = {
	Name = "InterfaceController",
	CurrentTimestamp = Fusion.Value(0),
	PreferredInput = Fusion.Value(UserInputService.PreferredInput),
	MouseLocation = Fusion.Value(Vector2.new(0, 0)),
	CreateConfirmationPrompt = Signal.new(),
	OpenShop = Signal.new(),
	_nameCache = {},
	Init = function(object)
		object:_BindConfirmationPrompt()
		object:_BindToCurrentTime()
		object:_BindToPreferredInput()
		object:_BindToMousePosition()
	end
}

function InterfaceController.BindToAttribute(_, instance, attributeName: string, p)
	local v2 = value(instance:GetAttribute(attributeName) or p)
	instance:GetAttributeChangedSignal(attributeName):Connect(function()
		v2:set(instance:GetAttribute(attributeName))
	end)
	return v2
end

function InterfaceController:_BindToMousePosition()
	local mouseLocation = self.MouseLocation
	RunService.Heartbeat:Connect(function()
		mouseLocation:set(UserInputService:GetMouseLocation())
	end)
	return mouseLocation
end

function InterfaceController:_BindToPreferredInput()
	local preferredInput = self.PreferredInput
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		preferredInput:set(UserInputService.PreferredInput)
	end)
	return preferredInput
end

function InterfaceController:_BindToCurrentTime()
	RunService.PostSimulation:Connect(function()
		self.CurrentTimestamp:set(DateTime.now().UnixTimestamp)
	end)
end

function InterfaceController.BindToCanvasSize(_, instance)
	local value2 = Fusion.Value(instance.AbsoluteCanvasSize)
	instance:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
		value2:set(instance.AbsoluteCanvasSize)
	end)
	return value2
end

function InterfaceController.BindToPlayerName(_, p: number)
	if InterfaceController._nameCache[p] then
		return InterfaceController._nameCache[p]
	end

	local v2 = value("Loading...")
	task.spawn(function()
		local success, result = pcall(function()
			return Players:GetNameFromUserIdAsync(p)
		end)

		if success then
			v2:set(result)
		else
			v2:set("???")
		end
	end)
	InterfaceController._nameCache[p] = v2
	return v2
end

function InterfaceController:GetHUDButton(childName: string)
	local child = nil

	for _, v2 in v do
		child = v2:FindFirstChild(childName)

		if child then
			break
		end
	end

	return child
end

function InterfaceController:PromptButtonNotification(p: string)
	local hudButton = self:GetHUDButton(p)

	if not hudButton then
		return
	end

	local notification = hudButton:FindFirstChild("Notification")

	if not notification then
		return
	end

	notification.Visible = true
	hudButton.Activated:Once(function()
		notification.Visible = false
	end)
end

function InterfaceController:ClearButtonNotification(p: string)
	local hudButton = self:GetHUDButton(p)

	if not hudButton then
		return
	end

	local notification = hudButton:FindFirstChild("Notification")

	if not notification then
		return
	end

	notification.Visible = false
end

function InterfaceController:_BindConfirmationPrompt()
	local confirmationPrompt = Widgets.ConfirmationPrompt
	local v2 = value(nil)
	InterfaceController.CreateConfirmationPrompt:Connect(function(p)
		v2:set(p)
	end)
	local computed = Computed(function()
		if v2:get() then
			return true
		end

		return false
	end)
	local tween = Tween(Computed(function()
		return computed:get() and UDim2.fromScale(0.5, 0.5) or UDim2.fromScale(0.5, -0.5)
	end), TweenInfo.new(0.5))
	Hydrate(confirmationPrompt)({ Position = tween })
	Button(confirmationPrompt.Options.Confirm, {
		resizeOnInteraction = true,
		onActivated = function()
			local v3 = v2:get()
			v2:set(nil)

			if v3 then
				v3.onConfirm()
			end
		end
	})
	Button(confirmationPrompt.Options.Cancel, {
		resizeOnInteraction = true,
		onActivated = function()
			local v3 = v2:get()
			v2:set(nil)

			if v3 and v3.onCancel then
				v3.onCancel()
			end
		end
	})
	Hydrate(confirmationPrompt.Options.Confirm.Label)({
		Text = Computed(function()
			local v3 = v2:get()

			if v3 then
				return v3.ConfirmText or "Save"
			end

			return ""
		end)
	})
	Hydrate(confirmationPrompt.Description)({
		Text = Computed(function()
			local v3 = v2:get()

			if v3 then
				return v3.description
			end

			return ""
		end)
	})
	Hydrate(confirmationPrompt.Header)({
		Text = Computed(function()
			local v3 = v2:get()

			if v3 then
				return v3.header
			end

			return ""
		end)
	})
	Hydrate(confirmationPrompt.Header.TextLabel)({
		Text = Computed(function()
			local v3 = v2:get()

			if v3 then
				return v3.header
			end

			return ""
		end)
	})
end

return InterfaceController