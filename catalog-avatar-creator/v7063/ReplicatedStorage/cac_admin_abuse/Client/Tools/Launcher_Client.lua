local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
require("@Packages/Janitor")
local module = require("@Shared/Assets")
return {
	ToolAdded = function(p, maid)
		local idle = module.CommandAnimations.DavidBazooka.Idle
		local fire = module.CommandAnimations.DavidBazooka.Fire
		local v = {}
		local flag = false
		maid:Add(p.Equipped:Connect(function()
			if not flag then
				local character = Players.LocalPlayer.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")

				if humanoid then
					v.Idle = humanoid:LoadAnimation(idle)
					v.Idle.Looped = true
					v.Fire = humanoid:LoadAnimation(fire)
					v.Idle:Play()
					flag = true
				end
			end
		end))
		maid:Add(p.Unequipped:Connect(function()
			if flag then
				v.Idle:Stop()
			end
		end))
		maid:Add(function()
			for _, v2 in v do
				v2:Stop()
			end

			v = {}
		end)
	end
}