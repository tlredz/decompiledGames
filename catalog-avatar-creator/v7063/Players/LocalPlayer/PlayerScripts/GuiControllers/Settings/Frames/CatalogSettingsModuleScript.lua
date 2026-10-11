local LocalPlayer = game.Players.LocalPlayer
local settings = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Settings")
local catalogSettings = settings:WaitForChild("Holder"):WaitForChild("Frames"):WaitForChild("CatalogSettings")
local SettingsBinder = require(script.Parent.Parent.SettingsBinder)
local MarketplaceService = game:GetService("MarketplaceService")
local CatalogSettingsModuleScript = {}
local lastTime = os.time()

function CatalogSettingsModuleScript:DisableOtherStyles(p)
	local v = {
		catalogSettings.LightMode.ToggleButton,
		catalogSettings.GlassMode.ToggleButton,
		catalogSettings.RainbowStarsMode.ToggleButton
	}

	for _, v2 in pairs(v) do
		if not (v2:GetAttribute("Value") and v2 ~= p) then
			continue
		end

		v2:SetAttribute("Value", false)
		task.wait(0.25)
	end

	if p ~= catalogSettings.CustomStyle.Edit and settings.CustomStyleCreatorFrame:GetAttribute("Applied") then
		settings.CustomStyleCreatorFrame.ForceResetCustomStyle:Invoke()
	end
end

local images = {}

local function UpdateBackgroundImages(p)
	for _, v in pairs(p or images) do
		v.Image = game.ReplicatedStorage.Events.ClientGetSetting:Invoke("CustomAvatarBackgroundImage")
			or "rbxassetid://6998183803"
	end
end

local function OnDescendantAdded(image)
	if
		image:IsA("ImageLabel")
		and image.Image == "rbxassetid://6998183803"
		and string.find(image:GetFullName(), "AvatarPreview")
	then
		table.insert(images, image)
		UpdateBackgroundImages({ image })
	end
end

LocalPlayer.PlayerGui.DescendantAdded:Connect(OnDescendantAdded)

for _, descendant in pairs(LocalPlayer.PlayerGui:GetDescendants()) do
	OnDescendantAdded(descendant)
end

local textBox = catalogSettings.CustomAvatarBackgroundImage.TextBox
textBox.Text = string.match(
		game.ReplicatedStorage.Events.ClientGetSetting:Invoke("CustomAvatarBackgroundImage") or "",
		"%d+"
	)
	or ""
textBox.FocusLost:Connect(function()
	game.ReplicatedStorage.Events.ClientUpdateSetting:Fire("CustomAvatarBackgroundImage", nil)
	local text = tonumber((string.gsub(textBox.Text, "%D+", "")))

	if text then
		local success, result = pcall(function()
			return MarketplaceService:GetProductInfo(text, Enum.InfoType.Asset)
		end)

		if success then
			if result.AssetTypeId == Enum.AssetType.Image.Value then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#00ff00\">[Success]:</font> Avatar Background Image has been set successfully!")
				game.ReplicatedStorage.Events.ClientUpdateSetting:Fire(
					"CustomAvatarBackgroundImage",
					`rbxassetid://{text}`
				)
				textBox.Text = text
			elseif result.AssetTypeId == Enum.AssetType.Decal.Value then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#00ff00\">[Success]:</font> Avatar Background Image has been set successfully!")
				game.ReplicatedStorage.Events.ClientUpdateSetting:Fire(
					"CustomAvatarBackgroundImage",
					`rbxthumb://type=Asset&id={text}&w=420&h=420`
				)
				textBox.Text = text
			else
				textBox.Text = ""
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> That is not an Image Id.")
			end
		else
			textBox.Text = ""
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Failed to fetch image details.")
		end
	else
		textBox.Text = ""
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Background has been reset.")
	end

	UpdateBackgroundImages()
end)
local v = {
	LocalPlayer.PlayerGui.CatalogGUI.Holder.AvatarPreview,
	LocalPlayer.PlayerGui.CommunityOutfits.Holder.AvatarPreview,
	LocalPlayer.PlayerGui.SavedOutfitsV3.Holder.AvatarPreview
}
SettingsBinder:BindToggleButton(catalogSettings.AvatarPreviewOnRight, "AvatarPreviewOnRight", function(p)
	if p then
		local expandedGuiEnabled = LocalPlayer.PlayerGui.CatalogGUI:FindFirstChild("ExpandedGuiEnabled")

		if expandedGuiEnabled then
			expandedGuiEnabled.Value = false
		end

		for _, v2 in pairs(v) do
			v2.Position = UDim2.fromScale(0.975, 0.05)
			v2.AnchorPoint = Vector2.new(1, 0)
			local equippedItems = v2.Parent:FindFirstChild("EquippedItems")

			if equippedItems then
				equippedItems.Position = UDim2.fromScale(0.975, 0.95)
				equippedItems.AnchorPoint = Vector2.new(1, 1)
			end

			local shortcutMenu = v2.Parent:FindFirstChild("ShortcutMenu")

			if shortcutMenu then
				shortcutMenu.Position = UDim2.fromScale(0.975, shortcutMenu.Position.Y.Scale)
				shortcutMenu.AnchorPoint = Vector2.new(1, shortcutMenu.AnchorPoint.Y)
			end

			local parent = v2.Parent.Name == "Holder" and v2.Parent or v2.Parent:FindFirstChild("Holder")
			local main = parent and (parent:FindFirstChild("Main") or parent)

			if not (parent and main) then
				continue
			end

			main.Position = UDim2.fromScale(0.025000000000000022, 0.5)
			main.AnchorPoint = Vector2.new(0, 0.5)
		end
	else
		for _, v2 in pairs(v) do
			v2.Position = UDim2.fromScale(0.025, 0.05)
			v2.AnchorPoint = Vector2.new(0, 0)
			local equippedItems = v2.Parent:FindFirstChild("EquippedItems")

			if equippedItems then
				equippedItems.Position = UDim2.fromScale(0.025, 0.95)
				equippedItems.AnchorPoint = Vector2.new(0, 1)
			end

			local shortcutMenu = v2.Parent:FindFirstChild("ShortcutMenu")

			if shortcutMenu then
				shortcutMenu.Position = UDim2.fromScale(0.025, shortcutMenu.Position.Y.Scale)
				shortcutMenu.AnchorPoint = Vector2.new(0, shortcutMenu.AnchorPoint.Y)
			end

			local parent = v2.Parent.Name == "Holder" and v2.Parent or v2.Parent:FindFirstChild("Holder")
			local main = parent and (parent:FindFirstChild("Main") or parent)

			if not (parent and main) then
				continue
			end

			main.Position = UDim2.fromScale(0.975, 0.5)
			main.AnchorPoint = Vector2.new(1, 0.5)
		end
	end
end)
SettingsBinder:BindToggleButton(catalogSettings.ClassicAvatarScene, "ClassicAvatarScene", function(_) end)
SettingsBinder:BindToggleButton(catalogSettings.LightMode, "LightModeOn", function(_) end)

