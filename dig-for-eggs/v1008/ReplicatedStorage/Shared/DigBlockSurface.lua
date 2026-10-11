local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DigSurfaceCatalog = require(ReplicatedStorage.Shared.DigSurfaceCatalog)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local DigConfig = require(ReplicatedStorage2.Shared.DigConfig)
local DigBlockSurface = {}
local v = { "Top", "Bottom", "Front", "Back", "Left", "Right" }

local function removeLegacy(instance) -- 2 equivalent calls inferred from this helper
	local depthTopSurface = instance:FindFirstChild("DepthTopSurface")

	if depthTopSurface then
		depthTopSurface:Destroy()
	end
end

function DigBlockSurface:clear()
	removeLegacy(self) -- inferred equivalent call
	self.Material = Enum.Material.Plastic
	self.MaterialVariant = ""

	for _, v2 in v do
		local child = self:FindFirstChild("DepthSurface" .. v2)

		if child then
			child:Destroy()
		end

		local v3 = v2 .. "Surface"
		local v4

		if v2 == "Bottom" then
			v4 = Enum.SurfaceType.Smooth
		else
			v4 = Enum.SurfaceType.Studs
		end

		self[v3] = v4
	end
end

function DigBlockSurface:apply(value, p, p2, p3)
	local v2 = DigSurfaceCatalog[value:gsub(" %d+$", "")]

	if not v2 or v2.ColorMap == "" then
		return
	end

	if v2.Material then
		DigBlockSurface.clear(self)
		self.Material = Enum.Material[v2.Material]

		for _, v3 in v do
			self[v3 .. "Surface"] = Enum.SurfaceType.Smooth
		end
	else
		removeLegacy(self) -- inferred equivalent call
		self.Material = Enum.Material.Plastic
		self.MaterialVariant = ""
		local color = Color3.fromRGB(table.unpack(v2.Tint))
		local v3 = (p - 1) * DigConfig.CellSize
		local v4 = p3 * DigConfig.CellSize
		local v5 = (p2 - 1) * DigConfig.CellSize

		for _, v6 in v do
			local v7 = self:FindFirstChild("DepthSurface" .. v6) or Instance.new("Texture")
			local name = "DepthSurface" .. v6
			local face = Enum.NormalId[v6]
			v7.Name = name
			v7.Face = face
			v7.Texture = v2.ColorMap
			local transparency = v2.Transparency
			v7.Color3 = color
			v7.Transparency = transparency
			local tileSize = v2.TileSize
			local tileSize2 = v2.TileSize
			v7.StudsPerTileU = tileSize
			v7.StudsPerTileV = tileSize2
			local v8, v9

			if v6 == "Top" then
				v8 = v5
				v9 = v3
			elseif v6 == "Bottom" then
				v8 = -v5
				v9 = v3
			elseif v6 == "Front" then
				v8 = v4
				v9 = v3
			elseif v6 == "Back" then
				v9 = -v3
				v8 = v4
			elseif v6 == "Left" then
				v8 = v4
				v9 = v5
			else
				v9 = -v5
				v8 = v4
			end

			local offsetStudsU = v9 % v2.TileSize
			local offsetStudsV = v8 % v2.TileSize
			v7.OffsetStudsU = offsetStudsU
			v7.OffsetStudsV = offsetStudsV
			self[v6 .. "Surface"] = Enum.SurfaceType.Smooth
			v7.Parent = self
		end
	end
end

return DigBlockSurface