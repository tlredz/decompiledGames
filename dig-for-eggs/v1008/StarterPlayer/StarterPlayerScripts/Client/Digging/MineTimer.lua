local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UI = require(script.Parent.Parent.UI)
local Audio = require(script.Parent.Parent.Audio)
return {
	start = function(parent)
		local mineCycle = ReplicatedStorage:WaitForChild("MineCycle")
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "MineTimer"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 9
		screenGui.Parent = parent
		screenGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
		local frame = Instance.new("Frame")
		frame.Name = "RefillCountdown"
		frame.AnchorPoint = Vector2.new(1, 1)
		frame.Position = UDim2.fromScale(0.99, 0.99)
		frame.Size = UDim2.fromScale(0.1625, 0.075)
		frame.BackgroundColor3 = Color3.new(0, 0, 0)
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Active = false
		frame.Selectable = false
		frame.Interactable = false
		frame.Parent = screenGui
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint.AspectRatio = 4.8
		uiAspectRatioConstraint.Parent = frame
		local uiScale = Instance.new("UIScale")
		uiScale.Name = "WarningPulse"
		uiScale.Scale = 1
		uiScale.Parent = frame
		local frame2 = Instance.new("Frame")
		frame2.Name = "FadingBackground"
		frame2.Size = UDim2.fromScale(1, 1)
		frame2.BackgroundColor3 = Color3.new(0, 0, 0)
		frame2.BackgroundTransparency = 0.65
		frame2.BorderSizePixel = 0
		frame2.Active = false
		frame2.Selectable = false
		frame2.Interactable = false
		frame2.Parent = frame
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.32, 0),
			NumberSequenceKeypoint.new(1, 0)
		})
		uiGradient.Parent = frame2
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Name = "RefillIcon"
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		local udim = UDim2.fromScale(0.12, 0.5)
		local udim2 = UDim2.fromScale(0.19, 0.9)
		imageLabel.Position = udim
		imageLabel.Size = udim2
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = UI.Theme.Assets.MineRefill
		imageLabel.ScaleType = Enum.ScaleType.Fit
		imageLabel.ZIndex = 2
		imageLabel.Active = false
		imageLabel.Selectable = false
		imageLabel.Interactable = false
		imageLabel.Parent = frame
		local label = UI.Panel.label({
			Parent = frame,
			Name = "Countdown",
			Text = "",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0.245, 0.51),
			Size = UDim2.fromScale(0.735, 0.76),
			ZIndex = 2,
			StrokeColor = Color3.new(0, 0, 0),
			StrokeThickness = 0.075,
			TextColor = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left
		})
		label.FontFace = Font.new(
			Font.fromEnum(Enum.Font.GothamBlack).Family,
			Enum.FontWeight.Heavy,
			Enum.FontStyle.Italic
		)
		label.TextScaled = true
		local v = nil
		local v2 = nil
		local v3 = nil
		local v4 = nil

		local function update()
			local serverTimeNow = workspace:GetServerTimeNow()
			local resetAt = mineCycle:GetAttribute("ResetAt") or 0
			local v5 = math.max(0, (math.ceil(resetAt - serverTimeNow)))
			local resetting = mineCycle:GetAttribute("Resetting") == true
			local v6 = not resetting

			if v6 then
				if v5 >= 1 then
					v6 = v5 <= 10
				else
					v6 = false
				end
			end

			if not v6 and v5 == v and resetting == v2 and resetAt == v3 then
				return
			end

			if v5 ~= v or resetting ~= v2 or resetAt ~= v3 then
				if resetting and v and not v2 then
					Audio.play("Refill")
				elseif v6 and (not v or v5 < v or resetAt ~= v3 or v2) then
					v4 = serverTimeNow
					Audio.play("Countdown")
				elseif v and not resetting and not v2 and resetAt == v3 and v5 <= 60 and v > 60 then
					Audio.play("Warning")
				end

				v = v5
				v2 = resetting
				v3 = resetAt
				local v7 = label
				local text

				if resetting then
					text = "Refilling..."
				elseif v6 then
					text = string.format("RESET IN %ds", v5)
				elseif v5 < 60 then
					text = string.format("in %ds", v5)
				else
					text = string.format("in %dm %ds", math.floor(v5 / 60), v5 % 60)
				end

				v7.Text = text
			end

			local v7 = not (v6 and v4) and 0 or math.max(0, 1 - (serverTimeNow - v4) / 0.65) ^ 2
			uiScale.Scale = not v6 and 1 or v7 * 0.25 + 1.15
			local parent2 = frame2
			local backgroundColor

			if v6 then
				backgroundColor = Color3.fromRGB(130, 12, 28)
			else
				backgroundColor = Color3.new(0, 0, 0)
			end

			parent2.BackgroundColor3 = backgroundColor
			frame2.BackgroundTransparency = not v6 and 0.65 or 0.45 - v7 * 0.25
			local v8 = label
			local color

			if v6 then
				color = Color3.fromRGB(255, 80, 65):Lerp(Color3.fromRGB(255, 245, 180), v7)
			elseif v5 <= 60 and not resetting then
				color = Color3.fromRGB(255, 199, 64)
			else
				color = Color3.new(1, 1, 1)
			end

			v8.TextColor3 = color
			local v9 = imageLabel
			local imageColor

			if v6 then
				imageColor = label.TextColor3
			else
				imageColor = Color3.new(1, 1, 1)
			end

			v9.ImageColor3 = imageColor
		end

		update()
		local heartbeatConnection = RunService.Heartbeat:Connect(update)
		screenGui.Destroying:Connect(function()
			heartbeatConnection:Disconnect()
		end)
	end
}