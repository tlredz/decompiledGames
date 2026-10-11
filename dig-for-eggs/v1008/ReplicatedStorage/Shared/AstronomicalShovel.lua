local createVector = vector.create
local AstronomicalShovelGeometry = require(script.Parent.AstronomicalShovelGeometry)

local function build(parent, p, part) -- 2 equivalent calls inferred from this helper
	AstronomicalShovelGeometry.build(function(name, size, p2, color, material, value)
		local instance = Instance.new(value or "Part")
		local cframe = p * p2
		instance.Name = name
		instance.Size = size
		instance.CFrame = cframe
		instance.Color = color
		instance.Material = material
		instance.Reflectance = 0
		instance.Anchored = part == nil
		instance.Massless = true
		instance.CanCollide = false
		instance.CanTouch = false
		instance.CanQuery = false
		instance.CastShadow = false
		local smooth = Enum.SurfaceType.Smooth
		local smooth2 = Enum.SurfaceType.Smooth
		instance.TopSurface = smooth
		instance.BottomSurface = smooth2
		instance.Parent = parent

		if not part then
			return instance
		end

		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = part
		weldConstraint.Part1 = instance
		weldConstraint.Parent = instance
		return instance
	end)
end

local AstronomicalShovel = {}

function AstronomicalShovel.apply(parent)
	if parent:FindFirstChild("AstronomicalGeometry") then
		return
	end

	local part = assert(parent:FindFirstChild("Handle"))
	part.Transparency = 1
	part.Reflectance = 0
	local folder = Instance.new("Folder")
	folder.Name = "AstronomicalGeometry"
	folder.Parent = parent
	build(folder, part.CFrame, part) -- inferred equivalent call
	parent:AddTag("AstronomicalShovel")
end

function AstronomicalShovel.preview()
	local model = Instance.new("Model")
	model.Name = "AstronomicalShovel"
	local part = Instance.new("Part")
	part.Name = "Handle"
	part.Size = createVector(0.1, 0.1, 0.1)
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Parent = model
	model.PrimaryPart = part
	build(model, CFrame.identity, nil) -- inferred equivalent call
	return model
end

return AstronomicalShovel