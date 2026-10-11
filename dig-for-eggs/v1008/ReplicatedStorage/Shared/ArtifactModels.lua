local createVector = vector.create
local ArtifactCatalog = require(script.Parent.ArtifactCatalog)
local Builder = require(script.Builder)
local v = {}

for _, moduleScript in {
	script.Trinkets,
	script.Treasures,
	script.Relics,
	script.Wonders,
	script.Godly,
	script.Frontier,
	script.Astronomical
} do
	local module, v2, v3 = require(moduleScript)

	for k, v4 in module, v2, v3 do
		v[k] = v4
	end
end

local ArtifactModels = {}
local v2 = {}

function ArtifactModels.create(artifactId)
	local v3 = assert(ArtifactCatalog.Types[artifactId], `Unknown artifact: {artifactId}`)
	local model = Instance.new("Model")
	model.Name = v3.Name
	model:SetAttribute("ArtifactId", artifactId)
	local v4 = Builder.new(model)
	local block = v4:block("Handle", createVector(0.1, 0.1, 0.1), CFrame.new(), Color3.new())
	block.Transparency = 1
	model.PrimaryPart = block
	assert(v[artifactId], `Missing artifact design: {artifactId}`)(v4)
	local _, v5 = model:GetBoundingBox()
	model:ScaleTo((2.1 + v3.Tier * 0.075) / math.max(v5.X, v5.Y, v5.Z))
	local boundingBox, size = model:GetBoundingBox()
	v2[artifactId] = {
		Radius = boundingBox.Position.Magnitude + size.Magnitude / 2,
		Size = size,
		Box = model:GetPivot():ToObjectSpace(boundingBox)
	}
	return model
end

function ArtifactModels.metrics(p)
	if not v2[p] then
		ArtifactModels.create(p):Destroy()
	end

	return v2[p]
end

function ArtifactModels.tool(artifactId)
	local kind = ArtifactCatalog.Types[artifactId]
	local tool = Instance.new("Tool")
	local name = kind.Name
	local formatted = `{kind.Name} · {kind.Rarity}`
	tool.Name = name
	tool.ToolTip = formatted
	tool.CanBeDropped = false
	tool.ManualActivationOnly = true
	tool.RequiresHandle = true
	tool:SetAttribute("ItemId", "Artifact")
	tool:SetAttribute("ArtifactId", artifactId)
	tool:SetAttribute("Rarity", kind.Rarity)
	tool:AddTag("ArtifactTool")
	tool.Grip = CFrame.new(0, -0.3, -0.25)
	local v3 = ArtifactModels.create(artifactId)
	v3:ScaleTo(v3:GetScale() * 0.65)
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

return ArtifactModels