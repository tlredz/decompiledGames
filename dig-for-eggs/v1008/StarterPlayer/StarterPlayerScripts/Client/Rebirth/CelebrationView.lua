local UI = require(script.Parent.Parent.UI)
local Primitives = require(script.Parent.Parent.UI.Primitives)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local RebirthConfig = require(Shared.RebirthConfig)
local ProgressionConfig = require(Shared.ProgressionConfig)

local function image(p, p2, image2, position, size, p3) -- 3 equivalent calls inferred from this helper
	local fullImage = Primitives.fullImage(p2, p, p3)
	local fit = Enum.ScaleType.Fit
	fullImage.Image = image2
	fullImage.Position = position
	fullImage.Size = size
	fullImage.ScaleType = fit
	return fullImage
end

local function text(canvasGroup, name, text2, p, p2, color)
	return UI.Panel.label({
		Parent = canvasGroup,
		Name = name,
		Text = text2,
		Position = UDim2.fromScale(0.02, p),
		Size = UDim2.fromScale(0.96, p2),
		TextColor = color,
		ZIndex = 24,
		StrokeColor = Color3.new(0, 0, 0),
		StrokeThickness = 0.065
	})
end

return {
	create = function(parent, p, p2)
		local fullFrame = Primitives.fullFrame("CelebrationDim", parent, 1)
		fullFrame.BackgroundColor3 = Color3.fromRGB(16, 9, 30)
		fullFrame.BackgroundTransparency = 1
		local fullFrame2 = Primitives.fullFrame("ImpactFlash", parent, 30)
		fullFrame2.BackgroundColor3 = Color3.fromRGB(239, 213, 255)
		fullFrame2.BackgroundTransparency = 1
		local canvasGroup = Instance.new("CanvasGroup")
		local vector = Vector2.new(0.5, 0.5)
		local udim = UDim2.fromScale(0.5, 0.43)
		canvasGroup.Name = "RebirthReveal"
		canvasGroup.AnchorPoint = vector
		canvasGroup.Position = udim
		canvasGroup.Size = UDim2.fromScale(0.74, 0.58)
		canvasGroup.BackgroundTransparency = 1
		canvasGroup.GroupTransparency = 1
		canvasGroup.Active = false
		canvasGroup.Interactable = false
		canvasGroup.Selectable = false
		canvasGroup.ZIndex = 20
		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
		local fitWithinMaxSize = Enum.AspectType.FitWithinMaxSize
		uiAspectRatioConstraint.AspectRatio = 1.15
		uiAspectRatioConstraint.AspectType = fitWithinMaxSize
		uiAspectRatioConstraint.Parent = canvasGroup
		canvasGroup.Parent = parent
		local uiScale = Instance.new("UIScale")
		uiScale.Scale = p2 and 1 or 0.25
		uiScale.Parent = canvasGroup
		local rays = image( -- inferred equivalent call
			canvasGroup,
			"Rays",
			UI.Theme.Assets.MenuHeaderEffect,
			UDim2.fromScale(0.5, 0.39),
			UDim2.fromScale(0.92, 0.82),
			21
		)
		rays.ImageColor3 = Color3.fromRGB(204, 133, 255)
		rays.ImageTransparency = 0.28
		local icon = image( -- inferred equivalent call
			canvasGroup,
			"RebirthIcon",
			UI.HudIcons.Rebirth,
			UDim2.fromScale(0.5, 0.4),
			UDim2.fromScale(0.43, 0.44),
			23
		)
		icon.Rotation = p2 and 0 or -40
		text(canvasGroup, "Title", `REBIRTH {p}!`, 0.025, 0.16, Color3.new(1, 1, 1))
		text(canvasGroup, "Permanent", "PERMANENT BOOSTS", 0.67, 0.07, Color3.fromRGB(230, 202, 255))
		local rewards = {}

		for k, v in {
			{ ProgressionConfig.CashIcon, "CASH", "Green" },
			{ ProgressionConfig.PowerIcon, "DIG POWER", "Blue" }
		} do
			local v2 = UI.Panel.create({
				Parent = canvasGroup,
				Name = v[2],
				Tone = v[3],
				Position = UDim2.fromScale(0.26 + (k - 1) * 0.48, 0.86),
				Size = UDim2.fromScale(0.44, 0.2),
				ContentPadding = 0.04,
				CornerRadius = 0.06,
				ZIndex = 23
			})
			v2.Root.Visible = false
			Primitives.inert(v2.Root)
			image(v2.Content, "Icon", v[1], UDim2.fromScale(0.17, 0.5), UDim2.fromScale(0.28, 0.82), 28) -- inferred equivalent call
			UI.Panel.label({
				Parent = v2.Content,
				Name = "Bonus",
				Text = `+{RebirthConfig.BonusPerRebirth * 100}%\n{v[2]}`,
				Position = UDim2.fromScale(0.33, 0.06),
				Size = UDim2.fromScale(0.64, 0.88),
				ZIndex = 28,
				StrokeColor = Color3.new(0, 0, 0),
				StrokeThickness = 0.055
			})
			local uiScale2 = Instance.new("UIScale")
			local root = v2.Root
			uiScale2.Scale = p2 and 1 or 0.3
			uiScale2.Parent = root
			table.insert(rewards, { Root = v2.Root, Scale = uiScale2 })
		end

		return {
			Group = canvasGroup,
			Scale = uiScale,
			Icon = icon,
			Rays = rays,
			Dim = fullFrame,
			Flash = fullFrame2,
			Rewards = rewards
		}
	end
}