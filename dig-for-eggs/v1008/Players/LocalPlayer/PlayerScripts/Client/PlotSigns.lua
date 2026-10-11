local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlotConfig = require(ReplicatedStorage.Shared.PlotConfig)
local UI = require(script.Parent:WaitForChild("UI"))
local color = Color3.fromRGB(71, 33, 0)
local v = {}

local function createFace(part, face, parent)
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Name = `PlotSign{face.Name}`
	surfaceGui.Adornee = part
	surfaceGui.Face = face
	surfaceGui.LightInfluence = 0
	surfaceGui.PixelsPerStud = 50
	surfaceGui.ResetOnSpawn = false
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surfaceGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	surfaceGui.Parent = parent
	local v2 = UI.Panel.create({
		Parent = surfaceGui,
		Name = "Card",
		Tone = "Gold",
		Size = UDim2.fromScale(0.92, 0.86)
	})
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "OwnerIcon"
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.BackgroundColor3 = Color3.fromRGB(255, 244, 202)
	imageLabel.BorderSizePixel = 0
	imageLabel.Position = UDim2.fromScale(0.13, 0.5)
	imageLabel.ScaleType = Enum.ScaleType.Crop
	imageLabel.Size = UDim2.fromScale(0.2, 0.8)
	imageLabel.Visible = false
	imageLabel.Parent = v2.Content
	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = 1
	uiAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
	uiAspectRatioConstraint.Parent = imageLabel
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(1, 0)
	uiCorner.Parent = imageLabel
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color
	uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	uiStroke.Thickness = 0.055
	uiStroke.Parent = imageLabel
	return {
		Gui = surfaceGui,
		Icon = imageLabel,
		Label = UI.Panel.label({
			Parent = v2.Content,
			Name = "OwnerName",
			Tone = "Gold",
			Text = "EMPTY",
			Position = UDim2.fromScale(0.02, 0.1),
			Size = UDim2.fromScale(0.96, 0.8),
			StrokeThickness = 0.065
		})
	}
end

local function refresh(state)
	local panel = state.Panel
	local attribute = tonumber(panel:GetAttribute(PlotConfig.SignOwnerUserIdAttribute)) or 0
	local attribute2 = panel:GetAttribute(PlotConfig.SignOwnerNameAttribute)
	local visible = attribute > 0
	state.Token += 1
	local token = state.Token

	for _, face in state.Faces do
		face.Icon.Image = ""
		face.Icon.Visible = visible
		local label = face.Label
		local position

		if visible then
			position = UDim2.fromScale(0.27, 0.1)
		else
			position = UDim2.fromScale(0.02, 0.1)
		end

		label.Position = position
		local label2 = face.Label
		local size

		if visible then
			size = UDim2.fromScale(0.71, 0.8)
		else
			size = UDim2.fromScale(0.96, 0.8)
		end

		label2.Size = size
		face.Label.Text = not visible and "EMPTY" or type(attribute2) ~= "string" and "" or attribute2
	end

	if not visible then
		return
	end

	task.spawn(function()
		local success, result = pcall(function()
			return Players:GetUserThumbnailAsync(attribute, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
		end)

		if not success or v[panel] ~= state or state.Token ~= token then
			return
		end

		for _, face in state.Faces do
			face.Icon.Image = result
		end
	end)
end

local function add(part, playerGui)
	if v[part] or not part:IsA("BasePart") then
		return
	end

	local v2 = {
		Panel = part,
		Token = 0,
		Faces = { createFace(part, Enum.NormalId.Front, playerGui), (createFace(part, Enum.NormalId.Back, playerGui)) },
		Connections = {}
	}
	v[part] = v2

	for _, v3 in { PlotConfig.SignOwnerUserIdAttribute, PlotConfig.SignOwnerNameAttribute } do
		table.insert(v2.Connections, part:GetAttributeChangedSignal(v3):Connect(function()
			refresh(v2)
		end))
	end

	refresh(v2)
end

local function remove(p)
	local v2 = v[p]

	if not v2 then
		return
	end

	v[p] = nil

	for _, connection in v2.Connections do
		connection:Disconnect()
	end

	for _, face in v2.Faces do
		face.Gui:Destroy()
	end
end

return {
	start = function()
		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		local signTag = PlotConfig.SignTag
		CollectionService:GetInstanceAddedSignal(signTag):Connect(function(panel)
			add(panel, playerGui)
		end)
		CollectionService:GetInstanceRemovedSignal(signTag):Connect(remove)

		for _, v2 in CollectionService:GetTagged(signTag) do
			add(v2, playerGui)
		end
	end
}