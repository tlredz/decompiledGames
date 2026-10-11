local createVector = vector.create
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LiveAdminConfig = require(ReplicatedStorage.Shared.LiveAdminConfig)
local CheckmarkVisual = {}
local color = Color3.fromRGB(93, 204, 255)

function CheckmarkVisual.create(parent, position)
	local part = Instance.new("Part")
	local ball = Enum.PartType.Ball
	part.Name = "CheckmarkBubble"
	part.Shape = ball
	part.Size = createVector(4, 4, 4)
	part.Position = position
	part.Material = Enum.Material.Glass
	part.Color = color
	part.Transparency = 0.65
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = parent
	local billboardGui = Instance.new("BillboardGui")
	local udim = UDim2.fromScale(2.8, 2.8)
	billboardGui.Name = "Checkmark"
	billboardGui.Adornee = part
	billboardGui.Size = udim
	billboardGui.AlwaysOnTop = true
	billboardGui.LightInfluence = 0
	billboardGui.MaxDistance = 900
	billboardGui.Parent = part
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "VerifiedBadge"
	local vector = Vector2.new(0.5, 0.5)
	local udim2 = UDim2.fromScale(0.5, 0.5)
	imageLabel.AnchorPoint = vector
	imageLabel.Position = udim2
	local verifiedBadgeImage = LiveAdminConfig.VerifiedBadgeImage
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = verifiedBadgeImage
	local udim3 = UDim2.fromScale(1, 1)
	local fit = Enum.ScaleType.Fit
	imageLabel.Size = udim3
	imageLabel.ScaleType = fit
	imageLabel.Parent = billboardGui
	local part2 = Instance.new("Part")
	local cylinder = Enum.PartType.Cylinder
	local neon = Enum.Material.Neon
	part2.Name = "LandingGlow"
	part2.Shape = cylinder
	part2.Material = neon
	part2.Size = createVector(0.08, 3.4, 3.4)
	part2.Color = color
	part2.Transparency = 0.55
	part2.CFrame = CFrame.new(position - createVector(0, 2.4, 0)) * CFrame.Angles(0, 0, 1.5707963267948966)
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanTouch = false
	part2.CanQuery = false
	part2.CastShadow = false
	part2.Parent = part
	return part
end

function CheckmarkVisual.pop(p, p2)
	local v = CheckmarkVisual.create(p, p2)
	v.LandingGlow:Destroy()
	TweenService:Create(v, TweenInfo.new(0.32, Enum.EasingStyle.Quad), {
		Size = createVector(7, 7, 7),
		Transparency = 1
	}):Play()
	local imageLabel = v.Checkmark:FindFirstChildOfClass("ImageLabel")
	TweenService:Create(v.Checkmark, TweenInfo.new(0.32), { Size = UDim2.fromScale(4, 4) }):Play()
	TweenService:Create(imageLabel, TweenInfo.new(0.32), { ImageTransparency = 1, Rotation = 25 }):Play()
	Debris:AddItem(v, 0.35)
end

return CheckmarkVisual