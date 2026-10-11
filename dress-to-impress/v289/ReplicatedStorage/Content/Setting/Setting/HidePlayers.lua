local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalModules = ReplicatedStorage.LocalModules
local Content = ReplicatedStorage.Content
local parentModule = require(script.Parent)
local HidePlayers = require(LocalModules.HidePlayers)
local Selection = require(Content.Selection)
return parentModule.new({
	Id = script.Name,
	DisplayName = "Hide Players",
	Layout = 2,
	Metadata = {
		Selections = {
			Selection.new({
				Name = "Hide",
				Metadata = { LayoutOrder = 1 }
			}),
			Selection.new({
				Name = "Hide Specific",
				Metadata = { LayoutOrder = 2 }
			}),
			Selection.new({
				Name = "Show",
				Metadata = { LayoutOrder = 3, Default = true }
			})
		}
	},
	OnChangeLocal = function(_, p: string)
		local _playerGui = Players.LocalPlayer.PlayerGui
		local PlayerSelectionMenu = require(ReplicatedStorage.Client.UI.Legacy.HUDControl.WidgetControl.PlayerSelectionMenu)

		if p == "Hide" then
			HidePlayers:AutoHidePlayers("HideSetting", { Players.LocalPlayer })

			for _, v in PlayerSelectionMenu.GetPlayerFrames() do
				v.Content.Button.TextButton.TextLabel.Text = "Show"
			end
		elseif p == "Show" then
			HidePlayers:StopAutoHidingPlayers("HideSetting")

			for _, v in PlayerSelectionMenu.GetPlayerFrames() do
				v.Content.Button.TextButton.TextLabel.Text = "Hide"
			end
		elseif p == "Hide Specific" then
			HidePlayers:StopAutoHidingPlayers("HideSetting")
			PlayerSelectionMenu.ToggleProps(false)
			PlayerSelectionMenu.Open()
			PlayerSelectionMenu.RegisterPlayerChosenCallbacks({
				Init = function(p2, p3)
					if HidePlayers:IsPlayerHidden(p2, "HideSetting") then
						p3.Content.Button.TextButton.TextLabel.Text = "Show"
					else
						p3.Content.Button.TextButton.TextLabel.Text = "Hide"
					end
				end,
				Chosen = function(p2, p3)
					if HidePlayers:IsPlayerHidden(p2, "HideSetting") then
						p3.Content.Button.TextButton.TextLabel.Text = "Hide"
						HidePlayers:StopHidingPlayer(p2, "HideSetting")
					else
						p3.Content.Button.TextButton.TextLabel.Text = "Show"
						HidePlayers:HidePlayer(p2, "HideSetting")
					end
				end
			})
		end
	end,
	Type = parentModule.Type.ListSelection,
	DoesNotSave = true
})