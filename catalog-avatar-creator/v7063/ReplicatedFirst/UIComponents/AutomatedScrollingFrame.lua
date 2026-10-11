local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Janitor = require(ReplicatedStorage:WaitForChild("RojoPackages"):WaitForChild("Janitor"))
local v = {}

local function IsHolder(guiObject) -- 1 equivalent call inferred from this helper
	return guiObject ~= nil
		and guiObject:IsA("GuiObject")
		and not guiObject:IsA("ScrollingFrame")
		and CollectionService:HasTag(guiObject, "AutomatedScrollingFrame")
end

local function ResolveFrame(scrollingFrame) -- 1 equivalent call inferred from this helper
	if not scrollingFrame:IsA("ScrollingFrame") then
		return scrollingFrame:FindFirstChildOfClass("ScrollingFrame")
	end

	if IsHolder(scrollingFrame.Parent) then -- inferred equivalent call
		return nil
	end

	return scrollingFrame
end

local function GetNonnegativeAttribute(instance, attributeName: string) -- 4 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)

	if type(attribute) == "number" and attribute >= 0 then
		return attribute
	end

	return 0
end

local function GetGhostAttribute(p, attributeName: string) -- 2 equivalent calls inferred from this helper
	local host = p.Host
	local attribute = host:GetAttribute(attributeName)
	local parent = host.Parent

	if attribute == nil and host == p.Frame and parent then
		attribute = parent:GetAttribute(attributeName)
	end

	return attribute
end

local function GetCanvasSize(host, frame, layout)
	local canvasAxis = host:GetAttribute("CanvasAxis")
	local v2 = canvasAxis ~= "X" and canvasAxis ~= "XY" and "Y" or canvasAxis
	local absoluteContentSize = layout.AbsoluteContentSize
	local canvasSize = frame.CanvasSize
	local x = canvasSize.X
	local y = canvasSize.Y

	if v2 == "X" or v2 == "XY" then
		local nonnegativeAttribute = GetNonnegativeAttribute(host, "MinimumCanvasWidth") -- inferred equivalent call
		local x2 = absoluteContentSize.X
		x = UDim.new(
			0,
			(math.ceil((math.max(nonnegativeAttribute, x2 + GetNonnegativeAttribute(host, "CanvasPaddingX"))))) -- inferred equivalent call
		)
	end

	if v2 == "Y" or v2 == "XY" then
		local nonnegativeAttribute = GetNonnegativeAttribute(host, "MinimumCanvasHeight") -- inferred equivalent call
		local y2 = absoluteContentSize.Y
		y = UDim.new(
			0,
			(math.ceil((math.max(nonnegativeAttribute, y2 + GetNonnegativeAttribute(host, "CanvasPaddingY"))))) -- inferred equivalent call
		)
	end

	return UDim2.new(x.Scale, x.Offset, y.Scale, y.Offset)
end

local function QueueUpdate(state)
	if not state.Layout or state.Queued then
		return
	end

	state.Queued = true
	local generation = state.Generation
	task.defer(function()
		if v[state.Host] ~= state or state.Generation ~= generation then
			return
		end

		state.Queued = false
		local frame = state.Frame
		local layout = state.Layout

		if not frame or not layout or layout.Parent ~= frame then
			return
		end

		local canvasSize = GetCanvasSize(state.Host, frame, layout)

		if frame.CanvasSize ~= canvasSize then
			frame.CanvasSize = canvasSize
		end
	end)
end

