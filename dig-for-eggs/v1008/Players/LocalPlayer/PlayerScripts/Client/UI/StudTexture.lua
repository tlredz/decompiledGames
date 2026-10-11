return {
	square = function(instance, instance2, p)
		instance.ScaleType = Enum.ScaleType.Tile

		local function resize()
			local absoluteSize = instance.AbsoluteSize
			local v = instance2.AbsoluteSize.Y * p

			if absoluteSize.X <= 0 or absoluteSize.Y <= 0 or v <= 0 then
				return
			end

			instance.TileSize = UDim2.fromScale(v / absoluteSize.X, v / absoluteSize.Y)
		end

		local absoluteSizeChangedConnection = instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
		local absoluteSizeChangedConnection2 = instance2:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
		instance.Destroying:Once(function()
			absoluteSizeChangedConnection:Disconnect()
			absoluteSizeChangedConnection2:Disconnect()
		end)
		local absoluteSize = instance.AbsoluteSize
		local v = instance2.AbsoluteSize.Y * p

		if not (absoluteSize.X <= 0 or absoluteSize.Y <= 0) then
			if v <= 0 then
				return
			else
				instance.TileSize = UDim2.fromScale(v / absoluteSize.X, v / absoluteSize.Y)
			end
		end
	end
}