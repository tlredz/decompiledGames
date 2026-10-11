local createVector = vector.create
local DigConfig = require(script.Parent.DigConfig)
local OnboardingFindLayout = {
	surface = function(p)
		local v = math.round(DigConfig.Radius * 2 / DigConfig.CellSize)
		local result = {}

		for i = 1, v do
			for j = 1, v do
				table.insert(
					result,
					p * CFrame.new(
						-DigConfig.Radius + (i - 0.5) * DigConfig.CellSize,
						-DigConfig.CellSize / 2,
						-DigConfig.Radius + (j - 0.5) * DigConfig.CellSize
					)
				)
			end
		end

		return result
	end,
	slots = function(p)
		local result = {}

		for k, v in { "Egg", "Treasure" } do
			local frame = p * CFrame.new(
				(k * 2 - 3) * DigConfig.CellSize,
				-DigConfig.CellSize / 2,
				-DigConfig.Radius + DigConfig.CellSize / 2
			)
			result[v] = {
				Frame = frame,
				Support = frame * CFrame.new(0, -DigConfig.CellSize, 0)
			}
		end

		return result
	end,
	matches = function(part, p)
		local isA = part:IsA("BasePart")

		if isA then
			if (part.Position - p.Position).Magnitude < 0.1 then
				isA = (part.Size - createVector(1, 1, 1) * DigConfig.CellSize).Magnitude < 0.1
			else
				isA = false
			end
		end

		return isA
	end
}

function OnboardingFindLayout.onSurface(part, cframe)
	if not part:IsA("BasePart") then
		return false
	end

	local pointToObjectSpace = cframe:PointToObjectSpace(part.Position)
	local v = -DigConfig.Radius + DigConfig.CellSize / 2
	local v2 = v + math.round((pointToObjectSpace.X - v) / DigConfig.CellSize) * DigConfig.CellSize
	local v3 = v + math.round((pointToObjectSpace.Z - v) / DigConfig.CellSize) * DigConfig.CellSize
	return math.abs(v2) <= -v
		and math.abs(v3) <= -v
		and OnboardingFindLayout.matches(part, cframe * CFrame.new(v2, -DigConfig.CellSize / 2, v3))
end

function OnboardingFindLayout.surfacePoint(cframe, p)
	if typeof(p) ~= "Vector3" then
		return false
	end

	local pointToObjectSpace = cframe:PointToObjectSpace(p)
	local halfCellSize = DigConfig.CellSize / 2
	local x = math.abs(pointToObjectSpace.X)
	local y = math.abs(pointToObjectSpace.Y)
	local z = math.abs(pointToObjectSpace.Z)

	if x <= halfCellSize + 0.1 and y <= halfCellSize + 0.1 and z <= halfCellSize + 0.1 then
		local v = math.max(x, y, z)
		return halfCellSize - 0.1 <= v
	else
		return false
	end
end

function OnboardingFindLayout.atApproach(cframe, p)
	local pointToObjectSpace = cframe:PointToObjectSpace(p)
	return math.abs(pointToObjectSpace.X) <= DigConfig.CellSize * 2
		and pointToObjectSpace.Z >= -DigConfig.Radius - 9
		and pointToObjectSpace.Z <= -DigConfig.Radius + DigConfig.CellSize
		and pointToObjectSpace.Y >= -DigConfig.CellSize
		and pointToObjectSpace.Y <= 20
end

return OnboardingFindLayout