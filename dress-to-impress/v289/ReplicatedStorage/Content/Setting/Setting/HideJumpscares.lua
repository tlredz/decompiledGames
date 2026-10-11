local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerScriptService")
require(ReplicatedStorage.Utilities.GetRemoteEvent)
local parentModule = require(script.Parent)
return parentModule.new({
	Id = script.Name,
	Layout = 6,
	DisplayName = "Hide Jumpscares",
	Metadata = { Enabled = false },
	OnChange = function(_, instance, flag: boolean)
		instance:SetAttribute("HideJumpscares", flag or nil)
	end,
	Type = parentModule.Type.Toggle
})