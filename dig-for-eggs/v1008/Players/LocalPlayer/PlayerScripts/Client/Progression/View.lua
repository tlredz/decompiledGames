local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local LiveAdminConfig = require(ReplicatedStorage2.Shared.LiveAdminConfig)
local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
local CheckmarkContestConfig = require(ReplicatedStorage3.Shared.CheckmarkContestConfig)

local function label(parent, name, position, size, text)
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = name
	textLabel.BackgroundTransparency = 1
	textLabel.Position = position
	textLabel.Size = size
	textLabel.Text = text
	textLabel.TextScaled = true
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.TextColor3 = Color3.fromRGB(255, 252, 233)
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.Parent = parent
	local uiStroke = Instance.new("UIStroke")
	uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	uiStroke.Thickness = 0.055
	uiStroke.Color = Color3.fromRGB(32, 36, 26)
	uiStroke.Parent = textLabel
	return textLabel
end

local function panel(screenGui, size, position, aspectRatio) -- 1 equivalent call inferred from this helper
	local frame = Instance.new("Frame")
	frame.Size = size
	frame.Position = position
	frame.BackgroundTransparency = 1
	frame.Parent = screenGui
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = aspectRatio
	uiAspectRatioConstraint.Parent = frame
	return frame
end

local function currency(parent, name, image, textColor, p)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Size = UDim2.fromScale(1, 0.35200000000000004)
	frame.AnchorPoint = Vector2.new(0, 0.5)
	frame.Position = UDim2.fromScale(0, (p + 0.22) * 0.8)
	frame.BackgroundTransparency = 1
	frame.Parent = parent
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.BackgroundTransparency = 1
	imageLabel.Position = UDim2.fromScale(0, 0.02)
	imageLabel.Size = UDim2.fromScale(0.25, 0.96)
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.Image = image
	imageLabel.Parent = frame
	local parent2 = label(frame, "Value", UDim2.fromScale(0.28, 0.04), UDim2.fromScale(0.72, 0.92), "...")
	parent2.FontFace = Font.new(
		Font.fromEnum(Enum.Font.GothamBlack).Family,
		Enum.FontWeight.Heavy,
		Enum.FontStyle.Italic
	)
	parent2.TextColor3 = textColor
	local uiStroke = parent2:FindFirstChildOfClass("UIStroke")
	uiStroke.Color = Color3.new(0, 0, 0)
	uiStroke.Thickness = 0.08
	local uiScale = Instance.new("UIScale")
	uiScale.Name = "PopScale"
	uiScale.Parent = frame
	return frame
end

return {
	create = function(parent)
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "ProgressionHud"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 5
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		screenGui.Parent = parent
		local parent2 = panel( -- inferred equivalent call
			screenGui,
			UDim2.fromScale(0.171875, 0.22499999999999998),
			UDim2.fromScale(0.015, 0.98),
			1.7600000000000002
		)
		parent2.Name = "CurrencyCounters"
		parent2.AnchorPoint = Vector2.new(0, 1)
		local v = {
			[CheckmarkContestConfig.CurrencyAttribute] = currency(
				parent2,
				CheckmarkContestConfig.CurrencyAttribute,
				LiveAdminConfig.VerifiedBadgeImage,
				Color3.fromRGB(107, 220, 255),
				-0.54
			),
			DigPower = currency(parent2, "DigPower", ProgressionConfig.PowerIcon, Color3.fromRGB(255, 230, 40), 0),
			Cash = currency(parent2, "Cash", ProgressionConfig.CashIcon, Color3.fromRGB(80, 255, 27), 0.54)
		}
		v[CheckmarkContestConfig.CurrencyAttribute].Visible = false
		local parent3 = label(
			parent2,
			"OfflineCashNotice",
			UDim2.fromScale(0.01, 0.816),
			UDim2.fromScale(0.98, 0.176),
			"Cash Earns Offline"
		)
		parent3.TextColor3 = Color3.new(1, 1, 1)
		local uiStroke = parent3:FindFirstChildOfClass("UIStroke")
		uiStroke.Color = Color3.fromRGB(8, 38, 18)
		uiStroke.Thickness = 0.07
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Color = ColorSequence.new(Color3.fromRGB(142, 255, 116), Color3.fromRGB(18, 190, 67))
		uiGradient.Rotation = 90
		uiGradient.Parent = parent3
		return v
	end
}