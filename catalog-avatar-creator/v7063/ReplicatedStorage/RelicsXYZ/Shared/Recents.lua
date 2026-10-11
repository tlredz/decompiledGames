local parent = script.Parent
local Guard = require(parent.Guard)
local Network = require(parent.Network)
local PlayerData = require(parent.PlayerData)
local RunContext = require(parent.RunContext)
local MusicData = require(parent.MusicData)
local Players = game:GetService("Players")
local StudioService

if RunContext.IsEdit then
	StudioService = game:GetService("StudioService")
else
	StudioService = nil
end

local function OneString(...)
	local v = ...
	return Guard.String(v)
end

local event = Network.Event("RELICSxyz_PushRecentEmote", OneString)
local event2 = Network.Event("RELICSxyz_PushRecentSong", OneString)

local function getUserId() -- 2 equivalent calls inferred from this helper
	if RunContext.IsServer then
		return nil
	end

	if RunContext.IsEdit and StudioService then
		return StudioService:GetUserId()
	end

	local localPlayer = Players.LocalPlayer
	return localPlayer and localPlayer.UserId
end

local function pushRecentInternal(p: string, id: string, p2: number)
	local v = PlayerData.Get(p2)

	if not (v and v.IsLoaded) then
		warn("[Recents] Data not loaded for userId:", p2)
	elseif id == "" or id == nil then
		warn("[Recents] Empty itemId provided")
	else
		v:Patch(function(p3)
			local recents = p3.Recents
			local v2 = nil

			for k, recent in recents do
				if not (recent.Type == p and recent.Id == id) then
					continue
				end

				v2 = k
				break
			end

			if v2 then
				table.remove(recents, v2)
			end

			table.insert(recents, 1, { Type = p, Id = id })

			while #recents > 10 do
				table.remove(recents)
			end

			p3.Recents = recents
		end)
	end
end

local function pushRecentSong(id: string, p: number?)
	if MusicData.IsSongOfEmote(`rbxassetid://{id}`) then
		return
	end

	if RunContext.IsServer then
		if p then
			pushRecentInternal("SONG", id, p)
		end
	elseif StudioService then
		pushRecentInternal("SONG", id, StudioService:GetUserId())
	else
		event2:Client():Fire(id)
	end
end

local function pushRecentAura(id: string, p: number?)
	if not p then
		p = getUserId() -- inferred equivalent call
	end

	if p then
		pushRecentInternal("AURA", id, p)
	end
end

local function pushRecentEmote(id: string, p: number?)
	if RunContext.IsServer then
		if p then
			pushRecentInternal("EMOTE", id, p)
		end
	elseif StudioService then
		pushRecentInternal("EMOTE", id, StudioService:GetUserId())
	else
		event:Client():Fire(id)
	end
end

local function pushRecentSkin(id: string, p: number?)
	if not p then
		p = getUserId() -- inferred equivalent call
	end

	if p then
		pushRecentInternal("SKIN", id, p)
	end
end

if RunContext.IsServer then
	event:Server():On(function(p, id: string)
		pushRecentInternal("EMOTE", id, p.UserId)
	end)
	event2:Server():On(function(p, id: string)
		pushRecentInternal("SONG", id, p.UserId)
	end)
end

return table.freeze({
	PushRecentSong = pushRecentSong,
	PushRecentAura = pushRecentAura,
	PushRecentEmote = pushRecentEmote,
	PushRecentSkin = pushRecentSkin,
	MAX_RECENTS = 10
})