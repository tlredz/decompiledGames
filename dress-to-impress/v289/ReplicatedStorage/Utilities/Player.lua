local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
local Promise = require(Packages.Promise)
require(Content.Types)
local promisify = Promise.promisify(Players.GetFriendsAsync)
local Player = { _friendCache = {} }

function Player.UserIdToName(p: number)
	local success, result = pcall(function()
		return Players:GetNameFromUserIdAsync(p)
	end)

	if success then
		return result
	end

	return nil
end

function Player.UserIdsToNames(items)
	local result = {}

	for _, item in items do
		local userIdToName = Player.UserIdToName(item)

		if userIdToName then
			result[item] = userIdToName
		end
	end

	return result
end

function Player.GetFriendEntriesPromise(p: number)
	if Player._friendCache[p] then
		return Promise.resolve(Player._friendCache[p])
	end

	return Promise.retryWithDelay(promisify, 3, 3, Players, p):andThen(function(object)
		local result = {}

		while true do
			for _, v in object:GetCurrentPage() do
				table.insert(result, v)
			end

			if object.IsFinished then
				Player._friendCache[p] = result
				return result
			else
				object:AdvanceToNextPageAsync()
			end
		end
	end)
end

function Player.GetPlayerGui()
	local playerGui

	repeat
		playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
		task.wait()
	until playerGui ~= nil

	return playerGui
end

function Player.ObservePlayer(callback)
	local playerAddedConnection = nil
	local v = {}

	local function OnPlayerAdded(p)
		if not playerAddedConnection.Connected then
			return
		end

		task.spawn(function()
			local v2 = callback(p)

			if typeof(v2) == "function" then
				if playerAddedConnection.Connected and p.Parent then
					v[p] = v2
				else
					task.spawn(v2)
				end
			end
		end)
	end

	local function OnPlayerRemoving(p) -- 1 equivalent call inferred from this helper
		local v2 = v[p]
		v[p] = nil

		if typeof(v2) == "function" then
			task.spawn(v2)
		end
	end

	playerAddedConnection = Players.PlayerAdded:Connect(OnPlayerAdded)
	local playerRemovingConnection = Players.PlayerRemoving:Connect(OnPlayerRemoving)
	task.defer(function()
		if not playerAddedConnection.Connected then
			return
		end

		for _, v2 in Players:GetPlayers() do
			task.spawn(OnPlayerAdded, v2)
		end
	end)
	return function()
		playerAddedConnection:Disconnect()
		playerRemovingConnection:Disconnect()
		local v2 = next(v)

		while v2 do
			OnPlayerRemoving(v2) -- inferred equivalent call
			v2 = next(v)
		end
	end
end

function Player.ObserveCharacter(callback)
	return Player.ObservePlayer(function(player)
		local v = nil
		local characterAddedConnection = nil

		local function OnCharacterAdded(instance)
			local v2 = nil
			task.defer(function()
				local v3 = callback(player, instance)

				if typeof(v3) == "function" then
					if characterAddedConnection.Connected and instance.Parent then
						v2 = v3
						v = v3
					else
						task.spawn(v3)
					end
				end
			end)
			local ancestryChangedConnection = nil
			ancestryChangedConnection = instance.AncestryChanged:Connect(function(_, parent)
				if parent == nil and ancestryChangedConnection.Connected then
					ancestryChangedConnection:Disconnect()

					if v2 ~= nil then
						task.spawn(v2)

						if v == v2 then
							v = nil
						end

						v2 = nil
					end
				end
			end)
		end

		characterAddedConnection = player.CharacterAdded:Connect(OnCharacterAdded)
		task.defer(function()
			if player.Character and characterAddedConnection.Connected then
				task.spawn(OnCharacterAdded, player.Character)
			end
		end)
		return function()
			characterAddedConnection:Disconnect()

			if v ~= nil then
				task.spawn(v)
				v = nil
			end
		end
	end)
end

return Player