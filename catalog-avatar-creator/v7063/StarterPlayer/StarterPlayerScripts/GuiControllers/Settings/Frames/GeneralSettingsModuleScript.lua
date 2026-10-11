local LocalPlayer = game.Players.LocalPlayer
local generalSettings = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Settings"):WaitForChild("Holder"):WaitForChild("Frames"):WaitForChild("GeneralSettings")
local SettingsBinder = require(script.Parent.Parent.SettingsBinder)
require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
SettingsBinder:BindToggleButton(generalSettings.VIPServerGearsEnabled, "VIPServerGearsEnabled", function(enabled)
	game.ReplicatedStorage.Events.SettingsRemoteFunction:InvokeServer({
		Action = "ToggleGearsEnabled",
		Enabled = enabled
	})
end)
SettingsBinder:BindToggleButton(
	generalSettings.AutoEquipLastOutfitOnRejoin,
	"AutoEquipLastOutfitOnRejoin",
	function(_) end
)
generalSettings.ImportFavoritesFromRoblox.Import.Activated:Connect(function()
	game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
		Action = "ImportFavoriteItemsFromRoblox"
	})
end)
generalSettings.RemoveFavorites.RemoveButton.Activated:Connect(function()
	local count = #LocalPlayer.FavoriteItems:GetChildren()
	ModalPrompt.Prompt({
		Title = "Unfavorite all items?",
		Text = "Are you sure you would like to unfavorite " .. count .. " item" .. (count == 1 and "" or "s") .. "?",
		Buttons = {
			{ Text = "Cancel" },
			{
				Text = "Unfavorite",
				OnClick = function()
					game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
						Action = "UnfavoriteAllCatalogItems"
					})
				end
			}
		}
	})
end)
SettingsBinder:BindToggleButton(
	generalSettings.NotificationWhenExceedingMaxAccessories,
	"NotificationWhenExceedingMaxAccessoriesDisabledByDefault",
	function(p)
		print(`Notifications when exceeding max accessories {p and "enabled" or "disabled"}`)
	end
)
SettingsBinder:BindToggleButton(generalSettings.BuggedAssetNotifications, "BuggedAssetNotifications", function(_) end)
task.defer(function()
	local v = game.ReplicatedStorage.Events.GetIsVIPServer:InvokeServer()
	generalSettings.LockPrivateServer.Visible = v == LocalPlayer.UserId

	if generalSettings.LockPrivateServer.Visible then
		generalSettings.LockPrivateServer.ToggleButton:GetAttributeChangedSignal("Value"):Connect(function()
			game.ReplicatedStorage.Events.LockServerRemoteEvent:FireServer(generalSettings.LockPrivateServer.ToggleButton:GetAttribute("Value"))
		end)
	end

	generalSettings.RecoverDeletedOutfits.RecoverButton.Activated:Connect(function()
		if v == 0 then
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Recovery only works in private servers.")
		else
			game.ReplicatedStorage.Events.StartSavedOutfitsRecovery:Fire()
		end
	end)
end)
task.spawn(function()
	if generalSettings.GroupJoinReminder.Visible and LocalPlayer:IsInGroup(15102943) then
		generalSettings.GroupJoinReminder.Visible = false
		generalSettings.DIVISION15K.Visible = false
	end
end)
local SharedFunctions = require(game.ReplicatedStorage.Modules.SharedFunctions)
local textLabel = generalSettings.MyTotalPlayTime.TextLabel
local lastTime = os.time()
local v = nil
generalSettings:GetPropertyChangedSignal("Visible"):Connect(function()
	if not generalSettings.Visible then
		return
	end

	textLabel.Text = ""

	if v == nil then
		v = game.ReplicatedStorage.Events.GetTotalPlayTime:InvokeServer() or 0
	end

	while generalSettings.Visible do
		textLabel.Text = "My Total Play Time: " .. SharedFunctions:GetDurationStringFromSeconds(v + (os.time() - lastTime))
		task.wait(0.2)
	end
end)
return true