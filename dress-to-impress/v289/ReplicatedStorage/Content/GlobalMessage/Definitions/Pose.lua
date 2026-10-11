local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Utilities = ReplicatedStorage.Utilities
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local parentModule = require(script.Parent.Parent)
local remoteEvent = GetRemoteEvent("ForcePlayPose")
return parentModule.new({
	Id = "Pose",
	OnReceival = function(_, p)
		remoteEvent:FireAllClients(p.Data.PoseName)
	end
})