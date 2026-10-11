local CinematicHandler = {}
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("TweenService")
ReplicatedStorage:WaitForChild("ShowdownCutscenes")
local CurrentCamera = workspace.CurrentCamera
local renderSteppedConnection = nil
local v = false

function CinematicHandler.run(instance, flag: boolean?)
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	if flag then
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end

	if instance == nil then
		return
	end

	os.time()
	local runTime = instance:GetAttribute("runTime") or 60
	local _cframe = workspace.CurrentCamera.CFrame
	local total = 0
	workspace.Camera.CameraType = Enum.CameraType.Scriptable
	v = true
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
		total += dt * runTime
		local child = instance.Frames:FindFirstChild((tonumber((math.ceil(total)))))
		local child2 = instance.FOV:FindFirstChild((tonumber((math.ceil(total)))))

		if child and v then
			workspace.CurrentCamera.CFrame = child.Value
			workspace.CurrentCamera.FieldOfView = child2.Value or workspace.CurrentCamera.FieldOfView
		else
			renderSteppedConnection:Disconnect()
		end
	end)
end

function CinematicHandler.stop()
	v = false

	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
	end
end

return CinematicHandler