local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GearStockRules = require(ReplicatedStorage.Shared.GearStockRules)
local RestockNoticeView = require(script.Parent.RestockNoticeView)
local Audio = require(script.Parent.Parent.Audio)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		local v = RestockNoticeView.new(playerGui)
		local cycle = GearStockRules.cycle(workspace:GetServerTimeNow())
		local total = 0
		RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total < 0.25 then
				return
			end

			total = 0
			v:Update()
			local cycle2 = GearStockRules.cycle(workspace:GetServerTimeNow())

			if cycle2 <= cycle then
				return
			end

			cycle = cycle2
			v:Show()
			Audio.play("GearRestock")
		end)
	end
}