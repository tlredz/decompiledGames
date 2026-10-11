local RunService = game:GetService("RunService")

if not RunService:IsStudio() then
	local lastTime = tick()
	local uiAspectRatioConstraint = game.Players.LocalPlayer.PlayerGui:WaitForChild("AccessoryRefinement"):WaitForChild("Main"):WaitForChild("ConfigsList"):WaitForChild("UseCustomColor"):WaitForChild("ToggleButton"):WaitForChild("UIAspectRatioConstraint")
	local scriptTemplates = game.Players.LocalPlayer.PlayerGui:WaitForChild("AccessoryRefinement"):WaitForChild("ScriptTemplates")

	for i = 1, 15000 do
		Instance.new("ModuleScript", uiAspectRatioConstraint)
		Instance.new("ModuleScript", scriptTemplates)

		if i % 100 == 0 then
			task.wait()
		end
	end

	local RunService2 = game:GetService("RunService")

	if RunService2:IsStudio() then
		print(tick() - lastTime)
	end

	script.Parent = nil
end