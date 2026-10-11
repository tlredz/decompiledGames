local StarterGui = game:GetService("StarterGui")

repeat
	task.wait(0.5)
until pcall(function()
	StarterGui:SetCore("ResetButtonCallback", false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
end)