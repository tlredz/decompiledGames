local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local parent = script.Parent
local Janitor = require(parent.Parent.Janitor)
local Promise = require(parent.Parent.Promise)
local TblUtil = require(parent.TblUtil)
require(parent.RailUtilTypes)
local traceback = nil
local v = RunService:IsServer() and 0 or 1
local v2 = { __mode = "kv" }

local function _GetCharactersFolder() -- 2 equivalent calls inferred from this helper
	return workspace:FindFirstChild("Characters")
end

local function createCleanerConnection(instance)
	local v3 = true
	local id = v
	v += 2

	local function cleanup()
		if not v3 then
			return
		end

		v3 = false

		if typeof(instance) == "function" then
			instance()
		else
			instance:Destroy()
		end
	end

	return table.freeze({
		Id = id,
		Destroy = cleanup,
		Disconnect = cleanup,
		IsConnected = function()
			return v3
		end
	})
end

local function assertFunction(callback, flag: boolean?) -- 4 equivalent calls inferred from this helper
	if flag and callback == nil then
		return
	end

	assert(callback, "Missing Function to execute.")
	assert(typeof(callback) == "function", "Function must be a function.")
end

local function assertPlayer(player) -- 2 equivalent calls inferred from this helper
	assert(not player or player:IsA("Player"), "Invalid Player.")
end

local v3 = {
	getCharactersFolder = function()
		local charactersFolder = _GetCharactersFolder() -- inferred equivalent call

		if not charactersFolder then
			if RunService:IsServer() then
				warn("Failed to find Characters folder! Creating...")
				warn("Please create a folder named 'Characters' in workspace ahead of time.")
				charactersFolder = Instance.new("Folder")
				charactersFolder.Name = "Characters"
				charactersFolder.Parent = workspace
			else
				warn("Failed to find characters folder! Waiting...")
				charactersFolder = workspace:WaitForChild("Characters")
			end
		end

		assert(charactersFolder, "Characters folder not found! (PlayerUtil.lua)")
		return charactersFolder
	end
}

function v3.promiseCharactersFolder()
	return Promise.new(function(callback)
		return callback(v3.getCharactersFolder())
	end)
end

function v3.promiseCharacter(player, p: number?)
	if _GetCharactersFolder() ~= nil then -- inferred equivalent call
		return v3.promiseCharactersFolder():andThen(function(ancestor)
			local character = player.Character

			if character and character:IsDescendantOf(ancestor) then
				return Promise.resolve(character)
			end

			if p and p == 0 then
				return Promise.reject("Character not found")
			end

			local v4 = Promise.fromEvent(ancestor.DescendantAdded, function(p2)
				return p2 == player.Character
			end)

			if p then
				return (v4:timeout(p, "Timed out waiting for character!"))
			end

			return v4
		end)
	end

	if player.Character then
		return Promise.resolve(player.Character)
	end

	local v4 = Promise.fromEvent(player.CharacterAdded)

	if p then
		return (v4:timeout(p, "Timed out waiting for character!"))
	end

	return v4
end

v3.getCharacter = v3.promiseCharacter

function v3.getPlayerFromCharacterDescendant(instance)
	for _, v4 in ipairs(Players:GetPlayers()) do
		if v4.Character and instance:IsDescendantOf(v4.Character) then
			return v4
		end
	end

	return nil
end

function v3.getCharacterFromDescendant(instance)
	if not instance:IsDescendantOf(v3.getCharactersFolder()) then
		return nil
	end

	for _, ancestor in v3.getAllLoadedCharacters() do
		if instance:IsDescendantOf(ancestor) then
			return ancestor
		end
	end

	return nil
end

function v3.getAllLoadedCharacters()
	local charactersFolder = v3.getCharactersFolder()
	local characters = {}

	for _, v4 in Players:GetPlayers() do
		local character = v4.Character

		if character and character:IsDescendantOf(charactersFolder) then
			table.insert(characters, character)
		end
	end

	return characters
end

