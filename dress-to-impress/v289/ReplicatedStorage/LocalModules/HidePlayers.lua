local HidePlayers = {}
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local v = {}
local v2 = {}

local function hideCharacter(character) -- 3 equivalent calls inferred from this helper
	character.Parent = ReplicatedStorage
end

local function showCharacter(character) -- 1 equivalent call inferred from this helper
	character.Parent = workspace
end

local function toggleInstanceTransparency(instance, flag: boolean)
	for _, child in ipairs(instance:GetChildren()) do
		toggleInstanceTransparency(child, flag)
	end

	if instance:IsA("BasePart") or instance:IsA("Decal") then
		if flag then
			instance.LocalTransparencyModifier = 0.85
		else
			instance.LocalTransparencyModifier = 0
		end
	end
end

local function characterAdded(character, player) -- 1 equivalent call inferred from this helper
	local v3 = v2[player]

	if not v3 then
		return
	end

	if v3.Character and v3.Character.Parent then
		v3.Character.Parent = nil
	end

	v3.Character = character

	if next(v3.Sources) then
		hideCharacter(character) -- inferred equivalent call
	end
end

local function playerAdded(player)
	v2[player] = {
		Connection = player.CharacterAdded:Connect(function(character)
			local v3 = v2[player]

			if not v3 then
				return
			end

			if v3.Character and v3.Character.Parent then
				v3.Character.Parent = nil
			end

			v3.Character = character

			if next(v3.Sources) then
				hideCharacter(character) -- inferred equivalent call
			end
		end),
		Sources = table.clone(v)
	}

	if player.Character then
		characterAdded(player.Character, player) -- inferred equivalent call
	end
end

local function playerRemoved(player)
	local character = player.Character

	if character then
		toggleInstanceTransparency(character, false)
	end

	local v3 = v2[player]

	if not v3 then
		return
	end

	v3.Connection:Disconnect()
	v2[player] = nil
end

function HidePlayers.ToggleModelTransparency(_, p, flag: boolean)
	toggleInstanceTransparency(p, flag)
end

function HidePlayers:HidePlayer(player, value: string?)
	local v3 = v2[player]

	if not v3 then
		return
	end

	v3.Sources[value or "HidePlayers"] = true

	if player.Character then
		hideCharacter(player.Character) -- inferred equivalent call
	end
end

function HidePlayers:StopHidingPlayer(player, value: string?)
	local v3 = v2[player]

	if not v3 then
		return
	end

	v3.Sources[value or "HidePlayers"] = nil

	if player.Character and not next(v3.Sources) then
		showCharacter(player.Character) -- inferred equivalent call
	end
end

function HidePlayers.IsPlayerHidden(_, p, value: string?)
	local v3 = v2[p]

	if v3 then
		return v3.Sources[value or "HidePlayers"]
	end

	return false
end

function HidePlayers.AutoHidePlayers(_, value: string?, options)
	local v3 = options or {}
	local v4 = value or "HidePlayers"

	for k, _ in pairs(v2) do
		if table.find(v3, k) then
			HidePlayers:StopHidingPlayer(k, v4)
		else
			HidePlayers:HidePlayer(k, v4)
			task.wait()
		end
	end

	v[v4] = true
end

function HidePlayers.StopAutoHidingPlayers(_, value: string?)
	local v3 = value or "HidePlayers"

	for k, _ in pairs(v2) do
		HidePlayers:StopHidingPlayer(k, v3)
	end

	v[v3] = nil
end

function HidePlayers.GetHiddenPlayers(_, value: string?)
	local v3 = value or "HidePlayers"
	local result = {}

	for k, v4 in v2 do
		if v4.Sources[v3] then
			table.insert(result, k)
		end
	end

	return result
end

function HidePlayers:Init()
	local children = Players:GetChildren()
	Players.PlayerAdded:Connect(playerAdded)

	for _, v3 in ipairs(children) do
		playerAdded(v3)
	end

	Players.PlayerRemoving:Connect(playerRemoved)
end

HidePlayers:Init()
return HidePlayers