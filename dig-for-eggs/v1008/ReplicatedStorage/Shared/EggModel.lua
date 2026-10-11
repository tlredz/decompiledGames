local createVector = vector.create
local EggConfig = require(script.Parent.EggConfig)
local EggCatalog = require(script.Parent.EggCatalog)
local EggStyles = require(script.Parent.EggStyles)
local EggDecorations = require(script.Parent.EggDecorations)
local GodlyEggDecorations = require(script.Parent.GodlyEggDecorations)
local FrontierEggDecorations = require(script.Parent.FrontierEggDecorations)
local ZeroEggDecorations = require(script.Parent.ZeroEggDecorations)
local AstronomicalEggDecorations = require(script.Parent.AstronomicalEggDecorations)
local UnfathomableEggGeometry = require(script.Parent.UnfathomableEggGeometry)
local PetSizes = require(script.Parent.PetSizes)
local EconomyConfig = require(script.Parent.EconomyConfig)
local EggModel = {}
local v = {}

function EggModel.create(value)
	local v2 = value or "Soil"
	local kind = EggCatalog.Types[v2]
	local v3 = kind and EggStyles[kind.BaseEgg or v2]
	assert(kind and v3, `Unknown egg type: {v2}`)
	local model = Instance.new("Model")
	model.Name = kind.Name
	model:SetAttribute("EggType", v2)

	local function part(name, size, position, color, value2)
		local instance = Instance.new(value2 or "Part")
		instance.Name = name
		instance.Size = size
		instance.Position = position
		instance.Color = color
		local material

		if v3.Zero then
			material = Enum.Material.Slate
		else
			material = Enum.Material.Plastic
		end

		instance.Material = material
		instance.Reflectance = 0
		instance.Anchored = true
		instance.Massless = true
		instance.CanCollide = false
		instance.CanTouch = false
		instance.CanQuery = false
		local smooth = Enum.SurfaceType.Smooth
		local smooth2 = Enum.SurfaceType.Smooth
		instance.TopSurface = smooth
		instance.BottomSurface = smooth2
		instance.Parent = model
		return instance
	end

	local primaryPart = part("Handle", createVector(0.2, 0.2, 0.2), createVector(0, 0, 0), v3.Shell)
	primaryPart.Transparency = 1
	model.PrimaryPart = primaryPart

	if v3.Unfathomable then
		UnfathomableEggGeometry.build(model, part)
	elseif v3.Astronomical then
		AstronomicalEggDecorations.add(part, v3)
	else
		for k, v4 in { 1.2, 1.95, 2.25, 2.05, 1.55, 0.9 } do
			local v5 = -EggConfig.Height / 2 + (k - 0.5) * 0.44
			local lerped = v3.Shell:Lerp(v3.Accent, k % 3 * 0.08)
			part("Shell", Vector3.new(v4 * 0.6, 0.44, v4), Vector3.new(0, v5, 0), lerped)

			for _, v6 in { -1, 1 } do
				part("Shell", Vector3.new(v4 * 0.2, 0.44, v4 * 0.6), Vector3.new(v6 * v4 * 0.4, v5, 0), lerped)

				for _, v7 in { -0.22, 0.22 } do
					part(
						"Stud",
						createVector(0.24, 0.24, 0.07),
						Vector3.new(v7 * v4, v5, v6 * (v4 / 2 + 0.035)),
						lerped
					)
					part(
						"Stud",
						createVector(0.07, 0.24, 0.24),
						Vector3.new(v6 * (v4 / 2 + 0.035), v5, v7 * v4),
						lerped
					)
				end
			end
		end

		for _, v4 in { -0.2, 0.2 } do
			part("Stud", createVector(0.24, 0.07, 0.24), Vector3.new(v4, EggConfig.Height / 2 + 0.035, 0), v3.Shell)
		end

		if v3.Zero then
			ZeroEggDecorations.add(part, v3)
		elseif v3.Frontier then
			FrontierEggDecorations.add(part, v3)
		elseif v3.Godly then
			GodlyEggDecorations.add(part, v3)
		else
			EggDecorations.add(part, v3)
		end
	end

	model:ScaleTo(kind.Size)

	if kind.Huge or kind.Titanic then
		local _, v4 = model:GetBoundingBox()
		model:ScaleTo(model:GetScale() * EconomyConfig.CellSize * PetSizes.of(kind).CellSpan * 0.86 / EggConfig.GrownScale / math.max(v4.X, v4.Y, v4.Z))
	end

	local boundingBox, size = model:GetBoundingBox()
	local bottom = size.Y / 2 - boundingBox.Position.Y
	local top = size.Y / 2 + boundingBox.Position.Y
	v[v2] = {
		Box = model:GetPivot():ToObjectSpace(boundingBox),
		Size = size,
		Bottom = bottom,
		Top = top,
		Radius = Vector2.new(size.X, size.Z).Magnitude / 2,
		SphereRadius = size.Magnitude / 2 + boundingBox.Position.Magnitude
	}
	model:SetAttribute("BaseScale", model:GetScale())
	model:SetAttribute("Huge", kind.Huge == true)
	model:SetAttribute("Titanic", kind.Titanic == true)
	model:SetAttribute("BottomOffset", bottom)
	model:SetAttribute("TopOffset", top)
	model:SetAttribute("FootprintRadius", v[v2].Radius)
	return model
end

function EggModel.metrics(p)
	if not v[p] then
		EggModel.create(p):Destroy()
	end

	return v[p]
end

function EggModel.tool(value)
	local v2 = value or "Soil"
	local kind = EggCatalog.Types[v2]
	local tool = Instance.new("Tool")
	local name = kind.Name
	local formatted = `{kind.Name} · {kind.Rarity}`
	tool.Name = name
	tool.ToolTip = formatted
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.ManualActivationOnly = true
	tool:SetAttribute("ItemId", "Egg")
	tool:SetAttribute("EggType", v2)
	tool:AddTag("EggTool")
	tool.Grip = CFrame.new(0, -0.35, 0)
	local v3 = EggModel.create(v2)
	local primaryPart = v3.PrimaryPart

	for _, child in v3:GetChildren() do
		child.Anchored = false
		child.Parent = tool

		if child == primaryPart then
			continue
		end

		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = primaryPart
		weldConstraint.Part1 = child
		weldConstraint.Parent = child
	end

	v3:Destroy()
	return tool
end

return EggModel