local LocalPlayer = game.Players.LocalPlayer
local settings = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Settings")
local environmentSettings = settings:WaitForChild("Holder"):WaitForChild("Frames"):WaitForChild("EnvironmentSettings")
local scriptTemplates = settings:WaitForChild("ScriptTemplates")
local SettingsBinder = require(script.Parent.Parent.SettingsBinder)
local ThemeHandler = require(game.ReplicatedStorage.Modules.ThemeHandler)
local TerrainMaterialInfo = require(game.ReplicatedStorage.Modules.ThemeHandler.TerrainMaterialInfo)
game:GetService("CollectionService")

if not LocalPlayer:GetAttribute("ClientSettingsLoaded") then
	LocalPlayer:GetAttributeChangedSignal("ClientSettingsLoaded"):Wait()
end

ThemeHandler:LoadPresetTheme((game.ReplicatedStorage.Events.ClientGetSetting:Invoke("Theme")))
local flag = true

for _, button in pairs(environmentSettings.Themes.Options:GetChildren()) do
	if not button:IsA("GuiButton") then
		continue
	end

	local v = button
	button.Activated:Connect(function()
		if not flag then
			return
		end

		flag = false
		ThemeHandler:LoadPresetTheme(v.Name)
		game.ReplicatedStorage.Events.ClientUpdateSetting:Fire("Theme", v.Name)
		flag = true
	end)
end

game.TextChatService.ChatCommands.Theme.Triggered:Connect(function(_, value: string)
	if flag then
		flag = false
		local presetTheme = ThemeHandler:LoadPresetTheme((string.gsub(value, "/theme%s+", "")))
		game.ReplicatedStorage.Events.ClientUpdateSetting:Fire("Theme", presetTheme)
		flag = true
	end
end)
local v = {
	Enum.Material.Air,
	Enum.Material.Grass,
	Enum.Material.Rock,
	Enum.Material.Sand,
	Enum.Material.CrackedLava,
	Enum.Material.Basalt
}
local v2 = {
	Enum.Material.Water,
	Enum.Material.Brick,
	Enum.Material.Salt,
	Enum.Material.WoodPlanks,
	Enum.Material.Cobblestone,
	Enum.Material.Pavement
}
local options = environmentSettings.TerrainMaterials.Options
local count = 0

for k, v3 in pairs(TerrainMaterialInfo) do
	local clone = scriptTemplates.TerrainMaterialOption:Clone()
	clone.Image = v3.Image
	clone.Name = k.Name
	clone.LayoutOrder = table.find(v, k) or table.find(v2, k) and 987654321 or 999
	clone.Parent = options
	count += 1
	local v4 = k
	clone.Activated:Connect(function()
		ThemeHandler:SetTerrainMaterial(v4)
	end)
end

options.UIGridLayout:SetAttribute("ItemsPerRow", (math.ceil(count / 3)))
local terrainMaterialColourSwatch = environmentSettings:WaitForChild("TerrainMaterialColourSwatch")

local function UpdateColourSwatch() -- 2 equivalent calls inferred from this helper
	terrainMaterialColourSwatch.BackgroundColor3 = ThemeHandler:GetTerrainMaterialColour() or Color3.fromRGB(35, 37, 39)
end

ThemeHandler.OnMaterialColourChanged:Connect(UpdateColourSwatch)
UpdateColourSwatch() -- inferred equivalent call
terrainMaterialColourSwatch.Activated:Connect(function()
	local terrainMaterialColour = ThemeHandler:GetTerrainMaterialColour()

	if not terrainMaterialColour then
		return game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> This terrain material cannot be recolored.")
	end

	game.ReplicatedStorage.Events.ClientPromptColourInput:Invoke({
		StartColor = terrainMaterialColour,
		Position = UDim2.new(0, 5, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		OnColorChanged = function(backgroundColor)
			ThemeHandler:PreviewTerrainMaterialColour(backgroundColor)
			terrainMaterialColourSwatch.BackgroundColor3 = backgroundColor
		end,
		OnClosed = function(p, p2)
			if not p2 then
				ThemeHandler:RecolourTerrainMaterial(p)
				return
			end

			ThemeHandler:PreviewTerrainMaterialColour(ThemeHandler:GetTerrainMaterialColour())
			UpdateColourSwatch() -- inferred equivalent call
		end
	})
end)
environmentSettings.ResetTerrainMaterialColour.Activated:Connect(function()
	ThemeHandler:RecolourTerrainMaterial(nil)
end)
ThemeHandler.OnMaterialChanged:Connect(function(p)
	game.ReplicatedStorage.Events.ClientUpdateSetting:Fire("TerrainMaterial", p.Name)
end)
ThemeHandler.OnMaterialColourChanged:Connect(function(color: Color3?)
	game.ReplicatedStorage.Events.ClientUpdateSetting:Fire("TerrainMaterialColour", color and color:ToHex() or nil)
end)
local v3 = game.ReplicatedStorage.Events.ClientGetSetting:Invoke("TerrainMaterial")
local v4 = game.ReplicatedStorage.Events.ClientGetSetting:Invoke("TerrainMaterialColour")

if v3 then
	ThemeHandler:SetTerrainMaterial(Enum.Material[v3])
	ThemeHandler:RecolourTerrainMaterial(v4 and Color3.fromHex(v4))
end

local modelsByName = {}

for _, model in pairs(workspace:WaitForChild("Spawn"):GetChildren()) do
	if model:IsA("Model") then
		modelsByName[model.Name] = model
	end
end

SettingsBinder:BindDropdownSelection(environmentSettings.SpawnDesign.DropdownSelection, "SpawnDesign", function(p)
	for k, v5 in pairs(modelsByName) do
		if k == p then
			v5.Parent = workspace.Spawn
		else
			v5.Parent = script
		end
	end
end)
return true