function v3.forEachCharacter(callback, player)
	assertFunction(callback, false) -- inferred equivalent call
	assertPlayer(player) -- inferred equivalent call
	local traceback2 = debug.traceback()
	local object = setmetatable({}, v2)
	local maid = Janitor.new()
	local cleanerConnection = createCleanerConnection(maid)

	local function CheckChar(character)
		assert(cleanerConnection:IsConnected(), "Connection already disconnected.")
		assert(character, "Character is nil.")
		local playerFromCharacter = Players:GetPlayerFromCharacter(character)
		assert(playerFromCharacter, "Character does not belong to a player.")

		if object[playerFromCharacter] then
			return warn("Already setup Character:", character, traceback2)
		end

		local maid2 = Janitor.new()
		maid2:Add(function()
			object[playerFromCharacter] = nil
		end)
		maid2:Add(task.spawn(callback, character, maid2))
		maid:Add(maid2, "Destroy", tostring(playerFromCharacter.UserId) .. "_CharJani")
	end

	local function SetupPlayer(player2)
		local userId = tostring(player2.UserId)
		maid:Add(player2.CharacterAdded:Connect(function()
			maid:AddPromise(v3.promiseCharacter(player2, 5):andThen(CheckChar))
		end), "Disconnect", userId .. "_CharacterAdded")

		if player2.Character then
			maid:AddPromise(v3.promiseCharacter(player2, 5):andThen(CheckChar))
		end

		maid:Add(player2.CharacterRemoving:Connect(function()
			maid:Remove(userId .. "_CharJani")
		end), "Disconnect", userId .. "_CharacterRemoving")
	end

	if player then
		SetupPlayer(player)
		maid:Add(v3.onPlayerRemoving(player, function()
			cleanerConnection:Destroy()
		end))
	else
		maid:Add(v3.forEachPlayer(SetupPlayer))
		maid:Add(Players.PlayerRemoving:Connect(function(player2)
			local userId = tostring(player2.UserId)
			maid:Remove(userId .. "_CharacterAdded")
			maid:Remove(userId .. "_CharacterRemoving")
			maid:Remove(userId .. "_CharJani")
		end))
	end

	return cleanerConnection
end

function v3.forEachPlayer(callback)
	assertFunction(callback, false) -- inferred equivalent call
	local object = setmetatable({}, v2)
	local maid = Janitor.new()
	local cleanerConnection = createCleanerConnection(maid)

	local function CheckPlayer(p)
		if table.find(object, p) then
			return
		end

		table.insert(object, p)
		local maid2 = maid:Add(Janitor.new(), nil, p)
		maid2:Add(task.spawn(callback, p, maid2))
	end

	maid:Add(Players.PlayerAdded:Connect(CheckPlayer))
	maid:Add(Players.PlayerRemoving:Connect(function(player)
		maid:Remove(player)
		TblUtil.SwapRemoveFirstValue(object, player)
	end))

	for _, v4 in ipairs(Players:GetPlayers()) do
		CheckPlayer(v4)
	end

	return cleanerConnection
end

function v3.onPlayerRemoving(player, callback, ...)
	assertFunction(callback, false) -- inferred equivalent call
	assertPlayer(player) -- inferred equivalent call
	local maid = Janitor.new()
	local cleanerConnection = createCleanerConnection(maid)
	local v4 = { select(1, ...) }
	maid:Add(Players.PlayerRemoving:Connect(function(player2)
		if player == player2 then
			cleanerConnection:Destroy()
			callback(table.unpack(v4))
		end
	end))
	return cleanerConnection
end

function v3.setupCharacterInitialization(callback)
	assertFunction(callback, true) -- inferred equivalent call

	if traceback then
		error("Character initialization already setup. Calling this function multiple times is not supported.\nOriginal call: " .. tostring(traceback) .. "\n\nCurrent call: ")
	end

	traceback = debug.traceback()
	return v3.forEachPlayer(function(player)
		local function onCharAdded(character)
			if not character then
				return
			end

			local charactersFolder = v3.getCharactersFolder()

			while character.Parent ~= charactersFolder do
				character.Parent = charactersFolder
				task.wait()
			end

			if callback then
				callback(character)
			end

			character.Parent = charactersFolder
		end

		player.CharacterAdded:Connect(onCharAdded)
		onCharAdded(player.Character)
	end)
end

return table.freeze(v3)