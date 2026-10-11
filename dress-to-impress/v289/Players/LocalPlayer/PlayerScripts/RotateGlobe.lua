local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local TagHandler = require(ReplicatedStorage.Utilities.TagHandler)
local v = {}
TagHandler:Add("RotateGlobe", function(instance)
	v[instance] = { startTime = tick(), startCF = instance:GetPivot() }
end)
TagHandler:Clean("RotateGlobe", function(p)
	v[p] = nil
end)
RunService.Heartbeat:Connect(function()
	if not next(v) then
		return
	end

	for k, v2 in v do
		local v3 = tick() - v2.startTime
		local startCF = v2.startCF
		local rotation = (startCF * CFrame.Angles(0, math.rad(v3 * 10), 0)).Rotation
		local v4 = startCF.Y + math.sin(v3) * 0.25
		k:PivotTo(CFrame.new(startCF.X, v4, startCF.Z) * rotation)
	end
end)