local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PotionAssets = require(ReplicatedStorage.Shared.PotionAssets)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local PotionConfig = require(ReplicatedStorage2.Shared.PotionConfig)
local UI = require(script.Parent.Parent.UI)
local Tooltip = require(script.Parent.Tooltip)

local function row(frame, name)
	local textButton = Instance.new("TextButton")
	textButton.Text = ""
	textButton.AutoButtonColor = false
	textButton.Active = true
	textButton.Selectable = true
	textButton.Interactable = true
	local vector = Vector2.new(1, 1)
	textButton.Name = name
	textButton.AnchorPoint = vector
	textButton.Position = UDim2.fromScale(0.99, 0.88)
	textButton.Size = UI.HudButtons.size(UDim2.fromScale(0.09375, 0.06))
	textButton.BackgroundTransparency = 1
	textButton.Visible = false
	textButton.Parent = frame
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 3
	uiAspectRatioConstraint.Parent = textButton
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "PotionIcon"
	imageLabel.BackgroundTransparency = 1
	local udim = UDim2.fromScale(0.34, 1)
	local udim2 = UDim2.fromScale(0, 0)
	imageLabel.Size = udim
	imageLabel.Position = udim2
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.Parent = textButton
	imageLabel.Image = PotionAssets.Icons[name] or ""
	local label = UI.Panel.label({
		Parent = textButton,
		Name = "Countdown",
		Text = "",
		Position = UDim2.fromScale(0.36, 0.1),
		Size = UDim2.fromScale(0.64, 0.8),
		TextColor = Color3.new(1, 1, 1),
		StrokeColor = Color3.fromRGB(20, 17, 25),
		TextXAlignment = Enum.TextXAlignment.Left
	})

	for _, v in { imageLabel, label } do
		v.Active = false
		v.Selectable = false
		v.Interactable = false
	end

	return { Panel = textButton, Timer = label }
end

return {
	new = function(parent)
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "Potions"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 9
		screenGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
		screenGui.Parent = parent
		local frame = Instance.new("Frame")
		local udim = UDim2.fromScale(1, 1)
		frame.Name = "Canvas"
		frame.BackgroundTransparency = 1
		frame.Size = udim
		frame.Parent = screenGui
		frame.Active = false
		frame.Selectable = false
		frame.Interactable = true
		local v = {}
		local v2 = {}
		local v3 = {}

		for _, v4 in PotionConfig.Order do
			v[v4] = row(frame, v4)
		end

		local v4 = Tooltip.new(frame, v)
		local label = UI.Panel.label({
			Parent = frame,
			Name = "MoreActive",
			Text = "...",
			AnchorPoint = Vector2.new(1, 1),
			Size = UI.HudButtons.size(UDim2.fromScale(0.09375, 0.022)),
			TextColor = Color3.new(1, 1, 1),
			StrokeColor = Color3.fromRGB(20, 17, 25)
		})
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		uiAspectRatioConstraint.AspectRatio = 8
		uiAspectRatioConstraint.Parent = label
		label.Active = false
		label.Selectable = false
		label.Interactable = false
		label.Visible = false
		return {
			update = function(p)
				screenGui.Enabled = not UI.Menu.isAnyOpen()

				for i = #v2, 1, -1 do
					local v5 = v2[i]

					if not ((p[v5] or 0) <= 0) then
						continue
					end

					local panel = v[v5].Panel
					local v6 = v3
					panel.Visible = false
					v6[v5] = nil
					table.remove(v2, i)
				end

				for _, v5 in PotionConfig.Order do
					if not ((p[v5] or 0) > 0) or v3[v5] then
						continue
					end

					v3[v5] = true
					table.insert(v2, v5)
				end

				local mineTimer = parent:FindFirstChild("MineTimer")
				local refillCountdown = mineTimer and mineTimer:FindFirstChild("RefillCountdown")
				local absoluteSize = frame.AbsoluteSize
				local v5 = math.max(4, absoluteSize.Y * 0.008)
				local v6 = absoluteSize.X * 0.99
				local v7 = absoluteSize.Y * 0.88

				if refillCountdown and absoluteSize.X > 0 and absoluteSize.Y > 0 then
					local v8 = refillCountdown.AbsolutePosition - frame.AbsolutePosition
					v6 = v8.X + refillCountdown.AbsoluteSize.X
					v7 = v8.Y - v5
				end

				label.Visible = #v2 > 3

				for k, v8 in v2 do
					local v9 = v[v8]
					v9.Panel.Visible = k <= 3

					if k > 3 then
						continue
					end

					local v10 = math.max(0, (math.ceil(p[v8])))
					v9.Timer.Text = string.format("%d:%02d", math.floor(v10 / 60), v10 % 60)

					if not (absoluteSize.X > 0 and absoluteSize.Y > 0) then
						continue
					end

					v9.Panel.Position = UDim2.fromScale(v6 / absoluteSize.X, v7 / absoluteSize.Y)
					v7 -= v9.Panel.AbsoluteSize.Y + v5
				end

				if label.Visible and absoluteSize.X > 0 and absoluteSize.Y > 0 then
					label.Position = UDim2.fromScale(v6 / absoluteSize.X, v7 / absoluteSize.Y)
				end

				v4.update(p, screenGui.Enabled)
			end
		}
	end
}