local function UpdateGhost(p, frame, ghost, parent)
	local v2 = p.Host:GetAttribute("CanvasAxis") == "X"

	local function Along(point: Vector2) -- 8 equivalent calls inferred from this helper
		if v2 then
			return point.X
		end

		return point.Y
	end

	local along = Along(parent.AbsoluteSize) -- inferred equivalent call
	local uiPadding = parent:FindFirstChildOfClass("UIPadding")
	local v3, v4

	if uiPadding then
		local paddingLeft

		if v2 then
			paddingLeft = uiPadding.PaddingLeft
		else
			paddingLeft = uiPadding.PaddingTop
		end

		local paddingRight

		if v2 then
			paddingRight = uiPadding.PaddingRight
		else
			paddingRight = uiPadding.PaddingBottom
		end

		v3 = paddingLeft.Scale * along + paddingLeft.Offset
		v4 = paddingRight.Scale * along + paddingRight.Offset
	else
		v3 = 0
		v4 = 0
	end

	local v5 = along - v3 - v4
	local along2 = Along(frame.AbsoluteCanvasSize) -- inferred equivalent call
	local along3 = Along(frame.AbsoluteWindowSize) -- inferred equivalent call
	local along4 = Along(frame.AbsoluteSize) -- inferred equivalent call
	local v6 = along2 - along3
	local visible

	if v6 >= 1 and along2 > 0 and along4 > 0 then
		visible = v5 > 0
	else
		visible = false
	end

	if ghost.Visible ~= visible then
		ghost.Visible = visible
	end

	if not visible then
		return
	end

	local ghostAttribute = GetGhostAttribute(p, "ScrollbarGhostMinimumLength") -- inferred equivalent call
	local v7 = (type(ghostAttribute) ~= "number" or ghostAttribute < 0) and 16 or ghostAttribute
	local v8 = math.clamp(along4 * along3 / along2, math.min(v7, along4), along4)
	local v9 = math.clamp(Along(frame.CanvasPosition) / v6, 0, 1) -- inferred equivalent call
	local v10 = (Along(frame.AbsolutePosition) - (Along(parent.AbsolutePosition) + v3) + (along4 - v8) * v9 + v8 * Along(ghost.AnchorPoint)) / v5 -- inferred equivalent call
	local v11 = v8 / v5
	local position = ghost.Position
	local size = ghost.Size
	local udim, udim2

	if v2 then
		udim = UDim2.new(v10, 0, position.Y.Scale, position.Y.Offset)
		udim2 = UDim2.new(v11, 0, size.Y.Scale, size.Y.Offset)
	else
		udim = UDim2.new(position.X.Scale, position.X.Offset, v10, 0)
		udim2 = UDim2.new(size.X.Scale, size.X.Offset, v11, 0)
	end

	if position ~= udim then
		ghost.Position = udim
	end

	if size ~= udim2 then
		ghost.Size = udim2
	end
end

local function QueueGhostUpdate(state)
	if not state.Ghost or state.GhostQueued then
		return
	end

	state.GhostQueued = true
	local ghostGeneration = state.GhostGeneration
	task.defer(function()
		if v[state.Host] ~= state or state.GhostGeneration ~= ghostGeneration then
			return
		end

		state.GhostQueued = false
		local frame = state.Frame
		local ghost = state.Ghost
		local parent = frame and frame.Parent

		if not frame or not ghost or not parent or ghost.Parent ~= parent or not parent:IsA("GuiBase2d") then
			return
		end

		UpdateGhost(state, frame, ghost, parent)
	end)
end

local function ClearGhost(state) -- 4 equivalent calls inferred from this helper
	state.GhostGeneration += 1
	state.GhostQueued = false
	state.Ghost = nil

	if state.GhostJanitor then
		state.GhostJanitor:Destroy()
		state.GhostJanitor = nil
	end
end

