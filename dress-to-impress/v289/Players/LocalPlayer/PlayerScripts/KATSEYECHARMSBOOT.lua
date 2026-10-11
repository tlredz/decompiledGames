local handlers = script:WaitForChild("handlers")
game:GetService("CollectionService")
game:GetService("ContentProvider")
game:GetService("Debris")
game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
require(ReplicatedStorage.Utilities.GetRemoteEvent)
task.wait(1)
local modulesByName = {}

for _, moduleScript in pairs(handlers:GetChildren()) do
	local name = moduleScript.Name
	local module = require(moduleScript)
	modulesByName[name] = module
	modulesByName[moduleScript.Name]:init()
end