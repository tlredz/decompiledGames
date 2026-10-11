local Players = game:GetService("Players")
local Maid = require(script.Parent.Maid)
local v = {}
local PlayerAddedHelper = {}

function PlayerAddedHelper:OnPlayerAdded(onPlayerAdded)
	Players.PlayerAdded:Connect(onPlayerAdded)

	for _, v2 in pairs(Players:GetPlayers()) do
		local v3 = v2
		task.spawn(function()
			onPlayerAdded(v3)
		end)
	end
end

function PlayerAddedHelper:OnCharacterAdded(callback)
	self:OnPlayerAdded(function(player)
		local maid = v[player]

		if not maid then
			maid = Maid.new()
			v[player] = maid
		end

		maid:GiveTask(player.CharacterAdded:Connect(function(character)
			callback(character, player)
		end))

		if player.Character then
			callback(player.Character, player)
		end
	end)
end

function PlayerAddedHelper.Init(_)
	Players.PlayerRemoving:Connect(function(player)
		local v2 = v[player]

		if v2 then
			v2:Destroy()
			v[player] = nil
		end
	end)
end

return PlayerAddedHelper