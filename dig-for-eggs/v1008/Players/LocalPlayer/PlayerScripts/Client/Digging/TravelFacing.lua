local createVector = vector.create
return {
	face = function(p)
		local currentCamera = workspace.CurrentCamera

		if typeof(p) ~= "CFrame" or not currentCamera or currentCamera.CameraType == Enum.CameraType.Scriptable then
			return
		end

		local v = math.clamp(currentCamera.CFrame.LookVector.Y, -0.95, 0.95)
		local v2 = p.LookVector * math.sqrt(1 - v * v) + createVector(0, 1, 0) * v
		local v3 = math.max(0.5, (currentCamera.CFrame.Position - currentCamera.Focus.Position).Magnitude)
		local v4 = p.Position + createVector(0, 1.5, 0)
		currentCamera.Focus = CFrame.new(v4)
		currentCamera.CFrame = CFrame.lookAt(v4 - v2 * v3, v4)
	end
}