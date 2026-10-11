local createVector = vector.create
local CollectionService = game:GetService("CollectionService")
local CameraConfig = script.Parent.CameraConfig
local CameraManager = { CAMERA_TAG = script:GetFullName() }

local function cfg(attributeName, color) -- 3 equivalent calls inferred from this helper
	local attribute = CameraConfig:GetAttribute(attributeName)

	if attribute == nil then
		return color
	end

	return attribute
end

function CameraManager.getAll()
	local result = {}

	for _, v in ipairs(CollectionService:GetTagged(CameraManager.CAMERA_TAG)) do
		if v:IsDescendantOf(workspace) then
			table.insert(result, v)
		end
	end

	return result
end

function CameraManager.getViewCFrame(instance)
	return instance and instance:GetAttribute("ViewCFrame")
end

function CameraManager.getLabel(instance)
	return instance and (instance:GetAttribute("CamLabel") or "Camera")
end

function CameraManager.getIndex(instance)
	return instance and (instance:GetAttribute("CamIndex") or 0)
end

function CameraManager.setIndex(instance, camIndex)
	if not instance then
		return
	end

	instance:SetAttribute("CamIndex", camIndex)
end

function CameraManager.setLabel(instance, text)
	if not instance then
		return
	end

	instance:SetAttribute("CamLabel", text)
	local billboardGui = instance:FindFirstChildWhichIsA("BillboardGui", true)
	local textLabel = billboardGui and billboardGui:FindFirstChildWhichIsA("TextLabel")

	if textLabel then
		textLabel.Text = text
	end
end

function CameraManager.setVisible(folder, enabled)
	if not folder then
		return
	end

	for _, descendant in ipairs(folder:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.LocalTransparencyModifier = enabled and 0 or 1
		elseif descendant:IsA("BillboardGui") then
			descendant.Enabled = enabled
		elseif descendant:IsA("ClickDetector") then
			local maxActivationDistance

			if enabled then
				local MAX_ACTIVATION_DISTANCE = CameraConfig:GetAttribute("MAX_ACTIVATION_DISTANCE")
				maxActivationDistance = MAX_ACTIVATION_DISTANCE == nil and 512 or MAX_ACTIVATION_DISTANCE or 0
			else
				maxActivationDistance = 0
			end

			descendant.MaxActivationDistance = maxActivationDistance
		end
	end

	local hoverHighlight = not enabled and folder:FindFirstChild("HoverHighlight")

	if hoverHighlight then
		hoverHighlight:Destroy()
	end
end

function CameraManager.wireHover(parent)
	local clickDetector = parent and parent:FindFirstChildWhichIsA("ClickDetector", true)

	if not clickDetector then
		return
	end

	clickDetector.MouseHoverEnter:Connect(function()
		if parent:GetAttribute("Active") or parent:FindFirstChild("HoverHighlight") then
			return
		end

		local highlight = Instance.new("Highlight")
		highlight.Name = "HoverHighlight"
		highlight.FillColor = cfg("ACCENT_COLOR", Color3.fromRGB(0, 170, 255)) -- inferred equivalent call
		highlight.FillTransparency = 0.6
		highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
		highlight.OutlineTransparency = 0
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.Parent = parent
	end)
	clickDetector.MouseHoverLeave:Connect(function()
		local hoverHighlight = parent:FindFirstChild("HoverHighlight")

		if hoverHighlight then
			hoverHighlight:Destroy()
		end
	end)
end

function CameraManager.place(viewCFrame, value, value2)
	local MARKER_SCALE = CameraConfig:GetAttribute("MARKER_SCALE")
	local v = MARKER_SCALE == nil and 1 or MARKER_SCALE
	local color = cfg("MARKER_COLOR", Color3.fromRGB(22, 24, 30)) -- inferred equivalent call
	local color2 = cfg("ACCENT_COLOR", Color3.fromRGB(0, 170, 255)) -- inferred equivalent call
	local model = Instance.new("Model")
	model.Name = "PlacedCamera"
	local part = Instance.new("Part")
	part.Name = "Body"
	part.Size = createVector(1.1, 0.85, 1.2) * v
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = color
	part.CFrame = viewCFrame * CFrame.new(0, 0, 0.45 * v)
	part.Parent = model
	local part2 = Instance.new("Part")
	part2.Name = "Lens"
	part2.Shape = Enum.PartType.Cylinder
	part2.Size = createVector(0.5, 0.72, 0.72) * v
	part2.Anchored = true
	part2.CanCollide = false
	part2.CastShadow = false
	part2.Material = Enum.Material.Neon
	part2.Color = color2
	part2.CFrame = viewCFrame * CFrame.new(0, 0, -0.2 * v) * CFrame.Angles(0, 1.5707963267948966, 0)
	part2.Parent = model
	model.PrimaryPart = part
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "Label"
	billboardGui.Size = UDim2.fromOffset(128, 27)
	billboardGui.StudsOffset = Vector3.new(0, 3 * v, 0)
	billboardGui.AlwaysOnTop = true
	billboardGui.MaxDistance = 1000
	billboardGui.Parent = part
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextScaled = true
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.TextStrokeTransparency = 0.4
	textLabel.Text = value or "Camera"
	textLabel.Parent = billboardGui
	local clickDetector = Instance.new("ClickDetector")
	local MAX_ACTIVATION_DISTANCE = CameraConfig:GetAttribute("MAX_ACTIVATION_DISTANCE")
	clickDetector.MaxActivationDistance = MAX_ACTIVATION_DISTANCE == nil and 512 or MAX_ACTIVATION_DISTANCE
	clickDetector.Parent = part
	model:SetAttribute("ViewCFrame", viewCFrame)
	model:SetAttribute("CamLabel", value or "Camera")
	model:SetAttribute("CamIndex", value2 or 0)
	model:AddTag(CameraManager.CAMERA_TAG)
	model.Parent = workspace
	return model
end

return CameraManager