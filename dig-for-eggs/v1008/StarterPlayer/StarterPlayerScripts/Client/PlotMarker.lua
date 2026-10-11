local createVector = vector.create
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlotConfig = require(ReplicatedStorage.Shared.PlotConfig)
local LocalPlayer = Players.LocalPlayer
local billboardGui = nil
local part = nil

local function destroyMarker() -- 1 equivalent call inferred from this helper
	if billboardGui then
		billboardGui:Destroy()
		billboardGui = nil
	end

	if part then
		part:Destroy()
		part = nil
	end
end

local function getAssignedPlot()
	local attribute = tonumber(LocalPlayer:GetAttribute(PlotConfig.AssignedPlotIndexAttribute))
	local runtimeMap = workspace:FindFirstChild("RuntimeMap")
	local plots = runtimeMap and runtimeMap:FindFirstChild("Plots")

	if not (attribute and plots) then
		return nil
	end

	for _, child in plots:GetChildren() do
		if tonumber(child:GetAttribute(PlotConfig.PlotIndexAttribute)) == attribute then
			return child
		end
	end

	return nil
end

local function createMarker(position)
	part = Instance.new("Part")
	part.Name = "HomeMarkerAnchor"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Locked = true
	part.Size = createVector(1, 1, 1)
	part.Transparency = 1
	part.CFrame = CFrame.new(position)
	part.Parent = workspace
	billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = PlotConfig.HomeMarkerName
	billboardGui.ResetOnSpawn = false
	billboardGui.Adornee = part
	billboardGui.AlwaysOnTop = true
	billboardGui.Active = false
	billboardGui.LightInfluence = 0
	billboardGui.MaxDistance = 2000
	billboardGui.Size = UDim2.new(6, 96, 6, 96)
	billboardGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "Icon"
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = PlotConfig.HomeIconImage
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.Active = false
	imageLabel.Interactable = false
	imageLabel.Selectable = false
	imageLabel.Parent = billboardGui
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "FallbackIcon"
	textLabel.BackgroundTransparency = 1
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.Text = "⌂"
	textLabel.TextColor3 = Color3.fromRGB(255, 221, 72)
	textLabel.TextScaled = true
	textLabel.TextStrokeColor3 = Color3.fromRGB(62, 39, 24)
	textLabel.TextStrokeTransparency = 0
	textLabel.Visible = false
	textLabel.Active = false
	textLabel.Interactable = false
	textLabel.Selectable = false
	textLabel.Parent = billboardGui
	task.spawn(function()
		if not pcall(function()
			ContentProvider:PreloadAsync({ imageLabel }, function(_, p)
				if p ~= Enum.AssetFetchStatus.Success and imageLabel.Parent then
					imageLabel.Visible = false
					textLabel.Visible = true
				end
			end)
		end) and imageLabel.Parent then
			imageLabel.Visible = false
			textLabel.Visible = true
		end
	end)
end

local function refresh()
	local assignedPlot = getAssignedPlot()
	local attribute = assignedPlot and assignedPlot:GetAttribute(PlotConfig.PlotFrameAttribute)
	local position

	if typeof(attribute) == "CFrame" then
		position = attribute.Position
	end

	if typeof(position) == "Vector3" then
		local v = position + createVector(0, 28, 0)

		if billboardGui and part then
			part.CFrame = CFrame.new(v)
		else
			createMarker(v)
		end
	else
		destroyMarker() -- inferred equivalent call
	end
end

return {
	start = function()
		LocalPlayer:GetAttributeChangedSignal(PlotConfig.AssignedPlotIndexAttribute):Connect(refresh)
		workspace.ChildAdded:Connect(function(child)
			if child.Name == "RuntimeMap" then
				task.defer(refresh)
			end
		end)
		refresh()
		task.spawn(function()
			while true do
				task.wait(1)
				refresh()
			end
		end)
	end
}