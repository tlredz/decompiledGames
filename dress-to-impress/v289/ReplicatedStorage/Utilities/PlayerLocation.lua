local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local PlayerLocationObject = require(script.PlayerLocationObject)
local IsPointInArea = require(script.IsPointInArea)
local PlayerAddedHelper = require(script.Parent.PlayerAddedHelper)
local v = {}
local v2 = {}

local function AddPlayerToTrackers(p)
	for _, v3 in pairs(v) do
		if not v3.Config.TrackAllPlayers or table.find(v3.Players, p) then
			continue
		end

		table.insert(v3.Players, p)
	end
end

local function RemovePlayerFromTrackers(player)
	for _, v3 in pairs(v) do
		for k, player2 in pairs(v3.Players) do
			if player2 ~= player then
				continue
			end

			table.remove(v3.Players, k)

			if v3.PlayersInProximity[player] then
				v3.PlayersInProximity[player] = nil
				v3.Left:Fire(player)
			end

			break
		end
	end
end

local function characterAdded(instance, p)
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart", 15)

	if not humanoidRootPart then
		warn("Player did not load a HumanoidRootPart!")
	end

	v2[p] = humanoidRootPart
end

PlayerAddedHelper:OnCharacterAdded(characterAdded)
PlayerAddedHelper:OnPlayerAdded(function(p)
	AddPlayerToTrackers(p)
end)
Players.PlayerRemoving:Connect(function(player)
	RemovePlayerFromTrackers(player)
	v2[player] = nil
end)
RunService.Heartbeat:Connect(function()
	for _, v3 in pairs(v) do
		if v3.Part then
			v3.Origin = v3.Part.CFrame
			v3.Size = v3.Part.Size
		end

		for _, player in pairs(v3.Players) do
			local v4 = v2[player]

			if not v4 then
				continue
			end

			local position = v4.Position
			local size = v3.Config.IsPlane == false and v3.Size or Vector3.new(v3.Size.X, 1e999, v3.Size.Z)

			if IsPointInArea:Calculate(v3.Shape, position, v3.Origin, size) then
				if not v3.PlayersInProximity[player] then
					v3.PlayersInProximity[player] = true
					v3.Entered:Fire(player)
				end
			elseif v3.PlayersInProximity[player] then
				v3.PlayersInProximity[player] = nil
				v3.Left:Fire(player)
			end
		end
	end
end)
local PlayerLocation = {}

function PlayerLocation.CreateTracker(_)
	local v3 = PlayerLocationObject.new()
	table.insert(v, v3)
	return v3
end

function PlayerLocation.RemoveTracker(_, instance)
	for k, v3 in pairs(v) do
		if v3 ~= instance then
			continue
		end

		table.remove(v, k)
		instance:Destroy()
		break
	end
end

return PlayerLocation