local function ReconcileGhost(state)
	local ghost2 = nil
	local frame = state.Frame
	local parent = frame and frame.Parent

	if
		frame
		and parent
		and state.Host:GetAttribute("Enabled") ~= false
		and GetGhostAttribute(state, "UsesScrollbarGhost") == true -- inferred equivalent call
	then
		local scrollbarGhost = parent:FindFirstChild("ScrollbarGhost")

		if scrollbarGhost and scrollbarGhost:IsA("GuiObject") and scrollbarGhost ~= frame then
			ghost2 = scrollbarGhost
		end
	end

	if state.Ghost == ghost2 then
		return
	end

	ClearGhost(state) -- inferred equivalent call

	if not (frame and ghost2 and parent) then
		return
	end

	state.Ghost = ghost2
	local maid = Janitor.new()
	state.GhostJanitor = maid

	local function Queue()
		local v2 = state

		if v2.Ghost then
			if v2.GhostQueued then
				return
			end

			v2.GhostQueued = true
			local ghostGeneration = v2.GhostGeneration
			task.defer(function()
				if v[v2.Host] ~= v2 or v2.GhostGeneration ~= ghostGeneration then
					return
				end

				v2.GhostQueued = false
				local frame2 = v2.Frame
				local ghost = v2.Ghost
				local parent2 = frame2 and frame2.Parent

				if
					not frame2
					or not ghost
					or not parent2
					or ghost.Parent ~= parent2
					or not parent2:IsA("GuiBase2d")
				then
					return
				end

				UpdateGhost(v2, frame2, ghost, parent2)
			end)
		end
	end

	for _, propertyName in {
		"CanvasPosition",
		"AbsoluteCanvasSize",
		"AbsoluteWindowSize",
		"AbsoluteSize",
		"AbsolutePosition"
	} do
		maid:Add(frame:GetPropertyChangedSignal(propertyName):Connect(Queue))
	end

	if parent:IsA("GuiBase2d") then
		for _, propertyName in { "AbsoluteSize", "AbsolutePosition" } do
			maid:Add(parent:GetPropertyChangedSignal(propertyName):Connect(Queue))
		end
	end

	local uiPadding = parent:FindFirstChildOfClass("UIPadding")

	if uiPadding then
		maid:Add(uiPadding.Changed:Connect(Queue))
	end

	maid:Add(ghost2:GetPropertyChangedSignal("AnchorPoint"):Connect(Queue))
	maid:Add(ghost2:GetPropertyChangedSignal("Name"):Connect(function()
		ReconcileGhost(state)
	end))

	if state.Ghost then
		if state.GhostQueued then
			return
		end

		state.GhostQueued = true
		local ghostGeneration = state.GhostGeneration
		task.defer(function()
			if v[state.Host] ~= state or state.GhostGeneration ~= ghostGeneration then
				return
			end

			state.GhostQueued = false
			local frame2 = state.Frame
			local ghost = state.Ghost
			local parent2 = frame2 and frame2.Parent

			if not frame2 or not ghost or not parent2 or ghost.Parent ~= parent2 or not parent2:IsA("GuiBase2d") then
				return
			end

			UpdateGhost(state, frame2, ghost, parent2)
		end)
	end
end

local function ReconcileContainer(state)
	if state.ContainerJanitor then
		state.ContainerJanitor:Destroy()
		state.ContainerJanitor = nil
	end

	local frame = state.Frame
	local parent = frame and frame.Parent

	if parent then
		local maid = Janitor.new()
		state.ContainerJanitor = maid

		local function Reconcile() -- 2 equivalent calls inferred from this helper
			ReconcileGhost(state)
		end

		maid:Add(parent.ChildAdded:Connect(function(child)
			if child.Name == "ScrollbarGhost" then
				Reconcile() -- inferred equivalent call
			end
		end))
		maid:Add(parent.ChildRemoved:Connect(function(child)
			if child == state.Ghost then
				Reconcile() -- inferred equivalent call
			end
		end))

		if parent ~= state.Host then
			maid:Add(parent:GetAttributeChangedSignal("UsesScrollbarGhost"):Connect(Reconcile))
			maid:Add(parent:GetAttributeChangedSignal("ScrollbarGhostMinimumLength"):Connect(function()
				local v2 = state

				if v2.Ghost then
					if v2.GhostQueued then
						return
					end

					v2.GhostQueued = true
					local ghostGeneration = v2.GhostGeneration
					task.defer(function()
						if v[v2.Host] ~= v2 or v2.GhostGeneration ~= ghostGeneration then
							return
						end

						v2.GhostQueued = false
						local frame2 = v2.Frame
						local ghost = v2.Ghost
						local parent2 = frame2 and frame2.Parent

						if
							not frame2
							or not ghost
							or not parent2
							or ghost.Parent ~= parent2
							or not parent2:IsA("GuiBase2d")
						then
							return
						end

						UpdateGhost(v2, frame2, ghost, parent2)
					end)
				end
			end))
		end
	end

	ClearGhost(state) -- inferred equivalent call
	ReconcileGhost(state)
end

local function ClearLayout(state) -- 3 equivalent calls inferred from this helper
	state.Generation += 1
	state.Queued = false
	state.Layout = nil

	if state.LayoutJanitor then
		state.LayoutJanitor:Destroy()
		state.LayoutJanitor = nil
	end
end

