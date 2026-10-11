local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local vector = Vector2.new(0.5, 0.5)

function GetLayoutArea(p)
	local parent = p.Parent
	local absolutePosition = parent.AbsolutePosition
	local absoluteSize = parent.AbsoluteSize
	local uiPadding = parent:FindFirstChildOfClass("UIPadding")
	local left, right, top, bottom

	if uiPadding then
		left = uiPadding.PaddingLeft.Offset + uiPadding.PaddingLeft.Scale * absoluteSize.X
		right = uiPadding.PaddingRight.Offset + uiPadding.PaddingRight.Scale * absoluteSize.X
		top = uiPadding.PaddingTop.Offset + uiPadding.PaddingTop.Scale * absoluteSize.Y
		bottom = uiPadding.PaddingBottom.Offset + uiPadding.PaddingBottom.Scale * absoluteSize.Y
		absolutePosition += Vector2.new(left, top)
		absoluteSize -= Vector2.new(left + right, top + bottom)
	else
		left = 0
		right = 0
		top = 0
		bottom = 0
	end

	return absolutePosition, absoluteSize, {
		Left = left,
		Right = right,
		Top = top,
		Bottom = bottom
	}
end

function ConvertPositionToOffset(state)
	local v = GetLayoutArea(state)
	local v2 = state.AbsolutePosition - v
	state.AnchorPoint = vector
	state.Position = UDim2.fromOffset(v2.X + state.AbsoluteSize.X * vector.X, v2.Y + state.AbsoluteSize.Y * vector.Y)
end

function IsPositionUsingOffsetOnly(p)
	return p.Position.X.Scale == 0 and p.Position.Y.Scale == 0
end

function BoundToScreen(p, p2)
	local _, v, v2 = GetLayoutArea(p)
	local anchorPoint = p.AnchorPoint

	local function Clamp(offset, min, p3) -- 2 equivalent calls inferred from this helper
		return (math.clamp(offset, min, (math.max(min, p3))))
	end

	return UDim2.fromOffset(
		Clamp( -- inferred equivalent call
			p2.X.Offset,
			-v2.Left + p.AbsoluteSize.X * anchorPoint.X,
			v.X + v2.Right - p.AbsoluteSize.X * (1 - anchorPoint.X)
		),
		Clamp( -- inferred equivalent call
			p2.Y.Offset,
			-v2.Top + p.AbsoluteSize.Y * anchorPoint.Y,
			v.Y + v2.Bottom - p.AbsoluteSize.Y * (1 - anchorPoint.Y)
		)
	)
end

function SetupDraggableGuiObject(instance)
	(instance:FindFirstChild("DragInputRegion") or instance).InputBegan:Connect(function(input)
		if
			input.UserInputState == Enum.UserInputState.Begin
			and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
		then
			ConvertPositionToOffset(instance)
			instance:SetAttribute("Dragging", true)
			local position = instance.Position
			local mouseLocation = UserInputService:GetMouseLocation()
			local inputChangedConnection = UserInputService.InputChanged:Connect(function(_, _)
				local v = UserInputService:GetMouseLocation() - mouseLocation
				local v2 = position + UDim2.fromOffset(v.X, v.Y)
				instance.Position = BoundToScreen(instance, v2)
			end)
			local inputEndedConnection = nil
			inputEndedConnection = UserInputService.InputEnded:Connect(function(_, _)
				inputChangedConnection:Disconnect()
				inputChangedConnection = nil
				inputEndedConnection:Disconnect()
				inputEndedConnection = nil
				instance:SetAttribute("Dragging", nil)
			end)
		end
	end)
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		if IsPositionUsingOffsetOnly(instance) then
			instance.Position = BoundToScreen(instance, instance.Position)
		end
	end)
end

CollectionService:GetInstanceAddedSignal("DraggableGuiObject"):Connect(SetupDraggableGuiObject)

for _, v in pairs(CollectionService:GetTagged("DraggableGuiObject")) do
	SetupDraggableGuiObject(v)
end