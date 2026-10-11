local Style = require(script.Parent.Style)
local Row = require(script.Parent.Row)

local function refresh(state)
	local scroll = state.Scroll

	if state.Refreshing or not scroll.Parent then
		return
	end

	state.Refreshing = true
	debug.profilebegin("Leaderboards.VisibleRows")
	local y = scroll.AbsoluteWindowSize.Y
	local canvasPosition = scroll.CanvasPosition
	local y2 = scroll.Parent.AbsoluteSize.Y

	if y <= 0 or y2 <= 0 then
		debug.profileend()
		state.Refreshing = false
	else
		local count = #state.Items
		local v = math.max(1, count / state.VisibleRows)
		local canvas = v * y / y2
		local v2 = 1 / (state.VisibleRows * v)
		local v3 = math.clamp(canvasPosition.Y, 0, (math.max(0, (v - 1) * y)))

		if state.Canvas ~= canvas then
			scroll.CanvasSize = UDim2.fromScale(0, canvas)
			state.Canvas = canvas
		end

		if canvasPosition.Y ~= v3 then
			scroll.CanvasPosition = Vector2.new(0, v3)
		end

		local v4 = state.VisibleRows + 2
		local v5 = math.clamp(math.floor(v3 / math.max(1, y / state.VisibleRows)), 1, (math.max(1, count - v4 + 1)))
		local v6 = math.min(count, v5 + v4 - 1)

		for i = v5, v6 do
			local v7 = (i - 1) % v4 + 1
			local row = state.Rows[v7]

			if not row then
				row = Row.create(scroll, state.Metric)
				state.Rows[v7] = row
			end

			Row.update(row, state.Items[i], i, state.Metric, v2)
		end

		for _, row in state.Rows do
			if (row.Rank < v5 or v6 < row.Rank) and row.Root.Visible then
				row.Root.Visible = false
			end
		end

		debug.profileend()
		state.Refreshing = false
	end
end

local List = {}

function List.create(p, metric, visibleRows)
	local definition = Style.Definitions[metric]
	local frame = Style.frame(p, "Ranking", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1))
	Style.label(frame, "RankHeading", "#", UDim2.fromScale(0.015, 0), UDim2.fromScale(0.1, 0.045), Style.Muted)
	Style.label(frame, "PlayerHeading", "PLAYER", UDim2.fromScale(0.145, 0), UDim2.fromScale(0.49, 0.045), Style.Muted)
	Style.label(
		frame,
		"ScoreHeading",
		definition.Column,
		UDim2.fromScale(0.67, 0),
		UDim2.fromScale(0.3, 0.045),
		Style.Muted,
		Enum.TextXAlignment.Right
	)
	local scrollingFrame = Instance.new("ScrollingFrame")
	scrollingFrame.Name = "Rows"
	scrollingFrame.BackgroundTransparency = 1
	scrollingFrame.BorderSizePixel = 0
	local udim = UDim2.fromScale(0, 0.065)
	local udim2 = UDim2.fromScale(1, 0.935)
	scrollingFrame.Position = udim
	scrollingFrame.Size = udim2
	scrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.None
	scrollingFrame.CanvasSize = UDim2.fromScale(0, 1)
	scrollingFrame.ScrollingDirection = Enum.ScrollingDirection.Y
	scrollingFrame.ScrollBarImageColor3 = definition.Accent
	scrollingFrame.ScrollBarThickness = 5
	scrollingFrame.VerticalScrollBarInset = Enum.ScrollBarInset.None
	scrollingFrame.Active = true
	scrollingFrame.Selectable = false
	scrollingFrame.ZIndex = frame.ZIndex + 1
	scrollingFrame.Parent = frame
	local v = {
		Root = frame,
		Scroll = scrollingFrame,
		Empty = Style.label(
			frame,
			"Empty",
			"Loading...",
			UDim2.fromScale(0.08, 0.37),
			UDim2.fromScale(0.84, 0.09),
			Style.Muted,
			Enum.TextXAlignment.Center
		),
		Metric = metric,
		VisibleRows = visibleRows,
		Count = 0,
		Items = {},
		Rows = {},
		Canvas = 1
	}
	scrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		refresh(v)
	end)
	scrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
		refresh(v)
	end)
	return v
end

function List:update(p)
	local rows = p.Rows
	local count = #p.Rows
	self.Items = rows
	self.Count = count
	refresh(self)
	local visible = self.Count == 0

	if self.Empty.Visible ~= visible then
		self.Empty.Visible = visible
	end

	local text = p.Status == "Loading" and "Loading..."
		or p.Status == "Unavailable" and "Rankings temporarily unavailable"
		or "No ranked players yet"

	if self.Empty.Text ~= text then
		self.Empty.Text = text
	end
end

function List.page(p, p2)
	local scroll = p.Scroll
	local v = math.max(0, scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y)
	scroll.CanvasPosition = Vector2.new(
		0,
		(math.clamp(scroll.CanvasPosition.Y + p2 * scroll.AbsoluteWindowSize.Y, 0, v))
	)
end

return List