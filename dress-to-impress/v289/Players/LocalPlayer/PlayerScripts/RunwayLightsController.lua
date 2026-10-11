if
	workspace:WaitForChild("! Maps"):WaitForChild("! Runway"):FindFirstChild("Lights")
	and workspace["! Maps"]["! Runway"]:FindFirstChild("Lights"):FindFirstChild("Controller")
then
	local Controller = require(workspace["! Maps"]["! Runway"]:FindFirstChild("Lights"):FindFirstChild("Controller"))
	Controller.Init()
end