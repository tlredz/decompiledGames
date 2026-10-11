local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local InputMode = require(script.Parent.Parent.UI.InputMode)
local GuideTargets = require(script.Parent.Parent.UI.GuideTargets)

local function rect(p, p2, p3, p4, p5) -- 2 equivalent calls inferred from this helper
	local udim = UDim2.fromOffset(p2, p3)
	local udim2 = UDim2.fromOffset(math.max(0, p4), (math.max(0, p5)))
	p.Position = udim
	p.Size = udim2
end

return {
	show = function(parent, object, text)
		local root = object.Root
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "TutorialSpotlight"
		screenGui.DisplayOrder = 10000
		screenGui.IgnoreGuiInset = true
		screenGui.ResetOnSpawn = false
		screenGui.ScreenInsets = Enum.ScreenInsets.None
		screenGui.ClipToDeviceSafeArea = false
		screenGui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		screenGui.Parent = parent
		local textButton = Instance.new("TextButton")
		textButton.Name = "InputShield"
		textButton.BackgroundTransparency = 1
		textButton.Text = ""
		textButton.Active = true
		textButton.Selectable = false
		textButton.AutoButtonColor = false
		textButton.BorderSizePixel = 0
		textButton.Size = UDim2.fromScale(1, 1)
		textButton.ZIndex = 1
		textButton.Parent = screenGui
		local frame = Instance.new("Frame")
		frame.Name = "Cutout"
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Active = false
		frame.ClipsDescendants = false
		frame.ZIndex = 2
		frame.Parent = screenGui
		local uiStroke = Instance.new("UIStroke")
		local color = Color3.new()
		uiStroke.Name = "ScreenDim"
		uiStroke.Color = color
		uiStroke.Transparency = 0.15
		uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		uiStroke.Thickness = 20
		local border = Enum.ApplyStrokeMode.Border
		local outer = Enum.BorderStrokePosition.Outer
		uiStroke.ApplyStrokeMode = border
		uiStroke.BorderStrokePosition = outer
		uiStroke.LineJoinMode = Enum.LineJoinMode.Round
		uiStroke.Parent = frame
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.12, 0)
		uiCorner.Parent = frame
		local textButton2 = Instance.new("TextButton")
		textButton2.Name = "Target"
		textButton2.BackgroundTransparency = 1
		textButton2.Text = ""
		textButton2.AutoButtonColor = false
		textButton2.BorderSizePixel = 0
		textButton2.ZIndex = 3
		textButton2.Modal = true
		textButton2.Parent = screenGui
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		textLabel.Text = text
		textLabel.TextScaled = true
		local fredokaOne = Enum.Font.FredokaOne
		local color2 = Color3.new(1, 1, 1)
		local vector = Vector2.new(0.5, 1)
		textLabel.Font = fredokaOne
		textLabel.TextColor3 = color2
		textLabel.AnchorPoint = vector
		textLabel.ZIndex = 4
		textLabel.Parent = screenGui
		local uiStroke2 = Instance.new("UIStroke")
		uiStroke2.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		uiStroke2.Thickness = 0.07
		uiStroke2.Parent = textLabel
		local imageLabel = Instance.new("ImageLabel")
		local vector2 = Vector2.new(0, 1)
		imageLabel.Name = "ConfirmGlyph"
		imageLabel.BackgroundTransparency = 1
		imageLabel.AnchorPoint = vector2
		imageLabel.ZIndex = 4
		imageLabel.Parent = screenGui
		local selectedObject = GuiService.SelectedObject
		local enabled = false
		local now = -1e999

		local function activate()
			if enabled and os.clock() - now >= 0.35 then
				now = os.clock()
				object:Activate()
			end
		end

		textButton2.Activated:Connect(activate)

		local function update()
			enabled = root.Parent ~= nil and root.Interactable and not GuiService.MenuIsOpen
			local parent2 = root

			while parent2 and enabled do
				if parent2:IsA("GuiObject") and not parent2.Visible then
					enabled = false
				end

				if parent2:IsA("ScreenGui") and not parent2.Enabled then
					enabled = false
				end

				parent2 = parent2.Parent
			end

			local x = screenGui.AbsoluteSize.X
			local y = screenGui.AbsoluteSize.Y
			local v = root.AbsolutePosition - screenGui.AbsolutePosition
			local absoluteSize = root.AbsoluteSize
			local v2 = enabled

			if v2 then
				if
					absoluteSize.X > 1
					and absoluteSize.Y > 1
					and v.X >= 0
					and v.Y >= 0
					and v.X + absoluteSize.X <= x
				then
					v2 = v.Y + absoluteSize.Y <= y
				else
					v2 = false
				end
			end

			enabled = v2
			screenGui.Enabled = enabled
			GuideTargets.setFocused(enabled)

			if not enabled then
				return
			end

			local v3 = v.X - 8
			local v4 = v.Y - 8
			local v5 = v.X + absoluteSize.X + 8
			local v6 = v.Y + absoluteSize.Y + 8
			rect(frame, v3, v4, v5 - v3, v6 - v4) -- inferred equivalent call
			uiStroke.Thickness = math.max(20, math.sqrt(x * x + y * y) / math.min(v5 - v3, v6 - v4) + 1)
			rect(textButton2, v3, v4, v5 - v3, v6 - v4) -- inferred equivalent call
			local v7 = math.min(x * 0.6, 480)
			local v8 = math.clamp(y * 0.045, 24, 42)
			local visible = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
			local v9 = not visible and 0 or v8 + 8
			textLabel.Size = UDim2.fromOffset(v7 - v9, v8)
			local v10 = v4 < v8 + 55
			local v11 = math.clamp(v3 + (v5 - v3) / 2, v7 / 2, x - v7 / 2)
			local v12

			if v10 then
				v12 = v6 + v8 + 12
			else
				v12 = v4 - 12
			end

			textLabel.Position = UDim2.fromOffset(v11 + v9 / 2, v12)
			local v13 = imageLabel
			local v14 = imageLabel
			local v15 = imageLabel
			local udim = UDim2.fromOffset(v8, v8)
			local udim2 = UDim2.fromOffset(v11 - v7 / 2, v12)
			v13.Visible = visible
			v14.Size = udim
			v15.Position = udim2

			if visible then
				imageLabel.Image = InputMode.getGamepadGlyph(Enum.KeyCode.ButtonA)
				GuiService.SelectedObject = textButton2
			elseif GuiService.SelectedObject == textButton2 then
				GuiService.SelectedObject = nil
			end
		end

		ContextActionService:BindActionAtPriority("TutorialFocus", function(_, p, p2)
			if not enabled or p == Enum.UserInputState.End or p == Enum.UserInputState.Cancel then
				return Enum.ContextActionResult.Pass
			end

			if
				p2.KeyCode == Enum.KeyCode.ButtonA
				and p == Enum.UserInputState.Begin
				and enabled
				and os.clock() - now >= 0.35
			then
				now = os.clock()
				object:Activate()
			end

			return Enum.ContextActionResult.Sink
		end, false, 6000, Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonB, Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonY, Enum.KeyCode.ButtonR2, Enum.KeyCode.ButtonL2, Enum.KeyCode.ButtonR1, Enum.KeyCode.ButtonL1, Enum.KeyCode.DPadDown, Enum.KeyCode.DPadUp, Enum.KeyCode.DPadLeft, Enum.KeyCode.DPadRight, Enum.KeyCode.Tab, Enum.KeyCode.Return, Enum.KeyCode.KeypadEnter)
		local renderSteppedConnection = RunService.RenderStepped:Connect(update)
		update()
		return {
			destroy = function()
				renderSteppedConnection:Disconnect()
				ContextActionService:UnbindAction("TutorialFocus")
				GuideTargets.setFocused(false)

				if GuiService.SelectedObject == textButton2 then
					local v = GuiService
					local selectedObject2

					if
						UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
						and selectedObject
						and selectedObject.Parent
					then
						selectedObject2 = selectedObject
					end

					v.SelectedObject = selectedObject2
				end

				screenGui:Destroy()
			end
		}
	end
}