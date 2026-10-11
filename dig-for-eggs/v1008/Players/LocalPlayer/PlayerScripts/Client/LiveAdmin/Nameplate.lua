local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LiveAdminConfig = require(ReplicatedStorage.Shared.LiveAdminConfig)
local vector = Vector2.new(70, 11)

local function createScaledStroke(textLabel, color, thickness) -- 1 equivalent call inferred from this helper
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	uiStroke.Thickness = thickness
	uiStroke.Parent = textLabel
	return uiStroke
end

return function(p, text, p2)
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "DeveloperNameplate"
	billboardGui.Adornee = p
	billboardGui.AlwaysOnTop = true
	billboardGui.LightInfluence = 0
	billboardGui.MaxDistance = LiveAdminConfig.NameplateMaxDistance
	billboardGui.Size = UDim2.fromScale(vector.X, vector.Y)
	billboardGui.StudsOffsetWorldSpace = Vector3.new(0, LiveAdminConfig.AvatarScale * 1.7, 0)
	billboardGui.Parent = p
	local frame = Instance.new("Frame")
	frame.Name = "Content"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundTransparency = 1
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(1, 1)
	frame.Parent = billboardGui
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.Padding = UDim.new(0.018, 0)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Parent = frame
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "VerifiedBadge"
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = LiveAdminConfig.VerifiedBadgeImage
	imageLabel.LayoutOrder = 1
	imageLabel.Size = UDim2.fromScale(0.11, 0.68)
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.Visible = p2 ~= false
	imageLabel.Parent = frame
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
	uiAspectRatioConstraint.Parent = imageLabel
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "DisplayName"
	textLabel.BackgroundTransparency = 1
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.LayoutOrder = 2
	textLabel.RichText = false
	textLabel.Size = UDim2.fromScale(0.42, 0.82)
	textLabel.Text = text
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.TextScaled = true
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.Parent = frame
	createScaledStroke(textLabel, Color3.new(0, 0, 0), 0.075) -- inferred equivalent call
	return billboardGui
end