if
	game.ReplicatedStorage.Events.ClientGetSetting:Invoke("GlassMode")
	and game.ReplicatedStorage.Events.ClientGetSetting:Invoke("CustomStyle:Applied")
then
	game.ReplicatedStorage.Events.ClientUpdateSetting:Fire("GlassMode", false)
	task.wait(0.05)
end

SettingsBinder:BindToggleButton(catalogSettings.GlassMode, "GlassMode", function(_) end)
SettingsBinder:BindToggleButton(catalogSettings.RainbowStarsMode, "RainbowStarsMode", function(p)
	if LocalPlayer:GetAttribute("SupporterSubscription") then
		if p then
			CatalogSettingsModuleScript:DisableOtherStyles(catalogSettings.RainbowStarsMode.ToggleButton)
		end

		local RainbowStarsMode = require(script.RainbowStarsMode)
		RainbowStarsMode:ToggleTheme(p)
	elseif p then
		print("Disabling rainbow star mode as not subscribed")
		catalogSettings.RainbowStarsMode.ToggleButton:SetAttribute("Value", false)

		if os.time() - lastTime > 10 then
			MarketplaceService:PromptSubscriptionPurchase(
				LocalPlayer,
				game.ReplicatedStorage.Configs.SubscriptionIds:GetAttribute("SupporterSubscriptionId")
			)
		end
	end
end)
game.TextChatService.ChatCommands.RainbowTheme.Triggered:Connect(function(_, _: string)
	catalogSettings.RainbowStarsMode.ToggleButton:SetAttribute(
		"Value",
		not catalogSettings.RainbowStarsMode.ToggleButton:GetAttribute("Value")
	)
end)
_G.EquippedPreviewsOnHoverEnabled = true
SettingsBinder:BindToggleButton(
	catalogSettings.ShowItemsEquippedOnHover,
	"ShowItemsEquippedOnHover",
	function(equippedPreviewsOnHoverEnabled)
		_G.EquippedPreviewsOnHoverEnabled = equippedPreviewsOnHoverEnabled
	end
)
SettingsBinder:BindToggleButton(
	catalogSettings.CatalogDisplayAnimationsEnabled,
	"CatalogDisplayAnimationsEnabled",
	function(_) end
)
SettingsBinder:BindToggleButton(catalogSettings.RolimonsItemValues, "RolimonsItemValues", function(_) end)
local customStyleCreatorFrame = settings:WaitForChild("CustomStyleCreatorFrame")
catalogSettings.CustomStyle.Edit.Activated:Connect(function()
	CatalogSettingsModuleScript:DisableOtherStyles(catalogSettings.CustomStyle.Edit)
	customStyleCreatorFrame.Visible = true
	game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(customStyleCreatorFrame)
end)

for _, v2 in pairs({ "Color1", "Color2", "Color3", "Applied" }) do
	local v3 = v2
	customStyleCreatorFrame:GetAttributeChangedSignal(v2):Connect(function()
		local attribute = customStyleCreatorFrame:GetAttribute(v3)

		if typeof(attribute) == "Color3" then
			attribute = attribute:ToHex()
		end

		game.ReplicatedStorage.Events.ClientUpdateSetting:Fire("CustomStyle:" .. v3, attribute)
	end)
end

local success, result = pcall(function()
	if game.ReplicatedStorage.Events.ClientGetSetting:Invoke("CustomStyle:Applied") == true then
		customStyleCreatorFrame.ApplyColors:Invoke({
			Color1 = game.ReplicatedStorage.Events.ClientGetSetting:Invoke("CustomStyle:Color1") and Color3.fromHex(game.ReplicatedStorage.Events.ClientGetSetting:Invoke("CustomStyle:Color1")),
			Color2 = game.ReplicatedStorage.Events.ClientGetSetting:Invoke("CustomStyle:Color2") and Color3.fromHex(game.ReplicatedStorage.Events.ClientGetSetting:Invoke("CustomStyle:Color2")),
			Color3 = game.ReplicatedStorage.Events.ClientGetSetting:Invoke("CustomStyle:Color3") and Color3.fromHex(game.ReplicatedStorage.Events.ClientGetSetting:Invoke("CustomStyle:Color3"))
		})
	end
end)

if not success then
	warn("Error Applying Custom Theme Colours:", result)
	warn("Please report the above error to the game owner.")
end

return CatalogSettingsModuleScript