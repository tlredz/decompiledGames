local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
require("@Packages/Janitor")
local module = require("@SFXManager")
return {
	ToolAdded = function(instance, maid)
		local mouse = Players.LocalPlayer:GetMouse()
		local fire = instance:WaitForChild("Fire")
		maid:Add(instance.Equipped:Connect(function()
			module:Play("Guest666BazookaEquip", { Parent = workspace })
		end))
		maid:Add(instance.Activated:Connect(function()
			fire:FireServer(mouse.Hit.Position)
		end))
	end
}