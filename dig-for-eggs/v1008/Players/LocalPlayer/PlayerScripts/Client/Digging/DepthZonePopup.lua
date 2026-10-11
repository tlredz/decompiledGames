local TweenService = game:GetService("TweenService")
local UI = require(script.Parent.Parent.UI)
local Audio = require(script.Parent.Parent.Audio)
local udim = UDim2.fromScale(0.5, 0.19)
local udim2 = UDim2.fromScale(0.5, 0.18)
return {
	new = function(parent)
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "DepthZoneNotice"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 12
		screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		screenGui.Parent = parent
		local frame = Instance.new("Frame")
		frame.Name = "Layout"
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.fromScale(1, 1)
		frame.Parent = screenGui
		frame.Active = false
		frame.Selectable = false
		frame.Interactable = false
		local canvasGroup = Instance.new("CanvasGroup")
		canvasGroup.Name = "ZoneBanner"
		canvasGroup.BackgroundTransparency = 1
		canvasGroup.BorderSizePixel = 0
		canvasGroup.AnchorPoint = Vector2.new(0.5, 0.5)
		local udim3 = UDim2.fromScale(0.5, 0.06)
		canvasGroup.Position = udim
		canvasGroup.Size = udim3
		canvasGroup.Active = false
		canvasGroup.Selectable = false
		canvasGroup.Interactable = false
		canvasGroup.Visible = false
		canvasGroup.GroupTransparency = 1
		canvasGroup.Parent = frame
		local frame2 = Instance.new("Frame")
		local udim4 = UDim2.fromScale(1, 1)
		frame2.Name = "FadingBackground"
		frame2.Size = udim4
		frame2.BackgroundColor3 = Color3.new(0, 0, 0)
		frame2.BackgroundTransparency = 0.65
		frame2.BorderSizePixel = 0
		frame2.Active = false
		frame2.Selectable = false
		frame2.Interactable = false
		frame2.Parent = canvasGroup
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.24, 0),
			NumberSequenceKeypoint.new(0.76, 0),
			NumberSequenceKeypoint.new(1, 1)
		})
		uiGradient.Parent = frame2
		local label = UI.Panel.label({
			Parent = canvasGroup,
			Name = "ZoneName",
			Text = "",
			ZIndex = 2,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.86, 0.8),
			StrokeColor = Color3.new(0, 0, 0),
			StrokeThickness = 0.065
		})
		label.FontFace = Font.fromEnum(Enum.Font.GothamBlack)
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		local fitWithinMaxSize = Enum.AspectType.FitWithinMaxSize
		uiAspectRatioConstraint.AspectRatio = 8
		uiAspectRatioConstraint.AspectType = fitWithinMaxSize
		uiAspectRatioConstraint.Parent = label
		local uiScale = Instance.new("UIScale")
		uiScale.Parent = label
		local count = 0
		local tweens = {}

		local function cancel() -- 2 equivalent calls inferred from this helper
			count += 1

			for _, v in tweens do
				v:Cancel()
			end

			table.clear(tweens)
		end

		local function tween(canvasGroup2, duration, p, p2) -- 2 equivalent calls inferred from this helper
			local tween2 = TweenService:Create(
				canvasGroup2,
				TweenInfo.new(duration, p2 or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				p
			)
			table.insert(tweens, tween2)
			tween2:Play()
		end

		local v = {
			Update = function(self)
				local y = screenGui.AbsoluteSize.Y

				if not canvasGroup.Visible or y <= 0 then
					return
				end

				local digControls = parent:FindFirstChild("DigControls")
				local travel = digControls and digControls:FindFirstChild("Travel")
				local v

				if travel and digControls.Enabled and travel.Visible then
					local v2 = travel.AbsolutePosition.Y + travel.AbsoluteSize.Y - screenGui.AbsolutePosition.Y
					local v3 = travel.AbsoluteSize.Y * 0.2
					local v4 = udim2.Y.Scale - canvasGroup.Size.Y.Scale / 2
					v = math.max(0, (v2 + v3) / y - v4)
				else
					v = 0
				end

				frame.Position = UDim2.fromScale(0, v)
			end,
			Hide = function(self)
				if not canvasGroup.Visible then
					return
				end

				cancel() -- inferred equivalent call
				local v = canvasGroup
				canvasGroup.Visible = false
				v.GroupTransparency = 1
			end
		}

		function v.Show(object, p)
			cancel() -- inferred equivalent call
			local v2 = count
			label.Text = p.ZoneName
			label.TextColor3 = p.Color:Lerp(Color3.new(1, 1, 1), 0.42)
			local v3 = canvasGroup
			canvasGroup.Visible = true
			v3.GroupTransparency = 1
			object:Update()
			local v4 = uiScale
			canvasGroup.Position = udim2
			v4.Scale = 0.86
			tween(canvasGroup, 0.28, { GroupTransparency = 0, Position = udim }) -- inferred equivalent call
			local back = Enum.EasingStyle.Back
			local tween2 = TweenService:Create(
				uiScale,
				TweenInfo.new(0.42, back or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Scale = 1 }
			)
			table.insert(tweens, tween2)
			tween2:Play()
			Audio.play("Unlock", { Volume = 0.65 })
			task.delay(3.2, function()
				if count ~= v2 then
					return
				end

				tween(canvasGroup, 0.65, { GroupTransparency = 1, Position = udim2 }) -- inferred equivalent call
				task.delay(0.65, function()
					if count == v2 then
						v:Hide()
					end
				end)
			end)
		end

		return v
	end
}