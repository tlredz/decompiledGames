local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/Janitor")
local maid = module.new()
local ToolController = { ToolScripts = {} }

for _, moduleScript in script.Parent.Parent.Tools:GetChildren() do
	if not moduleScript:IsA("ModuleScript") then
		continue
	end

	local toolScripts = ToolController.ToolScripts
	local name = moduleScript.Name
	local module2 = require(moduleScript)
	toolScripts[name] = module2
end

local v = {}

function ToolController._ToolAdded(instance)
	local toolScript = ToolController.ToolScripts[instance.Name .. "_Client"]

	if not toolScript or v[instance] then
		return
	end

	local maid2 = maid:Add(module.new())
	toolScript.ToolAdded(instance, maid2)
	v[instance] = maid2
	maid2:Add(instance.Destroying:Connect(function()
		maid2:Destroy()
		v[instance] = nil
	end))
end

function ToolController._CharacterAdded(_)
	maid:Cleanup()
	local backpack = Players.LocalPlayer:WaitForChild("Backpack")

	for _, tool in backpack:GetChildren() do
		if tool:IsA("Tool") then
			task.spawn(ToolController._ToolAdded, tool)
		end
	end

	maid:Add(backpack.ChildAdded:Connect(function(tool)
		if tool:IsA("Tool") then
			ToolController._ToolAdded(tool)
		end
	end))
end

function ToolController._CharacterRemoving(p)
	if Players.LocalPlayer.Character == p then
		maid:Cleanup()
	end
end

Players.LocalPlayer.CharacterAdded:Connect(ToolController._CharacterAdded)
Players.LocalPlayer.CharacterRemoving:Connect(ToolController._CharacterRemoving)

if Players.LocalPlayer.Character then
	task.spawn(ToolController._CharacterAdded, Players.LocalPlayer.Character)
end

return ToolController