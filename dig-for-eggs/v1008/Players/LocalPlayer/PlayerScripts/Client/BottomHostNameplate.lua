local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BottomDisplayConfig = require(ReplicatedStorage.Shared.BottomDisplayConfig)
local Theme = require(script.Parent.UI.Theme)
return function(instance)
	local head = instance:FindFirstChild("Head")

	if not (head and head:IsA("BasePart")) then
		return nil
	end

	local hostVerified = instance:GetAttribute("HostVerified") == true
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "BottomHostNameplate"
	billboardGui.Adornee = head
	billboardGui.Size = UDim2.fromScale(4.6, 0.8)
	billboardGui.StudsOffsetWorldSpace = Vector3.new(0, head.Size.Y / 2 + 0.55, 0)
	local bubbleDistance = BottomDisplayConfig.BubbleDistance
	billboardGui.AlwaysOnTop = true
	billboardGui.LightInfluence = 0
	billboardGui.MaxDistance = bubbleDistance
	billboardGui.Enabled = true
	local textLabel = Instance.new("TextLabel")
	local hostDisplayName = instance:GetAttribute("HostDisplayName") or BottomDisplayConfig.HostDisplayName
	textLabel.Name = "DisplayName"
	textLabel.Text = hostDisplayName
	local vector = Vector2.new(0, 0.5)
	local udim = UDim2.fromScale(0, 0.5)
	textLabel.AnchorPoint = vector
	textLabel.Position = udim
	textLabel.Size = UDim2.fromScale(hostVerified and 0.78 or 1, 1)
	textLabel.BackgroundTransparency = 1
	textLabel.TextScaled = true
	local bold = Theme.Fonts.Bold
	local color = Color3.new(1, 1, 1)
	textLabel.FontFace = bold
	textLabel.TextColor3 = color
	local textXAlignment

	if hostVerified then
		textXAlignment = Enum.TextXAlignment.Right
	else
		textXAlignment = Enum.TextXAlignment.Center
	end

	textLabel.TextXAlignment = textXAlignment
	textLabel.Parent = billboardGui
	local uiStroke = Instance.new("UIStroke")
	uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	uiStroke.Thickness = 0.07
	uiStroke.Color = Color3.fromRGB(20, 17, 25)
	uiStroke.Parent = textLabel
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "VerifiedBadge"
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxasset://textures/ui/VerifiedBadgeNameIcon.png"
	local vector2 = Vector2.new(0, 0.5)
	local udim2 = UDim2.fromScale(0.82, 0.5)
	imageLabel.AnchorPoint = vector2
	imageLabel.Position = udim2
	local udim3 = UDim2.fromScale(0.17, 0.9)
	local fit = Enum.ScaleType.Fit
	imageLabel.Size = udim3
	imageLabel.ScaleType = fit
	imageLabel.Visible = hostVerified
	imageLabel.Parent = billboardGui
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.Parent = imageLabel
	billboardGui.Parent = head
	return billboardGui
end