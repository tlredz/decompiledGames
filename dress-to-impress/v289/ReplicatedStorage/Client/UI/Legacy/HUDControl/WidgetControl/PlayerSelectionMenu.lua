local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local playerList = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Widgets"):WaitForChild("PlayerList")
local people = playerList:FindFirstChild("Current"):FindFirstChild("People")
local scrollingFrame = people:FindFirstChildOfClass("ScrollingFrame")
local template = scrollingFrame:FindFirstChild("Template")
local props = playerList:FindFirstChild("Current"):FindFirstChild("Props")
local TweenController = require(ReplicatedStorage.LocalModules.TweenController)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local PlayerSelectionMenu = {
	_activeFrames = {},
	_chosenCallback = nil,
	_initCallback = nil,
	_closeCallback = nil
}

function PlayerSelectionMenu.AddPlayerToMenu(player)
	if LocalPlayer == player then
		return
	end

	local clone = template:Clone()

	if PlayerSelectionMenu._activeFrames[player] then
		return
	end

	PlayerSelectionMenu._activeFrames[player] = clone
	local content = clone:FindFirstChild("Content")
	local userThumbnailAsync, v = Players:GetUserThumbnailAsync(
		player.UserId,
		Enum.ThumbnailType.HeadShot,
		Enum.ThumbnailSize.Size100x100
	)
	content.Image.ImageLabel.Image = v and userThumbnailAsync or content.Image.ImageLabel.Image
	content.Username.Display.Text = player.DisplayName
	content.Username.Username.Text = player.Name
	content.Button.TextButton.Activated:Connect(function()
		if PlayerSelectionMenu._chosenCallback then
			PlayerSelectionMenu._chosenCallback(player, clone)
		end

		Sound.byName("Click")({ Parent = workspace })
	end)
	TweenController.ButtonTween_Size(
		content.Button.TextButton,
		UDim2.fromScale(0.85, 0.75),
		UDim2.fromScale(0.79, 0.675)
	)
	clone.Visible = true
	clone.Name = "ListEntry_" .. player.UserId

	if PlayerSelectionMenu._initCallback then
		PlayerSelectionMenu._initCallback(player, clone)
	end

	clone.Parent = scrollingFrame
end

function PlayerSelectionMenu.RemovePlayerFromMenu(p)
	local activeFrame = PlayerSelectionMenu._activeFrames[p]

	if activeFrame then
		activeFrame:Destroy()
		PlayerSelectionMenu._activeFrames[p] = nil
	end
end

function PlayerSelectionMenu.RegisterPlayerChosenCallbacks(data)
	if data.Init then
		for k, activeFrame in PlayerSelectionMenu._activeFrames do
			data.Init(k, activeFrame)
		end
	end

	PlayerSelectionMenu._initCallback = data.Init
	PlayerSelectionMenu._chosenCallback = data.Chosen
	PlayerSelectionMenu._closeCallback = data.Close
end

function PlayerSelectionMenu._Init()
	local close = playerList:WaitForChild("Close")
	WidgetHandler.register(playerList, close, {
		start = UDim2.fromScale(0.5, -0.5),
		open = UDim2.fromScale(0.5, 0.526),
		ignore = false,
		blur = true
	})
	close.MouseButton1Down:Connect(function()
		if PlayerSelectionMenu._closeCallback then
			PlayerSelectionMenu._closeCallback()
		end

		PlayerSelectionMenu._closeCallback = nil
	end)

	for _, v in Players:GetPlayers() do
		PlayerSelectionMenu.AddPlayerToMenu(v)
	end

	Players.PlayerAdded:Connect(function(player)
		PlayerSelectionMenu.AddPlayerToMenu(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		PlayerSelectionMenu.RemovePlayerFromMenu(player)
	end)
end

function PlayerSelectionMenu.GetPlayerFrames()
	return PlayerSelectionMenu._activeFrames
end

function PlayerSelectionMenu.ToggleProps(visible: boolean)
	props.Visible = visible
	people.Size = UDim2.fromScale(people.Size.X.Scale, visible and 0.65 or 0.82)
end

function PlayerSelectionMenu.Open(flag: boolean)
	WidgetHandler.openUI(playerList, flag)
end

task.spawn(PlayerSelectionMenu._Init)
return PlayerSelectionMenu