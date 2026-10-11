local parent = script.Parent
local vector = Vector2.new(0, 1)
local RunService = game:GetService("RunService")
RunService.Heartbeat:Connect(function(dt)
	local v = vector * 10 * dt
	parent.OffsetStudsU += v.X
	parent.OffsetStudsV += v.Y
end)