local Move = {}

function round_to_nearest(p, p2)
	return math.floor(p / p2 + 0.5) * p2
end

function Move.BindHandle(_, data, p, p2)
	local v = false
	local vector = Vector3.new()
	local cframe = CFrame.new()
	data.MouseButton1Down:Connect(function()
		vector = p.Position
		cframe = data.Adornee.CFrame
		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
		v = true
	end)
	data.MouseDrag:Connect(function(p3, p4: number)
		if v and data.Style == Enum.HandlesStyle.Movement then
			local v2 = round_to_nearest(p4, p2.Move)
			local v3 = (cframe * CFrame.new(Vector3.FromNormalId(p3) * v2)).Position - cframe.Position
			p.Position = vector + v3
		end
	end)
	data.MouseButton1Up:Connect(function()
		v = false
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end)
end

return Move