local function ReconcileLayout(state)
	local frame = state.Frame
	local uiListLayout

	if frame and state.Host:GetAttribute("Enabled") ~= false then
		uiListLayout = frame:FindFirstChildOfClass("UIListLayout")
	end

	if state.Layout == uiListLayout then
		return
	end

	ClearLayout(state) -- inferred equivalent call

	if not (frame and uiListLayout) then
		return
	end

	state.Layout = uiListLayout
	frame.AutomaticCanvasSize = Enum.AutomaticSize.None
	local maid = Janitor.new()
	state.LayoutJanitor = maid
	maid:Add(uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		local v2 = state

		if v2.Layout then
			if v2.Queued then
				return
			end

			v2.Queued = true
			local generation = v2.Generation
			task.defer(function()
				if v[v2.Host] ~= v2 or v2.Generation ~= generation then
					return
				end

				v2.Queued = false
				local frame2 = v2.Frame
				local layout = v2.Layout

				if not frame2 or not layout or layout.Parent ~= frame2 then
					return
				end

				local canvasSize = GetCanvasSize(v2.Host, frame2, layout)

				if frame2.CanvasSize ~= canvasSize then
					frame2.CanvasSize = canvasSize
				end
			end)
		end
	end))
	maid:Add(frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		local v2 = state

		if v2.Layout then
			if v2.Queued then
				return
			end

			v2.Queued = true
			local generation = v2.Generation
			task.defer(function()
				if v[v2.Host] ~= v2 or v2.Generation ~= generation then
					return
				end

				v2.Queued = false
				local frame2 = v2.Frame
				local layout = v2.Layout

				if not frame2 or not layout or layout.Parent ~= frame2 then
					return
				end

				local canvasSize = GetCanvasSize(v2.Host, frame2, layout)

				if frame2.CanvasSize ~= canvasSize then
					frame2.CanvasSize = canvasSize
				end
			end)
		end
	end))

	if state.Layout then
		if state.Queued then
			return
		end

		state.Queued = true
		local generation = state.Generation
		task.defer(function()
			if v[state.Host] ~= state or state.Generation ~= generation then
				return
			end

			state.Queued = false
			local frame2 = state.Frame
			local layout = state.Layout

			if not frame2 or not layout or layout.Parent ~= frame2 then
				return
			end

			local canvasSize = GetCanvasSize(state.Host, frame2, layout)

			if frame2.CanvasSize ~= canvasSize then
				frame2.CanvasSize = canvasSize
			end
		end)
	end
end

local function ReconcileFrame(state)
	local frame = ResolveFrame(state.Host) -- inferred equivalent call

	if state.Frame == frame then
		return
	end

	if state.FrameJanitor then
		state.FrameJanitor:Destroy()
		state.FrameJanitor = nil
	end

	if state.ContainerJanitor then
		state.ContainerJanitor:Destroy()
		state.ContainerJanitor = nil
	end

	ClearLayout(state) -- inferred equivalent call
	ClearGhost(state) -- inferred equivalent call
	state.Frame = frame

	if not frame then
		return
	end

	local maid = Janitor.new()
	state.FrameJanitor = maid
	maid:Add(frame.ChildAdded:Connect(function(uiListLayout)
		if uiListLayout:IsA("UIListLayout") then
			ReconcileLayout(state)
		end
	end))
	maid:Add(frame.ChildRemoved:Connect(function(child)
		if child == state.Layout then
			ReconcileLayout(state)
		end
	end))
	maid:Add(frame:GetPropertyChangedSignal("Parent"):Connect(function()
		ReconcileContainer(state)
	end))
	ReconcileLayout(state)
	ReconcileContainer(state)
end

local function RefreshTaggedChildFrames(instance) -- 2 equivalent calls inferred from this helper
	for _, child in instance:GetChildren() do
		local v2 = v[child]

		if v2 then
			ReconcileFrame(v2)
		end
	end
end

local function Unbind(scrollingFrame)
	local v2 = v[scrollingFrame]

	if not v2 then
		return
	end

	v[scrollingFrame] = nil

	if v2.FrameJanitor then
		v2.FrameJanitor:Destroy()
	end

	if v2.ContainerJanitor then
		v2.ContainerJanitor:Destroy()
	end

	ClearLayout(v2) -- inferred equivalent call
	ClearGhost(v2) -- inferred equivalent call
	v2.Janitor:Destroy()

	if not scrollingFrame:IsA("ScrollingFrame") then
		RefreshTaggedChildFrames(scrollingFrame) -- inferred equivalent call
	end
