local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Packages = ReplicatedStorage.Packages
local LocalModules = ReplicatedStorage.LocalModules
local Janitor = require(Packages.Janitor)
require(LocalModules.Spring)
local ButtonHandler = require(LocalModules.ButtonHandler)
local Editor = ReplicatedStorage.Assets.UI.Templates.Editor
local Toggle2Template = Editor.Toggle2Template
local PlayerPageTemplate = Editor.PlayerPageTemplate
local Player = Editor.PlayerPageTemplate.PlayersFrame.ScrollingFrame.Player
require(ReplicatedStorage.LocalModules.TweenController)
local Signal = require(ReplicatedStorage.Packages.Signal)
local PlayerListUtil = {}
PlayerListUtil.__index = PlayerListUtil

function PlayerListUtil:GetSelectedPlayers()
	local result = {}

	for k, activeFrame in pairs(self._activeFrames) do
		if activeFrame:GetAttribute("Selected") then
			table.insert(result, k)
		end
	end

	return result
end

function PlayerListUtil:_updateSelected()
	local count = #self:GetSelectedPlayers()
	local count2 = #Players:GetPlayers()
	self.Frame.Players.Players.Text = count <= 0 and "Players" or "Players " .. "(" .. count .. "/" .. count2 .. ")"
	self.SelectionUpdated:Fire(self:GetSelectedPlayers(), count2)
end

function PlayerListUtil:_SelectFrame(instance)
	local v = not instance:GetAttribute("Selected")
	instance:SetAttribute("Selected", v and true or nil)
	local selected = instance:FindFirstChild("Selected")
	selected.Checkmark.Visible = v or false
	self:_updateSelected()
end

function PlayerListUtil:ToggleAllFrame(p)
	for _, activeFrame in pairs(self._activeFrames) do
		activeFrame:SetAttribute("Selected", p and true or nil)
		local selected = activeFrame:FindFirstChild("Selected")
		selected.Checkmark.Visible = p or false
	end

	self:_updateSelected()
end

function PlayerListUtil:AddPlayerToMenu(player)
	warn("loading ", player)

	if self._activeFrames[player] then
		return
	end

	local clone = Player:Clone()
	self._activeFrames[player] = clone
	local userThumbnailAsync, v = Players:GetUserThumbnailAsync(
		player.UserId,
		Enum.ThumbnailType.HeadShot,
		Enum.ThumbnailSize.Size100x100
	)
	local image = clone:FindFirstChild("Image")
	image.ImageLabel.Image = v and userThumbnailAsync or ""
	clone.DisplayName.Text = player.DisplayName
	clone.Username.Text = "@" .. player.Name

	if player == Players.LocalPlayer then
		clone.DisplayName.Text = clone.DisplayName.Text .. " (YOU)"
	end

	clone.Activated:Connect(function()
		self:_SelectFrame(clone)
	end)
	ButtonHandler(clone)
	clone.Visible = true
	clone.Name = player.UserId
	clone.LayoutOrder = tick()
	clone.Parent = self._playersFrame
end

function PlayerListUtil:RemovePlayerFromMenu(p)
	local activeFrame = self._activeFrames[p]

	if activeFrame then
		activeFrame:Destroy()
		self._activeFrames[p] = nil
	end
end

function PlayerListUtil:_Load()
	local clone = PlayerPageTemplate:Clone()
	self.Janitor:Add(clone)
	self.Frame = clone
	self._playersFrame = self.Frame.PlayersFrame.ScrollingFrame

	for _, v in Players:GetPlayers() do
		self:AddPlayerToMenu(v)
	end

	self.Janitor:Add(Players.PlayerAdded:Connect(function(player)
		self:AddPlayerToMenu(player)
		self:_updateSelected()
	end))
	self.Janitor:Add(Players.PlayerRemoving:Connect(function(player)
		self:RemovePlayerFromMenu(player)
		self:_updateSelected()
	end))
end

function PlayerListUtil:Destroy()
	self.Janitor:Destroy()
end

function PlayerListUtil.new()
	local self = setmetatable({}, PlayerListUtil)
	self.Janitor = Janitor.new()
	self.SelectionUpdated = Signal.new()
	self.Janitor:Add(self.SelectionUpdated)
	self.Selected = {}
	self._activeFrames = {}
	self:_Load()
	return self
end

return PlayerListUtil