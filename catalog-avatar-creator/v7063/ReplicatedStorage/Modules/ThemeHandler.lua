local createVector = vector.create
local ThemeHandler = {}
local TerrainMaterialInfo = require(script.TerrainMaterialInfo)
local themes = game.ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Themes")
local skyboxes = themes:WaitForChild("Skyboxes")
local atmospheres = themes:WaitForChild("Atmospheres")
local baseplates = themes:WaitForChild("Baseplates")
local weatherParticles = themes:WaitForChild("WeatherParticles")
local lightingPresets = themes:WaitForChild("LightingPresets")
local maps = themes:WaitForChild("Maps")
local folder = Instance.new("Folder", workspace)
folder.Name = "MapHolder"
local folder2 = Instance.new("Folder", workspace)
folder2.Name = "WeatherHolder"

function ThemeHandler:ResetAll()
	ThemeHandler:SetMap(nil)
	ThemeHandler:SetSkybox(nil)
	ThemeHandler:SetBaseplate(nil)
	ThemeHandler:SetAtmosphere(nil)
	ThemeHandler:SetTerrainMaterial(nil)
	ThemeHandler:SetWeather(nil)
	ThemeHandler:SetLighting(nil)
	ThemeHandler:SetTintColor(nil)
end

local v = nil

function ThemeHandler:SetMap(instance)
	if v ~= instance then
		v = instance
		folder:ClearAllChildren()

		if instance ~= nil then
			local clone = instance:Clone()
			local descendants = clone:GetDescendants()
			local v2 = 2.5 / #descendants

			if clone.PrimaryPart then
				clone.PrimaryPart.Parent = folder
			end

			for k, part in pairs(descendants) do
				if part:IsA("BasePart") and v.Name == clone.Name then
					part.Parent = folder
				end

				if k % 150 == 0 then
					task.wait(v2 * 150)
				end
			end

			clone:Destroy()
		end
	end
end

function ThemeHandler:SetSkybox(p)
	for _, sky in pairs(game.Lighting:GetChildren()) do
		if sky:IsA("Sky") then
			sky:Destroy()
		end
	end

	local clone = (p or skyboxes.DefaultSkybox):Clone()
	clone.Parent = game.Lighting
end

function ThemeHandler:SetWeather(instance)
	folder2:ClearAllChildren()

	if instance then
		local clone = instance:Clone()
		clone.Parent = folder2
		local RunService = game:GetService("RunService")
		local steppedConnection = RunService.Stepped:Connect(function()
			clone.Position = workspace.CurrentCamera.CFrame.Position + createVector(0, 130, 0)
		end)
		clone.Destroying:Once(function()
			steppedConnection:Disconnect()
		end)
	end
end

function ThemeHandler:SetTintColor(color: Color3?)
	game.Lighting.ColorCorrection.TintColor = color or Color3.fromRGB(255, 255, 255)
end

local Air = Enum.Material.Air
local bindableEvent = Instance.new("BindableEvent", script)
ThemeHandler.OnMaterialChanged = bindableEvent.Event

function ThemeHandler:SetTerrainMaterial(p)
	Air = p or Enum.Material.Air
	bindableEvent:Fire(Air)
	workspace.Terrain:Clear()
	ThemeHandler:RecolourTerrainMaterial(nil)
	workspace.Terrain:FillBlock(workspace.Baseplate.CFrame, workspace.Baseplate.Size - createVector(0, 4, 0), Air)

	if Air == Enum.Material.Air then
		workspace.Baseplate.LocalTransparencyModifier = 0
		pcall(function()
			for _, texture in pairs(workspace.Baseplate:GetChildren()) do
				if texture:IsA("Texture") then
					texture.Face = Enum.NormalId.Top
				end
			end
		end)
	else
		workspace.Baseplate.LocalTransparencyModifier = 1
		pcall(function()
			for _, texture in pairs(workspace.Baseplate:GetChildren()) do
				if texture:IsA("Texture") then
					texture.Face = Enum.NormalId.Bottom
				end
			end
		end)
	end
end

local v2 = nil
local bindableEvent2 = Instance.new("BindableEvent", script)
ThemeHandler.OnMaterialColourChanged = bindableEvent2.Event

function ThemeHandler:RecolourTerrainMaterial(color: Color3?)
	if not TerrainMaterialInfo[Air].DefaultColour then
		color = nil
	end

	v2 = color
	ThemeHandler:PreviewTerrainMaterialColour(color)
	bindableEvent2:Fire(color)
end

function ThemeHandler:PreviewTerrainMaterialColour(color: Color3?)
	local defaultColour = TerrainMaterialInfo[Air].DefaultColour

	if defaultColour then
		workspace.Terrain:SetMaterialColor(Air, color or defaultColour)
	end
end

function ThemeHandler.GetTerrainMaterialColour(_)
	return v2 or TerrainMaterialInfo[Air].DefaultColour
end

function ThemeHandler:SetBaseplate(p)
	local v3 = p or baseplates.DefaultBaseplate

	for _, v4 in pairs({ "Transparency", "CanCollide", "Color", "Material" }) do
		local baseplate = workspace:WaitForChild("Baseplate")
		baseplate[v4] = v3[v4]
	end

	ThemeHandler:SetBaseplateTexture(v3:FindFirstChildOfClass("Texture"))
end

