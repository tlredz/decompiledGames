local LocalPlayer = game.Players.LocalPlayer
local toggleButton = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Settings"):WaitForChild("Holder"):WaitForChild("Frames"):WaitForChild("CatalogSettings"):WaitForChild("LightMode"):WaitForChild("ToggleButton")
local CatalogSettingsModuleScript = require(script.Parent.Frames.CatalogSettingsModuleScript)
local v = {}
local v2 = {
	"Image",
	"BackgroundColor3",
	"TextColor3",
	"ImageColor3",
	"TextStrokeTransparency",
	"PlaceholderColor3"
}
local v3 = false
local lastTime = os.time()

local function HasProperty(guiObject, p) -- 7 equivalent calls inferred from this helper
	local success, _ = pcall(function()
		return guiObject[p]
	end)
	return success
end

function UpdateItem(guiObject)
	if v3 then
		if guiObject:IsDescendantOf(LocalPlayer.PlayerGui.Buttons) then
			guiObject.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

			if guiObject:IsA("ImageLabel") then
				guiObject.ImageColor3 = Color3.fromRGB(0, 0, 0)
			end

			if HasProperty(guiObject, "TextColor3") and guiObject.TextColor3 == Color3.fromRGB(255, 255, 255) then -- inferred equivalent call
				guiObject.TextColor3 = Color3.fromRGB(0, 0, 0)
				guiObject.TextStrokeTransparency = 1
			end
		else
			if HasProperty(guiObject, "Image") and guiObject.ImageTransparency == 0 then -- inferred equivalent call
				if guiObject.Image == "rbxassetid://6998184600" then
					guiObject.Image = "rbxassetid://6998188442"
					return
				end

				if guiObject.Image == "rbxassetid://6998183803" then
					guiObject.Image = "rbxassetid://6998188538"
					return
				end
			end

			if HasProperty(guiObject, "ImageColor3") then -- inferred equivalent call
				if guiObject.ImageColor3 == Color3.fromRGB(190, 190, 190) then
					guiObject.ImageColor3 = Color3.fromRGB(96, 97, 98)
				end

				if (guiObject.Name == "Close" or guiObject.Name == "Exit") and guiObject:IsA("ImageButton") then
					guiObject.ImageColor3 = Color3.fromRGB(35, 37, 39)
				end

				if guiObject:GetAttribute("LightModeImageColor") then
					guiObject.ImageColor3 = guiObject:GetAttribute("LightModeImageColor")
				end
			end

			if HasProperty(guiObject, "BackgroundColor3") then -- inferred equivalent call
				if
					guiObject.BackgroundColor3 == Color3.fromRGB(35, 37, 39)
					or guiObject.BackgroundColor3 == Color3.fromRGB(23, 24, 25)
				then
					guiObject.BackgroundColor3 = Color3.fromRGB(242, 244, 245)
				elseif
					guiObject.BackgroundColor3 == Color3.fromRGB(52, 54, 56)
					or guiObject.BackgroundColor3 == Color3.fromRGB(90, 93, 97)
				then
					guiObject.BackgroundColor3 = Color3.fromRGB(195, 197, 198)
				elseif guiObject.BackgroundColor3 == Color3.fromRGB(255, 255, 255) then
					guiObject.BackgroundColor3 = Color3.fromRGB(35, 37, 39)
				elseif guiObject.BackgroundColor3 == Color3.fromRGB(75, 83, 97) then
					guiObject.BackgroundColor3 = Color3.fromRGB(96, 97, 98)
				end

				if
					guiObject.Name == "Try"
					and guiObject.BackgroundColor3:ToHex() == "1a1a1e"
					and guiObject:FindFirstChild("UIStroke")
					and guiObject.UIStroke.Color == Color3.fromRGB(255, 255, 255)
				then
					guiObject.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					guiObject.UIStroke.Color = Color3.fromRGB(0, 0, 0)
				end

				if guiObject.BackgroundColor3 == Color3.fromRGB(26, 26, 30) then
					guiObject.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				elseif
					guiObject.Name == "AssetImage"
					and guiObject.BackgroundTransparency == 0.75
					and guiObject.BackgroundColor3 == Color3.fromRGB(0, 0, 0)
				then
					guiObject.BackgroundColor3 = Color3.fromRGB(229, 231, 235)
					guiObject.BackgroundTransparency = 0
				end

				if guiObject:GetAttribute("LightModeBackgroundColor") then
					guiObject.BackgroundColor3 = guiObject:GetAttribute("LightModeBackgroundColor")
				end
			end

			if HasProperty(guiObject, "TextColor3") then -- inferred equivalent call
				if guiObject.TextColor3 == Color3.fromRGB(255, 255, 255) then
					guiObject.TextColor3 = Color3.fromRGB(57, 59, 61)
					guiObject.TextStrokeTransparency = 1
				elseif guiObject.TextColor3 == Color3.fromRGB(190, 190, 190) then
					guiObject.TextColor3 = Color3.fromRGB(96, 97, 98)
				end

				if guiObject:GetAttribute("LightModeTextColor") then
					guiObject.TextColor3 = guiObject:GetAttribute("LightModeTextColor")
				end

				if guiObject.TextColor3 == Color3.fromRGB(243, 243, 246) then
					guiObject.TextColor3 = Color3.fromRGB(0, 0, 0)
				elseif
					guiObject.TextColor3 == Color3.fromRGB(57, 59, 61)
					and guiObject.Parent
					and guiObject.Parent.Parent
					and guiObject.Parent.Parent.Name == "Options"
				then
					guiObject.TextColor3 = Color3.fromRGB(255, 255, 255)
				end
			end

			if HasProperty(guiObject, "PlaceholderColor3") then -- inferred equivalent call
				guiObject.PlaceholderColor3 = Color3.fromRGB(152, 152, 152)
			end
		end

		if guiObject:GetAttribute("LightModeImmunity") and HasProperty(guiObject, "TextColor3") then -- inferred equivalent call
			guiObject.TextStrokeTransparency = 1
			guiObject.TextColor3 = v[guiObject].TextColor3
		end

		if guiObject.Name == "FadingFrame" and guiObject:FindFirstAncestor("RandomItemsPicker") then
			v[guiObject].Visible = true
			guiObject.Visible = false
		end
	else
		for k, v4 in pairs(v[guiObject]) do
			guiObject[k] = v4
		end
	end
