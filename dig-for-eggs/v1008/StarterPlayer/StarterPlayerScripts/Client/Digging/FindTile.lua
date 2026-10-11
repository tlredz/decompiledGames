local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local DigConfig = require(Shared.DigConfig)
local DigMaterialConfig = require(Shared.DigMaterialConfig)
local DigBlockSurface = require(Shared.DigBlockSurface)
return function(parent)
	local blockDepth = parent:GetAttribute("BlockDepth") or 0
	local layer = DigMaterialConfig.layer(blockDepth)
	local part = Instance.new("Part")
	local vector = Vector3.new(parent.Size.X - 0.1, 0.12, parent.Size.Z - 0.1)
	part.Name = "FindTile"
	part.Size = vector
	part.CFrame = parent.CFrame * CFrame.new(0, -parent.Size.Y / 2 + 0.06, 0)
	part.Color = layer.Color
	local plastic = Enum.Material.Plastic
	local studs = Enum.SurfaceType.Studs
	part.Material = plastic
	part.TopSurface = studs
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	DigBlockSurface.apply(part, layer.Name, 1, 1, (math.floor(blockDepth / DigConfig.CellSize)))
	part.Parent = parent
	return part
end