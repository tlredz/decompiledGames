local parentModule = require(script.Parent)
return parentModule.new({
	Id = script.Name,
	Layout = 6,
	DisplayName = "Reduce Motion/Flashing",
	Metadata = { Enabled = false },
	OnChange = function(_, instance, flag: boolean)
		instance:SetAttribute("ReduceMotion", flag or nil)
	end,
	Type = parentModule.Type.Toggle
})