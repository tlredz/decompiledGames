local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local GamepadService = game:GetService("GamepadService")
local Menu = require(script.Parent.Parent.UI.Menu)
local GuideTargets = require(script.Parent.Parent.UI.GuideTargets)
local LocalPlayer = Players.LocalPlayer
local mouseIconEnabled = nil
local ControllerCrosshair = {
	getNativeCursorEnabled = function()
		if mouseIconEnabled == nil then
			return UserInputService.MouseIconEnabled
		end

		return mouseIconEnabled
	end
}

local function restoreCursor() -- 2 equivalent calls inferred from this helper
	if mouseIconEnabled == nil then
		return
	end

	UserInputService.MouseIconEnabled = mouseIconEnabled
	mouseIconEnabled = nil
end

function ControllerCrosshair.new(parent)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ControllerMiningCrosshair"
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = 9
	screenGui.IgnoreGuiInset = true
	screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screenGui.Parent = parent
	local frame = Instance.new("Frame")
	frame.Name = "Crosshair"
	frame.BackgroundTransparency = 1
	frame.Visible = false
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	local udim = UDim2.fromScale(0.024, 0.024)
	local relativeYY = Enum.SizeConstraint.RelativeYY
	frame.Size = udim
	frame.SizeConstraint = relativeYY
	frame.Parent = screenGui

	for _, v in {
		{ 0.5, 0.18, 0 },
		{ 0.82, 0.5, 90 },
		{ 0.5, 0.82, 0 },
		{ 0.18, 0.5, 90 }
	} do
		local frame2 = Instance.new("Frame")
		frame2.Name = "Arm"
		frame2.BorderSizePixel = 0
		local vector = Vector2.new(0.5, 0.5)
		local udim2 = UDim2.fromScale(v[1], v[2])
		frame2.AnchorPoint = vector
		frame2.Position = udim2
		local udim3 = UDim2.fromScale(0.24, 0.36)
		local rotation = v[3]
		frame2.Size = udim3
		frame2.Rotation = rotation
		frame2.BackgroundColor3 = Color3.fromRGB(20, 17, 15)
		frame2.Parent = frame
		local frame3 = Instance.new("Frame")
		frame3.Name = "White"
		frame3.BorderSizePixel = 0
		local vector2 = Vector2.new(0.5, 0.5)
		local udim4 = UDim2.fromScale(0.5, 0.5)
		frame3.AnchorPoint = vector2
		frame3.Position = udim4
		frame3.Size = UDim2.fromScale(0.5, 0.72)
		frame3.BackgroundColor3 = Color3.new(1, 1, 1)
		frame3.Parent = frame2
	end

	local flag = false
	screenGui.Destroying:Connect(function()
		flag = true
		restoreCursor() -- inferred equivalent call
	end)
	return {
		Update = function(_, p, p2)
			if flag then
				return
			end

			local currentCamera = workspace.CurrentCamera
			local character = LocalPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
				if currentCamera then
					if currentCamera.CameraType == Enum.CameraType.Scriptable then
						humanoid = false
					elseif humanoid then
						if humanoid.Health > 0 then
							humanoid = not (Menu.isAnyOpen() or GuideTargets.isFocused() or GuiService.MenuIsOpen or GuiService.SelectedObject or GamepadService.GamepadCursorEnabled or UserInputService:GetFocusedTextBox())
						else
							humanoid = false
						end
					end
				else
					humanoid = currentCamera
				end
			else
				humanoid = false
			end

			if humanoid then
				if mouseIconEnabled == nil then
					mouseIconEnabled = UserInputService.MouseIconEnabled
				end

				UserInputService.MouseIconEnabled = false
			else
				restoreCursor() -- inferred equivalent call
			end

			frame.Visible = false

			if
				not humanoid
				or not p2
				or not p2.Enabled
				or LocalPlayer:GetAttribute("AfkTraining")
				or not (p and p.Instance.Parent)
			then
				return
			end

			local worldToViewportPoint, v = currentCamera:WorldToViewportPoint(p.Position)
			local viewportSize = currentCamera.ViewportSize

			if not v or worldToViewportPoint.Z <= 0 or viewportSize.X <= 0 or viewportSize.Y <= 0 then
				return
			end

			frame.Position = UDim2.fromScale(
				worldToViewportPoint.X / viewportSize.X,
				worldToViewportPoint.Y / viewportSize.Y
			)
			frame.Visible = true
		end
	}
end

return ControllerCrosshair