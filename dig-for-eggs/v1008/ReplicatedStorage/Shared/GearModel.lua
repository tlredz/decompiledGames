local createVector = vector.create
local GearConfig = require(script.Parent.GearConfig)
local DigConfig = require(script.Parent.DigConfig)
local GearGeometry = require(script.Parent.GearGeometry)
local TNTModels = require(script.Parent.TNTModels)
local RadarModels = require(script.Parent.RadarModels)
local MoonTotemModel = require(script.Parent.MoonTotemModel)
local MoonTotemConfig = require(script.Parent.MoonTotemConfig)
local GearModel = {
	create = function(p)
		local v = assert(GearConfig.Types[p], "Unknown gear")
		local model = Instance.new("Model")
		model.Name = v.Name
		local v2 = GearGeometry.new(model)
		local part = v2.part("Handle", createVector(0.2, 0.2, 0.2), CFrame.new(), Color3.fromRGB(28, 36, 49))
		part.Transparency = 1
		model.PrimaryPart = part

		if v.Kind == "MoonTotem" then
			MoonTotemModel.build(v2)
			return model
		end

		if v.Kind == "TNT" then
			TNTModels.build(v2, v.Tier)
			return model
		end

		RadarModels.build(v2, v.Tier)
		return model
	end
}

function GearModel.placed(p)
	local v = GearModel.create(p)
	local placementScale

	if GearConfig.Types[p].Kind == "MoonTotem" then
		placementScale = MoonTotemConfig.PlacementScale
	elseif GearConfig.Types[p].Kind == "TNT" then
		placementScale = DigConfig.CellSize / 2
	else
		placementScale = GearConfig.RadarPlacementScale
	end

	v:ScaleTo(placementScale)
	return v
end

function GearModel.tool(gearId)
	local kind = GearConfig.Types[gearId]
	local tool = Instance.new("Tool")
	local name = kind.Name
	local toolTip = kind.Label .. (kind.Kind == "TNT" and "" or " · Click / tap / RT to place")
	tool.Name = name
	tool.ToolTip = toolTip
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool.ManualActivationOnly = false
	tool.Grip = CFrame.new(0, -0.35, 0)
	tool:SetAttribute("ItemId", "Gear")
	tool:SetAttribute("GearId", gearId)
	tool:AddTag("GearTool")
	local part = Instance.new("Part")
	part.Name = "Handle"
	part.Size = createVector(0.2, 0.2, 0.2)
	part.Transparency = 1
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Massless = true
	part.Parent = tool
	return tool
end

return GearModel