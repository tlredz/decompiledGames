local LocalPlayer = game.Players.LocalPlayer
local settings = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Settings")
local toggleButton = settings:WaitForChild("Holder"):WaitForChild("Frames"):WaitForChild("CatalogSettings"):WaitForChild("GlassMode"):WaitForChild("ToggleButton")
local scriptTemplates = settings:WaitForChild("ScriptTemplates")
local CollectionService = game:GetService("CollectionService")
local CatalogSettingsModuleScript = require(script.Parent.Frames.CatalogSettingsModuleScript)
local lastTime = os.time()
local v = false
local connections = {}
local v2 = {}
local v3 = { "BackgroundTransparency", "ImageTransparency" }
local v4 = { LocalPlayer.PlayerGui:WaitForChild("CatalogGUI") }
local v5 = {
	"EquippedItems%.List",
	"Fade",
	"Line",
	"MainFrames%.BodyScale%.",
	"HomeScreen%.Exit",
	"Catalog.BottomRightButtons"
}
local v6 = { "%.SearchOptions", "MainFrames%.BodyColors%.", "MainFrames%.BodyScale.+Bar" }

function StoreOrigProperties(p)
	if v2[p] == nil then
		v2[p] = {}

		for _, v7 in pairs(v3) do
			local v8 = v7
			pcall(function()
				v2[p][v8] = p[v8]
			end)
		end
	end
end

function AddStroke(parent)
	if not parent:FindFirstChildOfClass("UIStroke") then
		for _, v7 in pairs(v5) do
			if string.match(parent:GetFullName(), v7) then
				return
			end
		end

		local clone = scriptTemplates.GlassModeUIStroke:Clone()
		CollectionService:AddTag(clone, script:GetFullName())
		clone.Parent = parent
	end
end

function Glassify(guiObject)
	if
		not guiObject:IsA("GuiObject")
		or guiObject:FindFirstAncestorWhichIsA("LuaSourceContainer")
		or guiObject:FindFirstAncestor("ScriptTemplates")
	then
		return
	end

	for _, v7 in pairs(v6) do
		if string.match(guiObject:GetFullName(), v7) then
			return
		end
	end

	if guiObject.BackgroundTransparency == 0 then
		StoreOrigProperties(guiObject)
		guiObject.BackgroundTransparency = 0.6
		AddStroke(guiObject)

		if guiObject.Name == "LoadingOverlay" then
			guiObject.BackgroundTransparency = 0.25
		end
	elseif guiObject:IsA("ImageLabel") and string.match(guiObject.Image, "6998183803") then
		StoreOrigProperties(guiObject)
		guiObject.ImageTransparency = 0.5
		AddStroke(guiObject)
	end
end

function ToggleGlassMode(p)
	if p == nil then
		v = not v
	else
		v = p
	end

	if os.time() - lastTime >= 10 then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Glass Mode " .. (v and "enabled" or "disabled") .. " in catalog")
	end

	if v then
		CatalogSettingsModuleScript:DisableOtherStyles(toggleButton)
	end

	if v then
		for _, folder in pairs(v4) do
			for _, descendant in pairs(folder:GetDescendants()) do
				Glassify(descendant)
			end

			table.insert(connections, folder.DescendantAdded:Connect(Glassify))
		end
	else
		for _, connection in pairs(connections) do
			connection:Disconnect()
		end

		connections = {}

		for _, v7 in pairs(CollectionService:GetTagged(script:GetFullName())) do
			v7:Destroy()
		end

		for k, v7 in pairs(v2) do
			for k2, v8 in pairs(v7) do
				k[k2] = v8
			end
		end
	end
end

toggleButton:GetAttributeChangedSignal("Value"):Connect(function()
	task.wait(0.25)
	ToggleGlassMode(toggleButton:GetAttribute("Value"))
end)

if toggleButton:GetAttribute("Value") and not v then
	ToggleGlassMode(toggleButton:GetAttribute("Value"))
end

game.TextChatService.ChatCommands.GlassTheme.Triggered:Connect(function(_, _: string)
	toggleButton:SetAttribute("Value", not toggleButton:GetAttribute("Value"))
end)