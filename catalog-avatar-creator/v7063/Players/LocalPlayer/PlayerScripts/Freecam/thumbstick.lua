local createVector = vector.create
game:GetService("Players")
game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local vector = Vector2.new(0, 0)
return {
	Create = function(state, parent, p, callback, callback2, callback3)
		if state.thumbstickFrame then
			state.thumbstickFrame:Destroy()
			state.thumbstickFrame = nil

			if state.onTouchMovedConn then
				state.onTouchMovedConn:Disconnect()
				state.onTouchMovedConn = nil
			end

			if state.onTouchEndedConn then
				state.onTouchEndedConn:Disconnect()
				state.onTouchEndedConn = nil
			end
		end

		local v = math.min(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) <= 500
		state.thumbstickSize = v and 70 or 120
		state.screenPos = v and UDim2.new(0, state.thumbstickSize / 2 - 10, 1, -state.thumbstickSize - 20)
			or UDim2.new(0, state.thumbstickSize / 2, 1, -state.thumbstickSize * 1.75)
		state.thumbstickFrame = Instance.new("Frame")
		state.thumbstickFrame.Name = "ThumbstickFrame"
		state.thumbstickFrame.Active = true
		state.thumbstickFrame.Visible = true
		state.thumbstickFrame.Size = UDim2.new(0, state.thumbstickSize, 0, state.thumbstickSize)
		state.thumbstickFrame.Position = state.screenPos
		state.thumbstickFrame.BackgroundTransparency = 1
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Name = "OuterImage"
		imageLabel.Image = "rbxasset://textures/ui/TouchControlsSheet.png"
		imageLabel.ImageRectOffset = Vector2.new()
		imageLabel.ImageRectSize = Vector2.new(220, 220)
		imageLabel.BackgroundTransparency = 1
		imageLabel.Size = UDim2.new(0, state.thumbstickSize, 0, state.thumbstickSize)
		imageLabel.Position = UDim2.new(0, 0, 0, 0)
		imageLabel.Parent = state.thumbstickFrame
		state.stickImage = Instance.new("ImageLabel")
		state.stickImage.Name = "StickImage"
		state.stickImage.Image = "rbxasset://textures/ui/TouchControlsSheet.png"
		state.stickImage.ImageRectOffset = Vector2.new(220, 0)
		state.stickImage.ImageRectSize = Vector2.new(111, 111)
		state.stickImage.BackgroundTransparency = 1
		state.stickImage.Size = UDim2.new(0, state.thumbstickSize / 2, 0, state.thumbstickSize / 2)
		state.stickImage.Position = UDim2.new(
			0,
			state.thumbstickSize / 2 - state.thumbstickSize / 4,
			0,
			state.thumbstickSize / 2 - state.thumbstickSize / 4
		)
		state.stickImage.ZIndex = 2
		state.stickImage.Parent = state.thumbstickFrame

		if not p then
			state.stickImage.ImageTransparency = 1
			imageLabel.ImageTransparency = 1
		end

		local vector2 = nil
		local v2 = {}

		local function fn(p2)
			if p2 then
				callback2()
				return
			end

			local vector3 = Vector2.new(state.moveVector.X, state.moveVector.Z)
			local v3 = {
				vector3.Y < 0 and Enum.KeyCode.W or Enum.KeyCode.S,
				vector3.X < 0 and Enum.KeyCode.A or Enum.KeyCode.D
			}

			if v2 and #v2 >= 1 then
				for k, v4 in pairs(v2) do
					if v3[k] ~= v4 then
						callback(v4, false)
					end
				end
			end

			for _, v4 in pairs(v3) do
				callback(v4, true)
			end

			v2 = v3
		end

		local function DoMove(direction: Vector2) -- 1 equivalent call inferred from this helper
			local v3 = direction / (state.thumbstickSize / 2)
			local magnitude = v3.magnitude
			local vector3

			if magnitude < 0.05 then
				vector3 = Vector3.new()
			else
				local v4 = v3.unit * ((magnitude - 0.05) / 0.95)
				vector3 = Vector3.new(v4.X, 0, v4.Y)
			end

			state.direction = direction
			state.moveVector = vector3
			fn()
		end

		local function MoveStick(position: Vector3)
			local vector3 = Vector2.new(position.X - vector2.X, position.Y - vector2.Y)
			local magnitude = vector3.magnitude
			local v3 = state.thumbstickFrame.AbsoluteSize.X / 2

			if state.isFollowStick and v3 < magnitude then
				local _ = vector3.unit * v3
			else
				local v4 = math.min(magnitude, v3)
				vector3 = vector3.unit * v4
			end

			state.stickImage.Position = UDim2.new(
				0,
				vector3.X + state.stickImage.AbsoluteSize.X / 2,
				0,
				vector3.Y + state.stickImage.AbsoluteSize.Y / 2
			)
		end

		state.thumbstickFrame.InputBegan:Connect(function(moveTouchObject)
			callback3(true)

			if
				state.moveTouchObject
				or moveTouchObject.UserInputType ~= Enum.UserInputType.Touch
				or moveTouchObject.UserInputState ~= Enum.UserInputState.Begin
			then
				return
			end

			state.moveTouchObject = moveTouchObject
			vector2 = Vector2.new(
				state.thumbstickFrame.AbsolutePosition.X + state.thumbstickFrame.AbsoluteSize.X / 2,
				state.thumbstickFrame.AbsolutePosition.Y + state.thumbstickFrame.AbsoluteSize.Y / 2
			)
			Vector2.new(moveTouchObject.Position.X - vector2.X, moveTouchObject.Position.Y - vector2.Y)
		end)
		state.onTouchMovedConn = UserInputService.TouchMoved:Connect(function(p2, _: boolean)
			if p2 == state.moveTouchObject then
				vector2 = Vector2.new(
					state.thumbstickFrame.AbsolutePosition.X + state.thumbstickFrame.AbsoluteSize.X / 2,
					state.thumbstickFrame.AbsolutePosition.Y + state.thumbstickFrame.AbsoluteSize.Y / 2
				)
				DoMove(Vector2.new(p2.Position.X - vector2.X, p2.Position.Y - vector2.Y)) -- inferred equivalent call
				MoveStick(p2.Position)
			end
		end)
		state.onTouchEndedConn = UserInputService.TouchEnded:Connect(function(otherPart, _)
			if otherPart == state.moveTouchObject then
				state.stickImage.Position = UDim2.new(
					0,
					state.thumbstickFrame.Size.X.Offset / 2 - state.thumbstickSize / 4,
					0,
					state.thumbstickFrame.Size.Y.Offset / 2 - state.thumbstickSize / 4
				)
				callback3(false)
				state.moveVector = createVector(0, 0, 0)
				state.isJumping = false
				state.moveTouchObject = nil
				state.direction = vector
				v2 = {}
				callback2()
			end
		end)
		state.thumbstickFrame.Parent = parent
		return state.thumbstickFrame
	end
}