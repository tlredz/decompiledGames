game:GetService("AdService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
local Utilities = ReplicatedStorage.Utilities
local Controllers = ReplicatedStorage.Client.Controllers
local LocalModules = ReplicatedStorage.LocalModules
require(Controllers.DataController)
local DataController = require(Controllers.DataController)
myReplica = DataController:WaitForMyReplica()
local utilities = ReplicatedStorage.Utilities
local content = ReplicatedStorage.Content
local GetRemoteEvent = require(utilities.GetRemoteEvent)
local remoteEvent = GetRemoteEvent("DailyLoginDebug")
script.Parent.MouseButton1Down:connect(function()
	print("Reset")
	remoteEvent:FireServer("RESET_COOLDOWN")
	print("Reset Success")
end)