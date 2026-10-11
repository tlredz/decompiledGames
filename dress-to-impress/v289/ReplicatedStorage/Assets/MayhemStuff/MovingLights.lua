local RunService = game:GetService("RunService")
game:GetService("TweenService")
local heartbeatConnection = nil

local function resetConn() -- 2 equivalent calls inferred from this helper
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
end

local MovingLights = {}

function MovingLights.MoveLoop(_, instance)
	local movingLights = instance:WaitForChild("MovingLights")
	local v = {
		[movingLights:WaitForChild("Bottom")] = {
			StartAngleOffset = CFrame.Angles(-1.0471975511965976, 0, 0),
			LoopStartOffset = CFrame.Angles(-0.17453292519943295, 0, 0),
			LoopMovement = CFrame.Angles(0.5235987755982988, 0, 0)
		},
		[movingLights:WaitForChild("Top")] = {
			StartAngleOffset = CFrame.Angles(1.0471975511965976, 0, 0),
			LoopStartOffset = CFrame.Angles(0.17453292519943295, 0, 0),
			LoopMovement = CFrame.Angles(-0.5235987755982988, 0, 0)
		}
	}

	for k, v2 in v do
		for _, model in k:GetChildren() do
			if not model:IsA("Model") then
				continue
			end

			if not model:GetAttribute("DefaultCFrame") then
				model:SetAttribute("DefaultCFrame", model:GetPivot())
			end

			model:PivotTo(model:GetAttribute("DefaultCFrame") * v2.LoopStartOffset)
		end
	end

	local lastTime = tick()
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		local v2 = tick() - lastTime

		if instance:IsDescendantOf(workspace) then
			for k, v3 in v do
				for _, model in k:GetChildren() do
					if not model:IsA("Model") then
						continue
					end

					local v4 = model:GetAttribute("DefaultCFrame") * v3.LoopStartOffset * v3.LoopMovement
					local v5 = math.sin(v2)
					local lerped = model:GetAttribute("DefaultCFrame"):Lerp(v4, v5)
					model:PivotTo((model:GetPivot():Lerp(lerped, 0.2 * dt * 60)))
				end
			end
		else
			resetConn() -- inferred equivalent call
		end
	end)
end

function MovingLights.EndLoop(_)
	resetConn() -- inferred equivalent call
end

return MovingLights