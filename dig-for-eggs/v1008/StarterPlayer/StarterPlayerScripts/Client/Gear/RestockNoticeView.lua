local TweenService = game:GetService("TweenService")
local UI = require(script.Parent.Parent.UI)

local function passive(p) -- 3 equivalent calls inferred from this helper
	p.Active = false
	p.Interactable = false
	p.Selectable = false
end

return {
	new = function(parent)
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "GearRestockNotice"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 80
		local sibling = Enum.ZIndexBehavior.Sibling
		screenGui.IgnoreGuiInset = false
		screenGui.ZIndexBehavior = sibling
		screenGui.Parent = parent
		local canvasGroup = Instance.new("CanvasGroup")
		local udim = UDim2.fromScale(0.602, 0.055999999999999994)
		canvasGroup.Name = "Announcement"
		canvasGroup.Size = udim
		local vector = Vector2.new(0.5, 0)
		local udim2 = UDim2.fromScale(0.5, 0.025)
		canvasGroup.AnchorPoint = vector
		canvasGroup.Position = udim2
		canvasGroup.BackgroundTransparency = 1
		canvasGroup.BorderSizePixel = 0
		canvasGroup.GroupTransparency = 1
		canvasGroup.Visible = false
		passive(canvasGroup) -- inferred equivalent call
		canvasGroup.Parent = screenGui
		local frame = Instance.new("Frame")
		frame.Name = "Message"
		frame.BackgroundTransparency = 1
		local vector2 = Vector2.new(0.5, 0.5)
		local udim3 = UDim2.fromScale(0.5, 0.5)
		frame.AnchorPoint = vector2
		frame.Position = udim3
		frame.Size = UDim2.fromScale(0.95, 0.85)
		frame.Parent = canvasGroup
		passive(frame) -- inferred equivalent call
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		local fitWithinMaxSize = Enum.AspectType.FitWithinMaxSize
		uiAspectRatioConstraint.AspectRatio = 12
		uiAspectRatioConstraint.AspectType = fitWithinMaxSize
		uiAspectRatioConstraint.Parent = frame
		passive(UI.Panel.label({ -- inferred equivalent call
			Parent = frame,
			Name = "Title",
			Text = "GEAR SHOP RESTOCKED!",
			ZIndex = 2,
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.fromScale(1, 1),
			TextColor = Color3.fromRGB(255, 214, 61),
			StrokeColor = Color3.new(0, 0, 0),
			StrokeThickness = 0.065
		}))
		local uiScale = Instance.new("UIScale")
		uiScale.Parent = frame
		local count = 0
		local tweens = {}

		local function tween(p, duration, p2, p3)
			local tween2 = TweenService:Create(
				p,
				TweenInfo.new(duration, p3 or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				p2
			)
			table.insert(tweens, tween2)
			tween2:Play()
		end

		return {
			Update = function(self)
				local y = screenGui.AbsoluteSize.Y

				if not canvasGroup.Visible or y <= 0 then
					return
				end

				local digControls = parent:FindFirstChild("DigControls")
				local travel = digControls and digControls:FindFirstChild("Travel")
				local v = not (travel and digControls.Enabled and travel.Visible) and 0.025
					or (travel.AbsolutePosition.Y + travel.AbsoluteSize.Y - screenGui.AbsolutePosition.Y + travel.AbsoluteSize.Y * 0.15) / y
				canvasGroup.Position = UDim2.fromScale(0.5, v)
			end,
			Show = function(self)
				count += 1
				local v = count

				for _, v2 in tweens do
					v2:Cancel()
				end

				table.clear(tweens)
				local v2 = canvasGroup
				local v3 = uiScale
				canvasGroup.Visible = true
				v2.GroupTransparency = 1
				v3.Scale = 0.8
				self:Update()
				local tween2 = TweenService:Create(
					canvasGroup,
					TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ GroupTransparency = 0 }
				)
				table.insert(tweens, tween2)
				tween2:Play()
				local back = Enum.EasingStyle.Back
				local tween3 = TweenService:Create(
					uiScale,
					TweenInfo.new(0.4, back or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ Scale = 1 }
				)
				table.insert(tweens, tween3)
				tween3:Play()
				task.delay(3.5, function()
					if v ~= count then
						return
					end

					local tween4 = TweenService:Create(
						canvasGroup,
						TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ GroupTransparency = 1 }
					)
					table.insert(tweens, tween4)
					tween4:Play()
					task.delay(0.5, function()
						if v == count then
							canvasGroup.Visible = false
						end
					end)
				end)
			end
		}
	end
}