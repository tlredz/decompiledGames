local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FormatNumber = require(ReplicatedStorage.Shared.FormatNumber)
local Primitives = require(script.Parent.Parent.UI.Primitives)
local Style = require(script.Parent.Style)
local Row = {}

function Row.create(p, p2)
	local frame = Style.frame(p, "Rank", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1))
	Primitives.corner(frame, 0.1)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Enabled = false
	uiGradient.Rotation = 12
	uiGradient.Parent = frame
	return {
		Root = frame,
		Gradient = uiGradient,
		Outline = Primitives.stroke(frame, Style.Definitions[p2].Accent, 0.025, 1),
		RankLabel = Style.label(
			frame,
			"Rank",
			"",
			UDim2.fromScale(0.018, 0.19),
			UDim2.fromScale(0.11, 0.61),
			nil,
			nil,
			false
		),
		NameLabel = Style.label(
			frame,
			"Player",
			"",
			UDim2.fromScale(0.15, 0.19),
			UDim2.fromScale(0.48, 0.61),
			nil,
			nil,
			false
		),
		ScoreLabel = Style.label(
			frame,
			"Score",
			"",
			UDim2.fromScale(0.65, 0.19),
			UDim2.fromScale(0.325, 0.61),
			nil,
			Enum.TextXAlignment.Right,
			false
		)
	}
end

function Row.update(state, data, rank, p, pitch)
	if state.Rank ~= rank or state.Pitch ~= pitch then
		state.Root.Position = UDim2.fromScale(0, (rank - 1) * pitch)
	end

	if state.Pitch ~= pitch then
		state.Root.Size = UDim2.fromScale(0.975, pitch * 0.91)
	end

	if state.Rank ~= rank then
		local root = state.Root
		local rankLabel = state.RankLabel
		local formatted = `Rank{rank}`
		local text = tostring(rank)
		root.Name = formatted
		rankLabel.Text = text
	end

	local own = data.UserId == Players.LocalPlayer.UserId
	local medal = Style.Medals[rank]

	if state.Own ~= own or state.Medal ~= medal then
		state.Root.BackgroundTransparency = 0
		local root = state.Root
		local color

		if medal then
			color = Color3.new(1, 1, 1)
		elseif own then
			color = Color3.fromRGB(46, 68, 88)
		else
			color = Color3.fromRGB(33, 46, 63)
		end

		root.BackgroundColor3 = color
		state.Gradient.Enabled = medal ~= nil

		if medal then
			state.Gradient.Color = medal
		end

		state.Outline.Transparency = own and 0 or 1
		local color2

		if medal then
			color2 = Color3.fromRGB(37, 34, 35)
		else
			color2 = Style.Text
		end

		local rankLabel = state.RankLabel
		local nameLabel = state.NameLabel
		local scoreLabel = state.ScoreLabel
		rankLabel.TextColor3 = color2
		nameLabel.TextColor3 = color2
		scoreLabel.TextColor3 = color2
	end

	if state.Name ~= data.Name then
		state.NameLabel.Text = data.Name
	end

	if state.Score ~= data.Score then
		state.ScoreLabel.Text = (p == "Cash" and "$" or "") .. FormatNumber(data.Score)
	end

	state.Rank = rank
	state.Pitch = pitch
	state.Own = own
	state.Medal = medal
	local name = data.Name
	local score = data.Score
	state.Name = name
	state.Score = score

	if not state.Root.Visible then
		state.Root.Visible = true
	end
end

return Row