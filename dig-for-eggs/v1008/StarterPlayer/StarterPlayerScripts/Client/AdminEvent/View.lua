local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AdminEventConfig = require(ReplicatedStorage.Shared.AdminEventConfig)
local Primitives = require(script.Parent.Parent.UI.Primitives)
local Theme = require(script.Parent.Parent.UI.Theme)

local function surface(adornee, face, canvasSize, parent)
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Name = "AdminEvent" .. adornee.Name .. face.Name
	surfaceGui.Adornee = adornee
	surfaceGui.Face = face
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	surfaceGui.CanvasSize = canvasSize
	local viewDistance = AdminEventConfig.ViewDistance
	surfaceGui.LightInfluence = 0
	surfaceGui.MaxDistance = viewDistance
	surfaceGui.AlwaysOnTop = false
	local sibling = Enum.ZIndexBehavior.Sibling
	surfaceGui.ResetOnSpawn = false
	surfaceGui.ZIndexBehavior = sibling
	surfaceGui.Parent = parent
	return surfaceGui
end

local View = {}

function View.create(adornee, adornee2, face, parent)
	local gui = surface(adornee, face, Vector2.new(1600, 900), parent)
	local fullImage = Primitives.fullImage("Thumbnail", gui, 1)
	fullImage.ScaleType = Enum.ScaleType.Fit
	local v = surface(adornee2, face, Vector2.new(1800, 170), parent)
	local textLabel = Instance.new("TextLabel")
	textLabel.Name = "Countdown"
	textLabel.Text = ""
	local vector = Vector2.new(0.5, 0.5)
	local udim = UDim2.fromScale(0.5, 0.5)
	textLabel.AnchorPoint = vector
	textLabel.Position = udim
	textLabel.Size = UDim2.fromScale(0.9, 0.82)
	textLabel.BackgroundTransparency = 1
	textLabel.TextScaled = true
	textLabel.AutoLocalize = false
	local bold = Theme.Fonts.Bold
	local color = Color3.fromRGB(255, 225, 130)
	textLabel.FontFace = bold
	textLabel.TextColor3 = color
	Primitives.inert(textLabel)
	Primitives.stroke(textLabel, Color3.fromRGB(3, 7, 15), 0.08, 0)
	textLabel.Parent = v
	return { Gui = gui, Image = fullImage, TimerGui = v, Timer = textLabel }
end

function View.update(data, p, data2)
	local gui = data.Gui
	local timerGui = data.TimerGui
	local enabled = p < data2.EndsAt
	local enabled2 = p < data2.EndsAt
	gui.Enabled = enabled
	timerGui.Enabled = enabled2
	data.Image.Image = data2.ThumbnailImage
	local v = data2.HasStarted and 0 or math.max(0, (math.ceil(data2.StartsAt - p)))
	local v2 = math.floor(v / 86400)
	local v3 = math.floor(v / 3600) % 24
	local v4 = math.floor(v / 60) % 60
	local v5 = v % 60
	local timer = data.Timer
	local text

	if v == 0 then
		text = "LIVE NOW"
	elseif v2 > 0 then
		text = string.format("%dd %02dh %02dm %02ds", v2, v3, v4, v5)
	elseif v3 > 0 then
		text = string.format("%dh %02dm %02ds", v3, v4, v5)
	elseif v4 > 0 then
		text = string.format("%dm %02ds", v4, v5)
	else
		text = string.format("%ds", v5)
	end

	timer.Text = text
end

return View