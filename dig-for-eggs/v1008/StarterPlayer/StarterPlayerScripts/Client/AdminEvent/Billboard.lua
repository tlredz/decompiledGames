local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AdminEventConfig = require(ReplicatedStorage.Shared.AdminEventConfig)

local function createPart(model, name, size, cframe, color, p)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Material = Enum.Material.Plastic
	local topSurface

	if p then
		topSurface = Enum.SurfaceType.Studs
	else
		topSurface = Enum.SurfaceType.Smooth
	end

	part.TopSurface = topSurface
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = model
	return part
end

return function(p)
	local model = Instance.new("Model")
	model.Name = "AdminEventBillboard"
	local color = Color3.fromRGB(18, 28, 42)
	local color2 = Color3.fromRGB(255, 196, 64)
	createPart(model, "Base", createVector(10.6, 0.6, 3.2), p * CFrame.new(0, 0.3, 0), color, true)

	for _, v in { -3.4, 3.4 } do
		createPart(model, "PostFoot", createVector(1.6, 0.4, 1.6), p * CFrame.new(v, 0.8, 0), color, true)
		createPart(model, "Post", createVector(1.05, 3.2, 1.05), p * CFrame.new(v, 2.2, 0), color, true)
	end

	local cframe = p * CFrame.new(0, 6.68125, 0)
	local part = createPart(
		model,
		"StudFrame",
		createVector(10.2, 6.2625, 0.9),
		cframe,
		Color3.fromRGB(29, 43, 61),
		true
	)
	local studs = Enum.SurfaceType.Studs
	local studs2 = Enum.SurfaceType.Studs
	part.FrontSurface = studs
	part.BackSurface = studs2
	createPart(model, "GoldTrim", createVector(9.3, 5.3625, 1), cframe, color2, false)
	local part2 = createPart(model, "Board", createVector(9, 5.0625, 1.1), cframe, color, false)
	local cframe2 = cframe * CFrame.new(0, 3.70625, 0)
	createPart(model, "CountdownTrim", createVector(9.3, 1.15, 1), cframe2, color2, false)
	createPart(model, "Countdown", createVector(9, 0.85, 1.1), cframe2, color, false)
	model.PrimaryPart = part2
	local part3 = createPart(model, "PromptAnchor", createVector(1, 1, 1), p * CFrame.new(0, 2.8, -1.5), color, false)
	part3.Transparency = 1
	part3.CanCollide = false
	part3.CanQuery = false
	local proximityPrompt = Instance.new("ProximityPrompt")
	proximityPrompt.Name = AdminEventConfig.PromptName
	proximityPrompt.ActionText = "Join"
	proximityPrompt.ObjectText = "Upcoming Event"
	local e = Enum.KeyCode.E
	local buttonX = Enum.KeyCode.ButtonX
	proximityPrompt.KeyboardKeyCode = e
	proximityPrompt.GamepadKeyCode = buttonX
	proximityPrompt.Style = Enum.ProximityPromptStyle.Default
	proximityPrompt.ClickablePrompt = true
	proximityPrompt.RequiresLineOfSight = false
	local promptDistance = AdminEventConfig.PromptDistance
	proximityPrompt.HoldDuration = 0
	proximityPrompt.MaxActivationDistance = promptDistance
	proximityPrompt.Enabled = false
	proximityPrompt.Parent = part3
	return model
end