function ThemeHandler:SetBaseplateTexture(instance)
	for _, texture in pairs(workspace.Baseplate:GetChildren()) do
		if texture:IsA("Texture") then
			texture:Destroy()
		end
	end

	if instance then
		local clone = instance:Clone()
		clone.Parent = workspace.Baseplate
	end
end

function ThemeHandler:SetAtmosphere(p)
	for _, v3 in pairs({ "Color", "Decay", "Glare", "Haze", "Density", "Offset" }) do
		game.Lighting.Atmosphere[v3] = (p or atmospheres.DefaultAtmosphere)[v3]
	end
end

function ThemeHandler:SetLighting(instance)
	local defaultLighting = lightingPresets.DefaultLighting

	for attributeName, attribute in pairs(defaultLighting:GetAttributes()) do
		local lighting = game.Lighting

		if instance then
			attribute = instance:GetAttribute(attributeName) or attribute
		end

		lighting[attributeName] = attribute
	end
end

function ThemeHandler.LoadPresetTheme(_, p: string)
	ThemeHandler:ResetAll()

	if p == "Grass" then
		return "Grass"
	end

	if p == "Baseplate" then
		ThemeHandler:SetLighting(lightingPresets.Baseplate2022Lighting)
		ThemeHandler:SetBaseplate(baseplates.Baseplate2022)
	elseif p == "ClassicBaseplate" then
		ThemeHandler:SetLighting(lightingPresets.ClassicBaseplateLighting)
		ThemeHandler:SetMap(maps.ClassicBaseplate)
		ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplate)
	elseif p == "Vibe" then
		ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplate)
		ThemeHandler:SetTerrainMaterial(Enum.Material.Water)
		ThemeHandler:SetSkybox(skyboxes.VibeSkybox)
		ThemeHandler:SetAtmosphere(atmospheres.VibeAtmosphere)
		ThemeHandler:SetLighting(lightingPresets.VibeLighting)
	elseif p == "GreenScreen" then
		ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplate)
		ThemeHandler:SetSkybox(skyboxes.GreenScreen)
		ThemeHandler:SetAtmosphere(atmospheres.GreenScreenAtmosphere)
		ThemeHandler:SetLighting(lightingPresets.GreenScreenLighting)
	elseif p == "BlueScreen" then
		ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplate)
		ThemeHandler:SetSkybox(skyboxes.BlueScreen)
		ThemeHandler:SetAtmosphere(atmospheres.GreenScreenAtmosphere)
		ThemeHandler:SetLighting(lightingPresets.GreenScreenLighting)
	elseif p == "MagentaScreen" then
		ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplate)
		ThemeHandler:SetSkybox(skyboxes.MagentaScreen)
		ThemeHandler:SetAtmosphere(atmospheres.GreenScreenAtmosphere)
		ThemeHandler:SetLighting(lightingPresets.GreenScreenLighting)
	elseif p == "NightMountains" then
		ThemeHandler:SetBaseplate(baseplates.NightMountainsBaseplate)
		ThemeHandler:SetSkybox(skyboxes.NightMountainsSkybox)
	elseif p == "Snow" then
		ThemeHandler:SetBaseplate(baseplates.SnowBaseplate)
		ThemeHandler:SetWeather(weatherParticles.Snow)
	elseif p == "Garden" then
		ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplate)
		ThemeHandler:SetMap(maps.GardenMap)
	elseif p == "PurpleNightVibe" then
		ThemeHandler:SetBaseplate(baseplates.NightMountainsBaseplate)
		ThemeHandler:SetSkybox(skyboxes.PurpleNightVibeSkybox)
		ThemeHandler:SetTintColor(Color3.fromRGB(255, 199, 251))
	else
		if p == "ForestAndBeach" then
			return "ForestAndBeach"
		end

		if p == "HalloweenForest" then
			ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplate)
			ThemeHandler:SetMap(maps.HalloweenForest)
			ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplateNoCollisions)
			ThemeHandler:SetLighting(lightingPresets.CherryBlossomMapLighting)
		elseif p == "SummerForest" then
			ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplate)
			ThemeHandler:SetLighting(lightingPresets.SummerForestLighting)
			ThemeHandler:SetMap(maps.SummerForest)
			ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplateNoCollisions)
			ThemeHandler:SetLighting(lightingPresets.SummerForestLighting)
		elseif p == "Christmas" then
			ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplate)
			ThemeHandler:SetWeather(weatherParticles.Snow)
			ThemeHandler:SetLighting(lightingPresets.ChristmasMapLighting)
			ThemeHandler:SetMap(maps.ChristmasMap)
			ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplateNoCollisions)
		elseif p == "CherryBlossom" then
			ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplate)
			ThemeHandler:SetMap(maps.CherryBlossomMap)
			ThemeHandler:SetLighting(lightingPresets.CherryBlossomMapLighting)
			ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplateNoCollisions)
		else
			if p ~= "WhiteSkybox" then
				return "Grass"
			end

			ThemeHandler:SetBaseplate(baseplates.InvisibleBaseplate)
			ThemeHandler:SetSkybox(skyboxes.WhiteSkybox)
			ThemeHandler:SetAtmosphere(atmospheres.WhiteSkyboxAtmosphere)
			ThemeHandler:SetLighting(lightingPresets.WhiteSkyboxLighting)
		end
	end

	return p
end

return ThemeHandler