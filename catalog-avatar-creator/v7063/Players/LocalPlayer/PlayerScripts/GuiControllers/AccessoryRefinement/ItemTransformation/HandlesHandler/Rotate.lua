local Rotate = {}

function round_to_nearest(p, p2)
	return math.floor(p / p2 + 0.5) * p2
end

function Rotate.BindHandle(_, data, p, instance, p2)
	local flag = false
	local rotation = p.Rotation
	data.Adornee:FindFirstChildWhichIsA("Attachment", true)
	local attachment = instance:FindFirstChildWhichIsA("Attachment", true)
	data.MouseButton1Down:Connect(function()
		rotation = p.Rotation
		flag = true
		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	end)
	data.MouseDrag:Connect(function(p3, p4: number, _: number)
		if flag then
			local cframe = CFrame.fromOrientation(math.rad(rotation.X), math.rad(rotation.Y), (math.rad(rotation.Z)))
			local vectorToObjectSpace = attachment.CFrame:VectorToObjectSpace(Vector3.FromAxis(p3))
			local v = math.rad((round_to_nearest(math.deg(p4), p2.Rotate)))
			local orientation, v2, v3 = (cframe * CFrame.fromAxisAngle(vectorToObjectSpace, v)):ToOrientation()
			p.Rotation = Vector3.new(math.deg(orientation), math.deg(v2), (math.deg(v3)))
		end
	end)
	data.MouseButton1Up:Connect(function()
		flag = false
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end)
end

return Rotate