local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Equipment = require(ReplicatedStorage.Shared.Equipment)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local PlotUpgradeConfig = require(ReplicatedStorage2.Shared.PlotUpgradeConfig)
local Targeting = require(script.Parent.Parent.Eggs.Targeting)
local LocalPlayer = Players.LocalPlayer

local function visible(parent)
	local parent2 = parent

	while parent2 do
		if parent2:IsA("GuiObject") and not parent2.Visible then
			return false
		end

		if parent2:IsA("ScreenGui") and not parent2.Enabled then
			return false
		else
			parent2 = parent2.Parent
		end
	end

	return parent.Parent ~= nil
end

local function eggSlot()
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	local backpackGui = LocalPlayer.PlayerGui:FindFirstChild("BackpackGui")

	if not (backpack and backpackGui) then
		return nil
	end

	local v = {}

	for _, tool in backpack:GetChildren() do
		if tool:IsA("Tool") and tool:GetAttribute("ItemId") == "Egg" then
			v[tool.Name] = true
		end
	end

	for _, label in backpackGui:GetDescendants() do
		if
			label:IsA("TextLabel")
			and label.Name == "ToolName"
			and v[label.Text]
			and label.Parent:IsA("GuiButton")
			and visible(label.Parent)
		then
			return label.Parent, label.Parent.Parent.Name == "Hotbar"
		end
	end

	return nil
end

return {
	get = function(instance)
		local pointToWorldSpace = instance:GetAttribute("PlotFrame"):PointToWorldSpace((Vector3.new(0, 0.8, -PlotUpgradeConfig.BaseSize / 2 + 10)))

		if Equipment.shovel(LocalPlayer.Character) then
			return {
				Text = "Step onto your plot's grass to plant",
				Position = pointToWorldSpace,
				Signal = "PlotGrass"
			}
		end

		local preferredInput = UserInputService.PreferredInput

		if Targeting.held() then
			if preferredInput == Enum.PreferredInput.Gamepad then
				return {
					Text = "Aim at your plot's grass, then press the right trigger",
					Signal = "EggPlacement",
					Position = Targeting.get(nil, true) or pointToWorldSpace,
					GamepadKeys = { Enum.KeyCode.ButtonR2 }
				}
			end

			return {
				Text = preferredInput == Enum.PreferredInput.Touch and "Tap clear grass on your plot to plant your egg" or "Click clear grass on your plot to plant your egg",
				Position = pointToWorldSpace,
				Signal = "EggPlacement"
			}
		else
			local highlight, v = eggSlot()

			if not highlight then
				return { Text = "Open your backpack and select your egg", Signal = "BackpackOpen" }
			end

			if not v then
				return {
					Text = "Select your egg in the backpack",
					Highlight = highlight,
					Signal = "EggSelection",
					GamepadKeys = preferredInput == Enum.PreferredInput.Gamepad and { Enum.KeyCode.ButtonA } or nil
				}
			end

			if preferredInput == Enum.PreferredInput.Gamepad then
				return {
					Text = "Use the bumpers to equip your egg",
					Highlight = highlight,
					Signal = "EggSelection",
					GamepadKeys = { Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1 }
				}
			end

			return {
				Text = preferredInput == Enum.PreferredInput.Touch and "Tap your egg in the hotbar" or "Select your egg in the hotbar",
				Highlight = highlight,
				Signal = "EggSelection"
			}
		end
	end
}