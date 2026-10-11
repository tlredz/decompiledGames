local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
require(ReplicatedStorage.Utilities.GetRemoteEvent)
local parentModule = require(script.Parent)
return parentModule.new({
	Id = script.Name,
	DisplayName = "Default Ears",
	Layout = 4,
	Metadata = { Enabled = false },
	OnChange = function(_, player, defaultEars: boolean)
		local Bases = require(ServerScriptService["Dressing Room"].Bases)
		local character = player.Character

		if not character then
			return
		end

		character:SetAttribute("DefaultEars", defaultEars)
		Bases.HideBodyParts(player)
	end,
	Type = parentModule.Type.Toggle
})