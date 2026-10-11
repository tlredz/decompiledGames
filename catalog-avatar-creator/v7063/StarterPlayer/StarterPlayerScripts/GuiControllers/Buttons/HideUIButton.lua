local LocalPlayer = game.Players.LocalPlayer
local buttons = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons")
local hideUI = buttons:WaitForChild("TopBar"):WaitForChild("HideUI")
local icon = hideUI:WaitForChild("Icon")
local hoverTextLabel = hideUI:WaitForChild("HoverTextLabel")
local topCentre = buttons:WaitForChild("TopCentre")
hideUI.Activated:Connect(function()
	local v = game.ReplicatedStorage.Events.ClientGetUIVisibility:Invoke()
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(not v, { "HideUI", "Undo", "Redo" }, false, {
		workspace.Spawn
	})
	task.delay(0.25, function()
		LocalPlayer.CameraMinZoomDistance = 0.5
	end)
end)

local function UpdateIconImage() -- 1 equivalent call inferred from this helper
	if topCentre.Visible then
		icon.Image = icon:GetAttribute("HideIcon")
		hoverTextLabel.Text = "Hide UI"
	else
		icon.Image = icon:GetAttribute("ShowIcon")
		hoverTextLabel.Text = "Show UI"
	end
end

topCentre:GetPropertyChangedSignal("Visible"):Connect(UpdateIconImage)
UpdateIconImage() -- inferred equivalent call