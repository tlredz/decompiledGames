local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DigStats = require(ReplicatedStorage.Shared.DigStats)
local Animations = require(script.Parent.Animations)
local Audio = require(script.Parent.Parent.Audio)
return {
	new = function()
		local v = nil
		local v2 = 0
		return function(instance)
			if instance:GetAttribute("ToolKind") == "Drill" then
				Animations.swing(instance)
				return
			end

			local now = os.clock()

			if v ~= instance then
				v = instance
				v2 = now
			end

			if now < v2 then
				return
			end

			local v3 = math.max(DigStats.cooldown(Players.LocalPlayer), 0.05)
			v2 = math.max(v2 + v3, now + v3 * 0.25)
			Animations.swing(instance, v3)
			Audio.play("Swing")
		end
	end
}