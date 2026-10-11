local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local holdingItem = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HoldingItem")
local frame = holdingItem:WaitForChild("Frame")
local noRender = frame:WaitForChild("NoRender")
local label = noRender:WaitForChild("Label")
local drop = noRender:WaitForChild("Drop")
local render = frame:WaitForChild("Render")
local button = render:WaitForChild("Button")
local Tags = require(script:WaitForChild("Tags"))
Tags:Init()
local FreeplayFoodData = require(ReplicatedStorage.Content.FreeplayFoodData)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
drop.Activated:Connect(function()
	_G.Sounds.Click:Play()
	GetRemoteEvent("UnequipHeldItem"):FireServer()
end)
drop.MouseEnter:Connect(function()
	TweenService:Create(drop.UIScale, TweenInfo.new(0.2), { Scale = 1.2 }):Play()
end)
drop.MouseLeave:Connect(function()
	TweenService:Create(drop.UIScale, TweenInfo.new(0.2), { Scale = 1 }):Play()
end)
button:WaitForChild("UnEquip").Activated:Connect(function()
	_G.Sounds.Click:Play()
	GetRemoteEvent("UnequipHeldItem"):FireServer()
end)
button.UnEquip.MouseEnter:Connect(function()
	TweenService:Create(button.UnEquip.UIScale, TweenInfo.new(0.2), { Scale = 1.2 }):Play()
end)
button.UnEquip.MouseLeave:Connect(function()
	TweenService:Create(button.UnEquip.UIScale, TweenInfo.new(0.2), { Scale = 1 }):Play()
end)

local function handleAction(p, p2, _)
	if p2 ~= Enum.UserInputState.Begin then
		return
	end

	if p == "UnequipHeldItem" then
		GetRemoteEvent("UnequipHeldItem"):FireServer()
	end
end

GetRemoteEvent("UpdateHeldItem").OnClientEvent:Connect(function(holdingItem2)
	_G.HoldingItem = holdingItem2

	if holdingItem2 and holdingItem2 ~= "" then
		local icon = FreeplayFoodData.Icons[holdingItem2]

		if icon then
			button.Icon.Image = icon
			render.Visible = true
			noRender.Visible = false
		else
			noRender.Visible = true
			render.Visible = false
		end

		label.Text = `Holding {holdingItem2}`
		holdingItem.Enabled = true
	else
		for _, uiScale in holdingItem:GetDescendants() do
			if uiScale:IsA("UIScale") then
				uiScale.Scale = 1
			end
		end

		holdingItem.Enabled = false
	end
end)
holdingItem:GetPropertyChangedSignal("Enabled"):Connect(function()
	if holdingItem.Enabled == true then
		ContextActionService:BindAction("UnequipHeldItem", handleAction, false, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
	else
		ContextActionService:UnbindAction("UnequipHeldItem")
	end

	local preferredInput = UserInputService.PreferredInput

	if preferredInput == Enum.PreferredInput.Touch then
		drop.Keybind.Visible = false
		return
	end

	if preferredInput == Enum.PreferredInput.Gamepad then
		local stringForKeyCode = UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonX)
		local image = ({
			ButtonA = "rbxassetid://16157678375",
			ButtonX = "rbxassetid://16157677949",
			ButtonY = "rbxassetid://16157677092",
			ButtonB = "rbxassetid://16157678149",
			ButtonCross = "rbxassetid://16157677667",
			ButtonCircle = "rbxassetid://16157677806",
			ButtonSquare = "rbxassetid://16157677430",
			ButtonTriangle = "rbxassetid://16157677245"
		})[(stringForKeyCode == "" or stringForKeyCode == nil) and "ButtonX" or stringForKeyCode]
		drop.Keybind.Gamepad.Image = image
		drop.Keybind.Key.Visible = false
		drop.Keybind.Gamepad.Visible = true
	else
		drop.Keybind.Key.Visible = true
		drop.Keybind.Gamepad.Visible = false
	end

	drop.Keybind.Visible = true
end)