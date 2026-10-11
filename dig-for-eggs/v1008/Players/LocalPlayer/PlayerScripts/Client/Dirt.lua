local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EarnedPopup = require(script.EarnedPopup)
local Toolbar = require(script.Toolbar)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		task.spawn(Toolbar.start)
		local v = EarnedPopup.new()
		ReplicatedStorage:WaitForChild("DirtEarned").OnClientEvent:Connect(function(p, p2)
			v:Show(p, p2)
		end)
	end
}