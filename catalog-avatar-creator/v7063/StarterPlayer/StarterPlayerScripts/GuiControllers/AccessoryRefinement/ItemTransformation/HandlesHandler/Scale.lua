local createVector = vector.create
local Scale = {}

function round_to_nearest(p, p2)
	return math.floor(p / p2 + 0.5) * p2
end

function Scale.BindHandle(_, data, p, p2)
	local v = false
	local vector = Vector3.new()
	data.MouseButton1Down:Connect(function()
		vector = p.Scale
		v = true
		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	end)
	data.MouseDrag:Connect(function(p3, p4: number)
		if v and data.Style == Enum.HandlesStyle.Resize then
			local v2 = round_to_nearest(p4, p2.Scale)
			local scale

			if data.Faces == Faces.new(Enum.NormalId.Top) then
				scale = vector + createVector(1, 1, 1) * v2
			else
				scale = vector + Vector3.FromNormalId(p3) * v2
			end

			p.Scale = scale
		end
	end)
	data.MouseButton1Up:Connect(function()
		v = false
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end)
end

return Scale