local TerrainMaterialInfo = {
	[Enum.Material.Air] = { Image = "rbxassetid://11476101072" },
	[Enum.Material.Asphalt] = { Image = "rbxassetid://11476100838" },
	[Enum.Material.Basalt] = { Image = "rbxassetid://11476100423" },
	[Enum.Material.Brick] = { Image = "rbxassetid://11476099934" },
	[Enum.Material.Cobblestone] = { Image = "rbxassetid://11476099481" },
	[Enum.Material.Concrete] = { Image = "rbxassetid://11476098879" },
	[Enum.Material.CrackedLava] = { Image = "rbxassetid://11476098095" },
	[Enum.Material.Glacier] = { Image = "rbxassetid://11476097429" },
	[Enum.Material.Grass] = { Image = "rbxassetid://11476096999" },
	[Enum.Material.Ground] = { Image = "rbxassetid://11476096458" },
	[Enum.Material.Ice] = { Image = "rbxassetid://11476095967" },
	[Enum.Material.LeafyGrass] = { Image = "rbxassetid://11476095413" },
	[Enum.Material.Limestone] = { Image = "rbxassetid://11476095004" },
	[Enum.Material.Mud] = { Image = "rbxassetid://11476094581" },
	[Enum.Material.Pavement] = { Image = "rbxassetid://11476093999" },
	[Enum.Material.Rock] = { Image = "rbxassetid://11476093418" },
	[Enum.Material.Salt] = { Image = "rbxassetid://11476092956" },
	[Enum.Material.Sand] = { Image = "rbxassetid://11476092507" },
	[Enum.Material.Sandstone] = { Image = "rbxassetid://11476102125" },
	[Enum.Material.Slate] = { Image = "rbxassetid://11476090857" },
	[Enum.Material.Snow] = { Image = "rbxassetid://11476090175" },
	[Enum.Material.Water] = { Image = "rbxassetid://11476089152" },
	[Enum.Material.WoodPlanks] = { Image = "rbxassetid://11476088892" }
}

for k, v in pairs(TerrainMaterialInfo) do
	local v2 = v
	local v3 = k
	pcall(function()
		v2.DefaultColour = workspace.Terrain:GetMaterialColor(v3)
	end)
end

return TerrainMaterialInfo