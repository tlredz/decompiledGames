return {
	aboveJump = function(p, p2)
		local parent = p.Parent

		if
			not parent
			or parent.AbsoluteSize.X <= 0
			or parent.AbsoluteSize.Y <= 0
			or p2.AbsoluteSize.X <= 0
			or p2.AbsoluteSize.Y <= 0
		then
			return false
		end

		local v = math.clamp(p2.AbsoluteSize.X, 64, 88)
		local v2 = v * 0.16
		local v3 = p2.AbsolutePosition.X + p2.AbsoluteSize.X / 2 - v * 0.5
		local v4 = p2.AbsolutePosition.Y - v2 - v
		p.AnchorPoint = Vector2.new(0.5, 0.5)
		p.Position = UDim2.fromScale(
			(v3 - parent.AbsolutePosition.X) / parent.AbsoluteSize.X,
			(v4 + v / 2 - parent.AbsolutePosition.Y) / parent.AbsoluteSize.Y
		)
		p.Size = UDim2.fromScale(v / parent.AbsoluteSize.X, v / parent.AbsoluteSize.Y)
		return true
	end
}