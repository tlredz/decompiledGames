local createVector = vector.create
local IsPointInArea = {
	Cylinder = function(vector: Vector3, cframe: CFrame, p: number, p2: number)
		local pointToObjectSpace = cframe:PointToObjectSpace(vector)
		return (pointToObjectSpace * createVector(0, 1, 1)).Magnitude <= p
			and pointToObjectSpace.X >= -p2 / 2
			and pointToObjectSpace.X <= p2 / 2
	end,
	Block = function(vector: Vector3, cframe: CFrame, vector2: Vector3)
		local pointToObjectSpace = cframe:PointToObjectSpace(vector)
		return math.abs(pointToObjectSpace.X) <= vector2.X / 2
			and math.abs(pointToObjectSpace.Y) <= vector2.Y / 2
			and math.abs(pointToObjectSpace.Z) <= vector2.Z / 2
	end,
	Sphere = function(vector: Vector3, cframe: CFrame, p: number)
		return (vector - cframe.Position).Magnitude <= p
	end
}

function IsPointInArea.Calculate(_, p: string, vector: Vector3, cframe: CFrame, vector2: Vector3)
	assert(IsPointInArea[p] ~= nil, "Shape is not supported.")

	if p == "Block" then
		return IsPointInArea.Block(vector, cframe, vector2)
	elseif p == "Cylinder" then
		return IsPointInArea.Cylinder(vector, cframe, math.min(vector2.Y, vector2.Z) / 2, vector2.X)
	elseif p == "Sphere" then
		return IsPointInArea.Sphere(vector, cframe, math.min(vector2.X, vector2.Y, vector2.Z) / 2)
	end
end

return IsPointInArea