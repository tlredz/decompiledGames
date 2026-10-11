local RunService = game:GetService("RunService")

if not RunService:IsClient() then
	warn("[RailUtil.Camera] CameraUtil is a client-only module!")
end

local parent = script.Parent
local Fusion_v0_3_0 = require(parent.Parent.Fusion_v0_3_0)
require(parent.FusionUtil)
local CurrentCamera = workspace.CurrentCamera
local v = false
pcall(function()
	local RunService2 = game:GetService("RunService")
	v = RunService2:IsEdit()
end)
local scoped = Fusion_v0_3_0:scoped()
local v2 = {
	Instance = CurrentCamera,
	CameraCFrame = scoped:Value(CurrentCamera.CFrame),
	ViewportSize = scoped:Value(CurrentCamera.ViewportSize),
	ViewportSizeX = scoped:Value(CurrentCamera.ViewportSize.X),
	ViewportSizeY = scoped:Value(CurrentCamera.ViewportSize.Y)
}

if RunService:IsClient() or v then
	CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		v2.ViewportSize:set(CurrentCamera.ViewportSize)
		v2.ViewportSizeX:set(CurrentCamera.ViewportSize.X)
		v2.ViewportSizeY:set(CurrentCamera.ViewportSize.Y)
	end)
	CurrentCamera:GetPropertyChangedSignal("CFrame"):Connect(function()
		v2.CameraCFrame:set(CurrentCamera.CFrame)
	end)
end

function v2.isOnScreen(vector: Vector3, value: number?)
	debug.profilebegin(":IsOnScreen()")
	local v3 = value or 50
	local viewportSize = CurrentCamera.ViewportSize
	local v4 = viewportSize.X + v3
	local v5 = viewportSize.Y + v3
	local worldToViewportPoint = CurrentCamera:WorldToViewportPoint(vector)
	local v6

	if worldToViewportPoint.X >= -v3 and worldToViewportPoint.X <= v4 and worldToViewportPoint.Y >= -v3 then
		v6 = worldToViewportPoint.Y <= v5
	else
		v6 = false
	end

	debug.profileend()
	return v6, worldToViewportPoint.Z
end

return table.freeze(v2)