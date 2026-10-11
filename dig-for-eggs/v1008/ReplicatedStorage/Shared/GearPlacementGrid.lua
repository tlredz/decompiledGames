local DigConfig = require(script.Parent.DigConfig)
local v = math.round(DigConfig.Radius * 2 / DigConfig.CellSize)
return {
	snap = function(cframe, p)
		local pointToObjectSpace = cframe:PointToObjectSpace(p)

		if math.abs(pointToObjectSpace.X) > DigConfig.Radius or math.abs(pointToObjectSpace.Z) > DigConfig.Radius then
			return nil
		end

		local function centre(p2) -- 2 equivalent calls inferred from this helper
			local v2 = math.clamp(math.floor((p2 + DigConfig.Radius) / DigConfig.CellSize), 0, v - 1)
			return -DigConfig.Radius + (v2 + 0.5) * DigConfig.CellSize
		end

		local v2 = centre(pointToObjectSpace.X) -- inferred equivalent call
		local y = pointToObjectSpace.Y
		return cframe:PointToWorldSpace((Vector3.new(v2, y, centre(pointToObjectSpace.Z)))) -- inferred equivalent call
	end
}