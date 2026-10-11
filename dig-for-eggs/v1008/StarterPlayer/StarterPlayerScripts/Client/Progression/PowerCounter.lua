local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DigStats = require(ReplicatedStorage.Shared.DigStats)
local PowerCounter = {
	value = function(p)
		return DigStats.hitDamage(p)
	end
}

function PowerCounter.bind(p, callback)
	local value = PowerCounter.value(p)
	local total = 0
	RunService.Heartbeat:Connect(function(dt)
		total += dt

		if total < 0.1 then
			return
		end

		total = 0
		local value2 = PowerCounter.value(p)

		if value2 ~= value then
			value = value2
			callback()
		end
	end)
end

return PowerCounter