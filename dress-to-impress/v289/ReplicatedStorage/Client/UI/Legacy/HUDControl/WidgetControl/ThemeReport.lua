local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ButtonHandler = require(ReplicatedStorage.LocalModules.ButtonHandler)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local WidgetHandler = require(ReplicatedStorage2.LocalModules.WidgetHandler)
local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
local GetRemoteEvent = require(ReplicatedStorage3.Utilities.GetRemoteEvent)
local Sound = require(ReplicatedStorage3.Utilities.Sound)
local PlayerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local reportTheme = PlayerGui:WaitForChild("Widgets"):WaitForChild("ReportTheme")
local remoteEvent = GetRemoteEvent("ReportCustomTheme")
local reportTheme2 = PlayerGui:WaitForChild("HUD").TopButtonsRight.ReportTheme

local function initUI()
	WidgetHandler.register(reportTheme, reportTheme.No, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.5),
		blur = true
	})
	local flag = false
	ButtonHandler(reportTheme.Yes, function()
		Sound.byName("Click")({ Parent = workspace })

		if flag then
			return
		end

		flag = true
		remoteEvent:FireServer()
		reportTheme2.Visible = false
		WidgetHandler.closeUI(reportTheme)
		task.wait(1)
		flag = false
	end)
end

task.spawn(initUI)
return {}