local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Utilities = ReplicatedStorage.Utilities
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local parentModule = require(script.Parent.Parent)
local remoteEvent = GetRemoteEvent("AnnounceToServer")
return parentModule.new({
	Id = "Announce",
	OnReceival = function(_, p)
		remoteEvent:FireAllClients({ Message = p.Data.Message })
	end
})