end

local function Bind(guiObject)
	if not guiObject:IsA("GuiObject") or v[guiObject] then
		return
	end

	local maid = Janitor.new()
	local v2 = {
		Host = guiObject,
		Janitor = maid,
		Frame = nil,
		FrameJanitor = nil,
		LayoutJanitor = nil,
		Layout = nil,
		Queued = false,
		Generation = 0,
		ContainerJanitor = nil,
		GhostJanitor = nil,
		Ghost = nil,
		GhostQueued = false,
		GhostGeneration = 0
	}
	v[guiObject] = v2
	maid:Add(guiObject:GetAttributeChangedSignal("Enabled"):Connect(function()
		ReconcileLayout(v2)
		ReconcileGhost(v2)
	end))

	for _, v3 in {
		"CanvasAxis",
		"CanvasPaddingX",
		"CanvasPaddingY",
		"MinimumCanvasWidth",
		"MinimumCanvasHeight"
	} do
		maid:Add(guiObject:GetAttributeChangedSignal(v3):Connect(function()
			local v4 = v2

			if v4.Layout then
				if v4.Queued then
					return
				end

				v4.Queued = true
				local generation = v4.Generation
				task.defer(function()
					if v[v4.Host] ~= v4 or v4.Generation ~= generation then
						return
					end

					v4.Queued = false
					local frame = v4.Frame
					local layout = v4.Layout

					if not frame or not layout or layout.Parent ~= frame then
						return
					end

					local canvasSize = GetCanvasSize(v4.Host, frame, layout)

					if frame.CanvasSize ~= canvasSize then
						frame.CanvasSize = canvasSize
					end
				end)
			end
		end))
	end

	maid:Add(guiObject:GetAttributeChangedSignal("UsesScrollbarGhost"):Connect(function()
		ReconcileGhost(v2)
	end))

	for _, v3 in { "CanvasAxis", "ScrollbarGhostMinimumLength" } do
		maid:Add(guiObject:GetAttributeChangedSignal(v3):Connect(function()
			local v4 = v2

			if v4.Ghost then
				if v4.GhostQueued then
					return
				end

				v4.GhostQueued = true
				local ghostGeneration = v4.GhostGeneration
				task.defer(function()
					if v[v4.Host] ~= v4 or v4.GhostGeneration ~= ghostGeneration then
						return
					end

					v4.GhostQueued = false
					local frame = v4.Frame
					local ghost = v4.Ghost
					local parent = frame and frame.Parent

					if
						not frame
						or not ghost
						or not parent
						or ghost.Parent ~= parent
						or not parent:IsA("GuiBase2d")
					then
						return
					end

					UpdateGhost(v4, frame, ghost, parent)
				end)
			end
		end))
	end

	if guiObject:IsA("ScrollingFrame") then
		maid:Add(guiObject:GetPropertyChangedSignal("Parent"):Connect(function()
			ReconcileFrame(v2)
		end))
	else
		maid:Add(guiObject.ChildAdded:Connect(function(scrollingFrame)
			if scrollingFrame:IsA("ScrollingFrame") then
				ReconcileFrame(v2)
			end
		end))
		maid:Add(guiObject.ChildRemoved:Connect(function(child)
			if child == v2.Frame then
				ReconcileFrame(v2)
			end
		end))
	end

	maid:Add(guiObject.Destroying:Connect(function()
		Unbind(guiObject)
	end))
	ReconcileFrame(v2)

	if not guiObject:IsA("ScrollingFrame") then
		RefreshTaggedChildFrames(guiObject) -- inferred equivalent call
	end
end

CollectionService:GetInstanceAddedSignal("AutomatedScrollingFrame"):Connect(Bind)
CollectionService:GetInstanceRemovedSignal("AutomatedScrollingFrame"):Connect(Unbind)

for _, v2 in CollectionService:GetTagged("AutomatedScrollingFrame") do
	Bind(v2)
end