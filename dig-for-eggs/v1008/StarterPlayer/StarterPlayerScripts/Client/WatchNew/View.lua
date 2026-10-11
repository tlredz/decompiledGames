local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Button = require(script.Parent.Parent.UI.Button)
return {
	new = function(onActivated)
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "NewPlayerWatch"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 11000
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
		local frame = Instance.new("Frame")
		local vector = Vector2.new(0.5, 1)
		frame.Name = "Status"
		frame.AnchorPoint = vector
		local udim = UDim2.fromScale(0.5, 0.96)
		local udim2 = UDim2.fromScale(0.72, 0.13)
		frame.Position = udim
		frame.Size = udim2
		frame.BackgroundColor3 = Color3.fromRGB(25, 29, 42)
		frame.BackgroundTransparency = 0.08
		frame.BorderSizePixel = 0
		frame.Parent = screenGui
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint.AspectRatio = 7
		uiAspectRatioConstraint.Parent = frame
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.16, 0)
		uiCorner.Parent = frame
		local uiStroke = Instance.new("UIStroke")
		uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		uiStroke.Thickness = 0.015
		uiStroke.Color = Color3.fromRGB(102, 201, 255)
		uiStroke.Parent = frame
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = "StatusText"
		textLabel.BackgroundTransparency = 1
		local udim3 = UDim2.fromScale(0.025, 0.16)
		local udim4 = UDim2.fromScale(0.64, 0.68)
		textLabel.Position = udim3
		textLabel.Size = udim4
		local gothamBold = Enum.Font.GothamBold
		local color = Color3.new(1, 1, 1)
		textLabel.Font = gothamBold
		textLabel.TextColor3 = color
		textLabel.TextScaled = true
		textLabel.TextXAlignment = Enum.TextXAlignment.Left
		textLabel.Text = ""
		textLabel.Parent = frame
		local button = Button.new({
			Parent = frame,
			Name = "Stop",
			Text = "Cancel",
			Tone = "Red",
			Position = UDim2.fromScale(0.7, 0.14),
			Size = UDim2.fromScale(0.275, 0.72),
			UseAspectRatio = false,
			GamepadKeyCode = Enum.KeyCode.ButtonB,
			OnActivated = onActivated
		})
		ContextActionService:BindActionAtPriority("CancelNewPlayerWatch", function(_, p)
			if GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() then
				return Enum.ContextActionResult.Pass
			end

			if p == Enum.UserInputState.Begin then
				onActivated()
			end

			return Enum.ContextActionResult.Sink
		end, false, 5200, Enum.KeyCode.ButtonB)
		return {
			Gui = screenGui,
			Status = textLabel,
			Button = button,
			set = function(text, p)
				textLabel.Text = text
				button:SetText(p and "Stop" or "Cancel")
			end,
			destroy = function()
				ContextActionService:UnbindAction("CancelNewPlayerWatch")
				button:Destroy()
				screenGui:Destroy()
			end
		}
	end
}