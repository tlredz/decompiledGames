local UserInputService = game:GetService("UserInputService")
return {
	new = function(callback)
		local v = {
			Backward = 0,
			Forward = 0,
			Last = -1000000000,
			BackwardAt = -1000000000,
			Count = 0
		}
		local v2 = {}
		local connections = {}

		local function move(input)
			local v3 = v2[input]

			if v3 == nil then
				return
			end

			local v4 = input.Position.X - v3
			v.Backward += math.max(0, v4)
			v.Forward += math.max(0, -v4)
			local v5 = v
			local v6 = v2
			local now = os.clock()
			local x = input.Position.X
			v5.Last = now
			v6[input] = x

			if v4 > 2 then
				v.BackwardAt = v.Last
			end
		end

		connections[1] = UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			local v3 = callback()

			if not v3 then
				return
			end

			local absolutePosition = v3.AbsolutePosition
			local absoluteSize = v3.AbsoluteSize
			local position = input.Position

			if
				position.X < absolutePosition.X
				or position.Y < absolutePosition.Y
				or position.X > absolutePosition.X + absoluteSize.X
				or position.Y > absolutePosition.Y + absoluteSize.Y
			then
				return
			end

			if v2[input] == nil then
				v2[input] = position.X
				v.Count += 1
				v.Last = os.clock()
			end
		end)
		connections[2] = UserInputService.InputChanged:Connect(move)
		connections[3] = UserInputService.InputEnded:Connect(function(input)
			if v2[input] == nil then
				return
			end

			move(input)
			v2[input] = nil
			v.Count -= 1
		end)
		connections[4] = UserInputService.WindowFocusReleased:Connect(function()
			table.clear(v2)
			v.Count = 0
			v.Last = -1000000000
		end)

		function v.Stop(_)
			for _, connection in connections do
				connection:Disconnect()
			end

			table.clear(v2)
		end

		return v
	end
}