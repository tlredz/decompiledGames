local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Style = require(script.Parent.Parent.PetIndex.Style)
local Reward = require(script.Parent.Parent.Market.Reward)
local IconOutline = require(script.Parent.IconOutline)

local function tile(frame, data, p, p2)
	local panel = Style.panel({
		Parent = frame,
		Name = data.Name,
		Position = UDim2.fromScale(p, 0.5),
		Size = UDim2.fromScale(p2, 0.94),
		AspectRatio = 1,
		ZIndex = 101
	}, "Dark")
	local root = panel.Root
	local content = panel.Content
	root.Interactable = false
	content.Interactable = false
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "Icon"
	imageLabel.BackgroundTransparency = 1
	imageLabel.Active = false
	imageLabel.Interactable = false
	imageLabel.Selectable = false
	local icon = data.Icon
	local fit = Enum.ScaleType.Fit
	imageLabel.Image = icon
	imageLabel.ScaleType = fit
	local udim = UDim2.fromScale(0.06, 0.015)
	local udim2 = UDim2.fromScale(0.88, 0.73)
	imageLabel.Position = udim
	imageLabel.Size = udim2
	local content2 = panel.Content
	imageLabel.ZIndex = 106
	imageLabel.Parent = content2

	if data.Outline then
		IconOutline(imageLabel, data.Outline)
	end

	Style.label({
		Parent = panel.Content,
		Name = "Amount",
		Text = data.Text,
		Position = UDim2.fromScale(0.03, 0.72),
		Size = UDim2.fromScale(0.94, 0.25),
		TextColor = Color3.new(1, 1, 1),
		ZIndex = 106
	})
end

return {
	play = function(parent, list, options)
		local v = options or {}
		local v2 = #list == 1
		local aspectRatio = v2 and 1 or 2.15
		local frame = Instance.new("Frame")
		frame.Name = v.Name or "RewardPopup"
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Active = false
		frame.Interactable = false
		frame.Selectable = false
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(0.5, 0.43)
		frame.Size = UDim2.fromScale(aspectRatio * 0.44 / 2.15, 0.18)
		frame.ZIndex = 100
		frame.Parent = parent
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		local fitWithinMaxSize = Enum.AspectType.FitWithinMaxSize
		uiAspectRatioConstraint.AspectRatio = aspectRatio
		uiAspectRatioConstraint.AspectType = fitWithinMaxSize
		uiAspectRatioConstraint.Parent = frame

		for k, v3 in list do
			tile(frame, v3, v2 and 0.5 or 0.255 + (k - 1) * 0.49, v2 and 0.94 or 0.44)
		end

		local uiScale = Instance.new("UIScale")
		uiScale.Scale = v.StartScale or 0.65
		uiScale.Parent = frame
		TweenService:Create(uiScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1
		}):Play()
		TweenService:Create(frame, TweenInfo.new(3, Enum.EasingStyle.Linear), {
			Position = UDim2.fromScale(0.5, 0.35)
		}):Play()
		Reward.confetti(parent)
		task.delay(3, function()
			frame:Destroy()
		end)
		Debris:AddItem(frame, 3.1)
		return frame
	end
}