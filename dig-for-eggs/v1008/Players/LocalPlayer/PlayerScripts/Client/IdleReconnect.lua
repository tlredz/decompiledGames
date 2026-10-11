local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local IdleReconnectConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("IdleReconnectConfig"))
local v = false
return {
	start = function()
		if v or RunService:IsStudio() then
			return
		end

		v = true
		local localPlayer = Players.LocalPlayer
		local child = ReplicatedStorage:WaitForChild(IdleReconnectConfig.RemoteName)
		local lastTime = os.clock()
		local now = -1e999
		local v2 = false

		local function report(p) -- 4 equivalent calls inferred from this helper
			now = os.clock()
			child:FireServer(p)
		end

		local function input()
			lastTime = os.clock()

			if v2 or lastTime - now >= IdleReconnectConfig.ActivityReportSeconds then
				report(0) -- inferred equivalent call
			end

			v2 = false
		end

		UserInputService.InputBegan:Connect(input)
		UserInputService.InputChanged:Connect(input)
		UserInputService.InputEnded:Connect(input)
		localPlayer.Idled:Connect(function(p)
			v2 = true
			report(p) -- inferred equivalent call
		end)
		report(0) -- inferred equivalent call
		task.spawn(function()
			while localPlayer.Parent == Players do
				task.wait(IdleReconnectConfig.WatchdogSeconds)

				if now < lastTime and os.clock() - now >= IdleReconnectConfig.ActivityReportSeconds then
					report(os.clock() - lastTime) -- inferred equivalent call
				end
			end
		end)
	end
}