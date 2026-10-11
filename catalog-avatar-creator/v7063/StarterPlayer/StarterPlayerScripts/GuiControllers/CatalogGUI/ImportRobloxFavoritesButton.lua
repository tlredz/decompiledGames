local LocalPlayer = game.Players.LocalPlayer
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI"):WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Catalog"):WaitForChild("BottomRightButtons"):WaitForChild("ImportRobloxFavorites").Activated:Connect(function()
	ModalPrompt.Prompt({
		Title = "Import favorites?",
		Text = "Would you like to import your favorites from Roblox?",
		Buttons = {
			{ Text = "Cancel" },
			{
				Text = "Import",
				OnClick = function()
					game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
						Action = "ImportFavoriteItemsFromRoblox"
					})
				end
			}
		}
	})
end)