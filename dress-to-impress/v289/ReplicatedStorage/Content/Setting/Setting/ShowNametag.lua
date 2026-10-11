local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Content = ReplicatedStorage.Content
local Utilities = ReplicatedStorage.Utilities
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local parentModule = require(script.Parent)
local Selection = require(Content.Selection)
local remoteEvent = GetRemoteEvent("ToggleNametag")

local function toggleVisuals(player)
	local localPlayer = Players.LocalPlayer
	local character = player.Character or player.CharacterAdded:Wait()
	local head = character:FindFirstChild("Head")

	if not head then
		repeat
			head = character:FindFirstChild("Head")
			task.wait(1)
		until head ~= nil
	end

	local nameTag = head:WaitForChild("NameTag", 30)

	if nameTag then
		if nameTag:GetAttribute("FriendsOnly") == true then
			if player == localPlayer or player:IsFriendsWithAsync(localPlayer.UserId) then
				nameTag.Enabled = true
			end
		elseif player ~= localPlayer then
			nameTag.Enabled = nameTag:GetAttribute("Visibility")
		end
	end
end

if RunService:IsClient() then
	for _, v in Players:GetPlayers() do
		if v.Character then
			task.spawn(toggleVisuals, v)
		end

		local v2 = v
		v.CharacterAdded:Connect(function(_)
			task.spawn(toggleVisuals, v2)
		end)
	end

	Players.PlayerAdded:Connect(function(player)
		if player.Character then
			task.spawn(toggleVisuals, player)
		end

		player.CharacterAdded:Connect(function(_)
			task.spawn(toggleVisuals, player)
		end)
	end)
	remoteEvent.OnClientEvent:Connect(function(p)
		task.spawn(toggleVisuals, p)
	end)
end

return parentModule.new({
	Id = script.Name,
	DisplayName = "Show Nametag",
	Layout = 3,
	Metadata = {
		Selections = {
			Selection.new({
				Name = "Hide",
				Metadata = { LayoutOrder = 1 }
			}),
			Selection.new({
				Name = "Show Friends Only",
				Metadata = { LayoutOrder = 2 }
			}),
			Selection.new({
				Name = "Show",
				Metadata = { LayoutOrder = 3, Default = true }
			})
		}
	},
	OnChange = function(_, player, p: string)
		local character = player.Character

		if not character then
			return
		end

		character.Head.NameTag:SetAttribute("FriendsOnly", nil)
		character.Head.NameTag:SetAttribute("Visibility", p == "Show")

		if p == "Show" then
			character.Head.NameTag.Enabled = false
			character.Head.NameTag.Enabled = true
		elseif p == "Hide" then
			character.Head.NameTag.Enabled = true
			character.Head.NameTag.Enabled = false
		elseif p == "Show Friends Only" then
			character.Head.NameTag.Enabled = false
			character.Head.NameTag:SetAttribute("FriendsOnly", true)
		end

		remoteEvent:FireAllClients(player)
	end,
	Type = parentModule.Type.ListSelection,
	DoesNotSave = true
})