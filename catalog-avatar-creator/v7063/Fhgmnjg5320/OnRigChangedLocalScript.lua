local Humanoid = script.Parent:WaitForChild("Humanoid")
local CurrentCamera = workspace.CurrentCamera
CurrentCamera.CameraType = Enum.CameraType.Custom
CurrentCamera.CameraSubject = Humanoid
local animate = script.Parent:WaitForChild("Animate")
animate.Disabled = true
script.Parent.Animate.Disabled = false
Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
task.wait()
script:Destroy()