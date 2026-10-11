local GuiService = game:GetService("GuiService")
local Button = require(script.Parent.Parent.UI.Button)
local HudButtons = require(script.Parent.Parent.UI.HudButtons)
local Theme = require(script.Parent.Parent.UI.Theme)
local Timeline = require(script.Parent.Timeline)
return {
	new = function(parent, onActivated)
		parent.Name = "DivineDepthCutscene"
		parent.DisplayOrder = 10000
		parent.ResetOnSpawn = false
		local sibling = Enum.ZIndexBehavior.Sibling
		parent.IgnoreGuiInset = true
		parent.ZIndexBehavior = sibling
		parent.ScreenInsets = Enum.ScreenInsets.None
		parent.ClipToDeviceSafeArea = false
		parent.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
		local textButton = Instance.new("TextButton")
		textButton.Name = "InputShield"
		textButton.Text = ""
		textButton.AutoButtonColor = false
		textButton.Size = UDim2.fromScale(1, 1)
		textButton.BackgroundTransparency = 1
		textButton.Modal = true
		textButton.Selectable = false
		textButton.Parent = parent

		local function frame(name, p, p2)
			local frame2 = Instance.new("Frame")
			local udim = UDim2.fromScale(0, p)
			local udim2 = UDim2.fromScale(1, p2)
			frame2.Name = name
			frame2.Position = udim
			frame2.Size = udim2
			frame2.BackgroundColor3 = Color3.new(0, 0, 0)
			frame2.BorderSizePixel = 0
			frame2.Parent = parent
			return frame2
		end

		frame("TopLetterbox", 0, 0.1)
		frame("BottomLetterbox", 0.88, 0.12)
		local parent2 = frame("CaptionShade", 0.61, 0.27)
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Rotation = 90
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0.12)
		})
		uiGradient.Parent = parent2
		local frame2 = Instance.new("Frame")
		frame2.Name = "SafeContent"
		frame2.BackgroundTransparency = 1
		frame2.Parent = parent
		local canvasGroup = Instance.new("CanvasGroup")
		canvasGroup.Size = UDim2.fromScale(1, 1)
		canvasGroup.BackgroundTransparency = 1
		canvasGroup.Parent = frame2

		local function label(name, text, p, p2, textColor)
			local textLabel = Instance.new("TextLabel")
			textLabel.Name = name
			textLabel.Text = text
			local vector = Vector2.new(0.5, 0.5)
			local udim = UDim2.fromScale(0.5, p)
			local udim2 = UDim2.fromScale(0.86, p2)
			textLabel.AnchorPoint = vector
			textLabel.Position = udim
			textLabel.Size = udim2
			local bold = Theme.Fonts.Bold
			textLabel.BackgroundTransparency = 1
			textLabel.FontFace = bold
			textLabel.TextScaled = true
			textLabel.TextColor3 = textColor
			textLabel.Parent = canvasGroup
			local uiStroke = Instance.new("UIStroke")
			uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			uiStroke.Thickness = 0.055
			uiStroke.Color = Color3.fromRGB(35, 22, 8)
			uiStroke.Parent = textLabel
			return textLabel
		end

		local color = Color3.fromRGB(255, 224, 139)
		label("Title", "CONGRATULATIONS", 0.7, 0.065, color)
		label("Subtitle", "A place very, very few get to see...", 0.77, 0.037, Color3.fromRGB(255, 247, 226))
		local label_2 = label("Detail", "More coming soon.", 0.82, 0.029, color)
		label_2.FontFace = Theme.Fonts.SemiBold
		local continue = Button.new({
			Parent = frame2,
			Name = "Continue",
			Text = "CONTINUE",
			Tone = "Gold",
			Icon = "",
			Size = UDim2.fromScale(0.25, 0.052),
			Position = UDim2.fromScale(0.5, 0.012),
			AnchorPoint = Vector2.new(0.5, 0),
			AspectRatio = 4,
			GamepadKeyCode = Enum.KeyCode.ButtonA,
			Visible = false,
			Enabled = false,
			OnActivated = onActivated
		})
		HudButtons.applyStyle(continue)
		local v = frame("Fade", 0, 1)
		v.ZIndex = 20
		local v2 = { Continue = continue }

		function v2.ShowContinue(_)
			continue.Root.Visible = true
			continue:SetEnabled(true)
		end

		function v2:Update(p)
			local guiInset, v3 = GuiService:GetGuiInset()
			frame2.Position = UDim2.fromOffset(guiInset.X, guiInset.Y)
			frame2.Size = UDim2.new(1, -guiInset.X - v3.X, 1, -guiInset.Y - v3.Y)
			canvasGroup.GroupTransparency = 1 - Timeline.ease((p - 0.65) / 0.5)
			v.BackgroundTransparency = 1 - Timeline.blackout(p)
		end

		function v2:Destroy()
			continue:Destroy()
		end

		v2:Update(0)
		return v2
	end
}