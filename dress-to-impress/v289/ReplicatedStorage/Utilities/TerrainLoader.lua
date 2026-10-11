local TerrainInfo = game.ServerStorage:WaitForChild("TerrainInfo")

local function LoadTerrainProperty(waterProperties, childName: string) -- 5 equivalent calls inferred from this helper
	local child = waterProperties:FindFirstChild(childName)

	if child then
		workspace.Terrain[childName] = child.Value
	end
end

local function AttemptSetMaterialColor(p, value: Color3) -- 1 equivalent call inferred from this helper
	return pcall(function()
		workspace.Terrain:SetMaterialColor(p, value)
	end)
end

return {
	Load = function(_, childName: string)
		local terrainRegion = TerrainInfo:FindFirstChild(childName)

		if not terrainRegion then
			warn("Cannot find region named ", childName)
			return
		end

		if typeof(terrainRegion) ~= "Instance" or not terrainRegion:IsA("TerrainRegion") then
			warn("Expected TerrainRegion object as argument to Load")
			return
		end

		local clone = terrainRegion:Clone()
		local vector3int = Vector3int16.new(
			-math.floor(clone.SizeInCells.X / 2),
			-math.floor(clone.SizeInCells.Y / 2),
			-math.floor(clone.SizeInCells.Z / 2)
		)
		workspace.Terrain:PasteRegion(clone, vector3int, true)
		local waterProperties = clone:FindFirstChild("WaterProperties")

		if waterProperties then
			LoadTerrainProperty(waterProperties, "WaterColor") -- inferred equivalent call
			LoadTerrainProperty(waterProperties, "WaterReflectance") -- inferred equivalent call
			LoadTerrainProperty(waterProperties, "WaterTransparency") -- inferred equivalent call
			LoadTerrainProperty(waterProperties, "WaterWaveSize") -- inferred equivalent call
			LoadTerrainProperty(waterProperties, "WaterWaveSpeed") -- inferred equivalent call
		end

		local materialColors = clone:FindFirstChild("MaterialColors")

		if materialColors then
			for _, v in Enum.Material:GetEnumItems() do
				local child = materialColors:FindFirstChild(v.Name)

				if child then
					AttemptSetMaterialColor(v, child.Value) -- inferred equivalent call
				end
			end
		end
	end
}