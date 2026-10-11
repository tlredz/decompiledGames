local parentModule = require(script.Parent)
return parentModule.new({
	Id = script.Name,
	Layout = 5,
	DisplayName = "Hide Runway Effects",
	Metadata = { Enabled = false },
	OnChange = function(_, instance, flag: boolean)
		instance:SetAttribute("HideRunwayEffects", flag or nil)
	end,
	Type = parentModule.Type.Toggle
})