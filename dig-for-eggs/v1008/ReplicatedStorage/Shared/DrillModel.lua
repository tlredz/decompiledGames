local Palette = require(script.Palette)
local Housing = require(script.Housing)
local Auger = require(script.Auger)
local Details = require(script.Details)
return {
	create = function(p)
		local model = p.Model
		local v = assert(Palette[model], "Unknown drill model")
		local tool = Instance.new("Tool")
		tool.Name = p.Id
		tool.CanBeDropped = false
		tool.RequiresHandle = true
		tool:SetAttribute("ToolKind", "Drill")
		Housing.build(tool, model, v)
		Auger.build(tool, model, v)
		Details.build(tool, model, v)
		return tool
	end
}