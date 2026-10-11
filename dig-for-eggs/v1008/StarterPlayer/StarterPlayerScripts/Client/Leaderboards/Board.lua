local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LeaderboardConfig = require(ReplicatedStorage.Shared.LeaderboardConfig)
local Style = require(script.Parent.Style)
local List = require(script.Parent.List)
local InputMode = require(script.Parent.Parent.UI.InputMode)
local Board = {}

function Board.create(adornee, parent)
	local leaderboardMetric = adornee:GetAttribute("LeaderboardMetric")
	local surfaceGui = Instance.new("SurfaceGui")
	local name = leaderboardMetric .. "Leaderboard"
	local front = Enum.NormalId.Front
	surfaceGui.Name = name
	surfaceGui.Adornee = adornee
	surfaceGui.Face = front
	local fixedSize = Enum.SurfaceGuiSizingMode.FixedSize
	local vector = Vector2.new(760, 860)
	surfaceGui.SizingMode = fixedSize
	surfaceGui.CanvasSize = vector
	local viewDistance = LeaderboardConfig.ViewDistance
	surfaceGui.LightInfluence = 0
	surfaceGui.MaxDistance = viewDistance
	surfaceGui.AlwaysOnTop = false
	surfaceGui.Active = true
	surfaceGui.ResetOnSpawn = false
	surfaceGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	surfaceGui.Parent = parent
	local frame = Style.frame(surfaceGui, "Board", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), Style.Background)
	Style.header(frame, Style.Definitions[leaderboardMetric])
	local frame2 = Style.frame(frame, "Body", UDim2.fromScale(0.045, 0.145), UDim2.fromScale(0.91, 0.835))
	local list = List.create(frame2, leaderboardMetric, 8)
	local frame3 = Style.frame(frame, "ControllerPages", UDim2.fromScale(0.3, 0.94), UDim2.fromScale(0.4, 0.045))
	frame3.Visible = false

	for k, v in { -1, 1 } do
		local textButton = Instance.new("TextButton")
		textButton.Name = v == -1 and "Previous" or "Next"
		textButton.Text = ""
		textButton.BackgroundTransparency = 1
		textButton.BorderSizePixel = 0
		textButton.Selectable = false
		local udim = UDim2.fromScale((k - 1) * 0.55, 0)
		local udim2 = UDim2.fromScale(0.45, 1)
		textButton.Position = udim
		textButton.Size = udim2
		textButton.ZIndex = frame3.ZIndex + 1
		textButton.Parent = frame3
		local imageLabel = Instance.new("ImageLabel")
		local fit = Enum.ScaleType.Fit
		imageLabel.Name = "Glyph"
		imageLabel.BackgroundTransparency = 1
		imageLabel.ScaleType = fit
		local getGamepadGlyph = InputMode.getGamepadGlyph
		local v2

		if v == -1 then
			v2 = Enum.KeyCode.ButtonL1
		else
			v2 = Enum.KeyCode.ButtonR1
		end

		imageLabel.Image = getGamepadGlyph(v2)
		local udim3 = UDim2.fromScale(0.55, 1)
		local zIndex = textButton.ZIndex + 1
		imageLabel.Size = udim3
		imageLabel.ZIndex = zIndex
		imageLabel.Parent = textButton
		Style.label(
			textButton,
			"Arrow",
			v == -1 and "↑" or "↓",
			UDim2.fromScale(0.6, 0),
			UDim2.fromScale(0.35, 1),
			Style.Muted,
			Enum.TextXAlignment.Center
		)
		local v3 = v
		textButton.Activated:Connect(function()
			List.page(list, v3)
		end)
	end

	return {
		Gui = surfaceGui,
		Body = frame2,
		Pager = frame3,
		List = list,
		Metric = leaderboardMetric
	}
end

function Board.glyphs(p, visible)
	if p.Pager.Visible == visible then
		return
	end

	p.Pager.Visible = visible
	p.Body.Size = UDim2.fromScale(0.91, visible and 0.775 or 0.835)
end

return Board