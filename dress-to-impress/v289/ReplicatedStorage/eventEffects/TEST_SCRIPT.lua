task.wait(10)
print("starting")

while true do
	local parentModule = require(script.Parent)
	parentModule.KATSEYE:OpenDoor({
		workspace:WaitForChild("! Maps"):WaitForChild("Lobby"):WaitForChild("BuildingComplex1"):WaitForChild("Front"):WaitForChild("Bottom"):WaitForChild("doors"):WaitForChild("door2"),
		workspace:WaitForChild("! Maps"):WaitForChild("Lobby"):WaitForChild("BuildingComplex1"):WaitForChild("Front"):WaitForChild("Bottom"):WaitForChild("doors"):WaitForChild("door1")
	})
	task.wait(10)
end