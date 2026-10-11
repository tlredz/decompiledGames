local parent = script.Parent
local RunService = game:GetService("RunService")
RunService.RenderStepped:Connect(function(dt)
	parent.Offset = Vector2.new(parent.Offset.X + 0.7 * dt, 0)

	if parent.Offset.X >= 1 then
		parent.Rotation = parent.Rotation == 180 and 0 or 180
		parent.Offset = Vector2.new(-1, 0)
	end
end)