end

local function SaveProperties(guiObject)
	if
		not guiObject:IsA("GuiObject")
		or guiObject:FindFirstAncestor("Chat")
		or guiObject:FindFirstAncestor("ProximityPrompts")
		or guiObject:FindFirstAncestorWhichIsA("LuaSourceContainer")
	then
		return
	end

	if guiObject:FindFirstAncestor("ScriptTemplates") or guiObject:GetAttribute("LightModeIgnoreList") then
		return
	end

	if
		guiObject:FindFirstAncestor("RigChanger")
		or guiObject:FindFirstAncestor("TopBar")
		or guiObject:FindFirstAncestor("TopBarAlignedRight")
	then
		return
	end

	if
		guiObject.Name == "Notification"
		or guiObject.Name == "Settings" and not guiObject:FindFirstAncestor("Buttons")
		or guiObject.Name == "ViewHumanoidDescriptionItems"
		or guiObject:FindFirstAncestor("Settings") and not guiObject:FindFirstAncestor("Buttons")
		or guiObject:FindFirstAncestor("ViewHumanoidDescriptionItems")
	then
		return
	end

	if guiObject:FindFirstAncestor("ViewPlayer") then
		return
	end

	if
		(guiObject.Name == "ToggleButton" or guiObject.Name == "Bar" or guiObject:FindFirstAncestor("ToggleButton") or guiObject:FindFirstAncestor("Bar"))
		and not guiObject:GetAttribute("LightModeBackgroundColor")
	then
		return
	end

	if v[guiObject] == nil then
		v[guiObject] = {}

		for _, v4 in pairs(v2) do
			local v5 = v4
			pcall(function()
				v[guiObject][v5] = guiObject[v5]
			end)
		end

		if v3 then
			UpdateItem(guiObject)
		end
	end
end

LocalPlayer.PlayerGui.DescendantAdded:Connect(SaveProperties)

for _, descendant in pairs(LocalPlayer.PlayerGui:GetDescendants()) do
	SaveProperties(descendant)
end

local function OnToggled()
	v3 = toggleButton:GetAttribute("Value") == true

	if os.time() - lastTime > 10 then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Light mode " .. (v3 and "enabled." or "disabled."))
	end

	if v3 then
		CatalogSettingsModuleScript:DisableOtherStyles(toggleButton)
	end

	for k, _ in pairs(v) do
		UpdateItem(k)
	end
end

toggleButton:GetAttributeChangedSignal("Value"):Connect(OnToggled)

if not v3 and toggleButton:GetAttribute("Value") then
	OnToggled()
end