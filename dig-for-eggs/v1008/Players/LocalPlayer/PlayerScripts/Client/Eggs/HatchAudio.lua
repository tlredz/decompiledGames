local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EggConfig = require(ReplicatedStorage.Shared.EggConfig)
local Audio = require(script.Parent.Parent.Audio)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local EggCatalog = require(ReplicatedStorage2.Shared.EggCatalog)

local function options(p, p2) -- 2 equivalent calls inferred from this helper
	local remote = p ~= Players.LocalPlayer
	local position

	if remote then
		position = p2.Position
	end

	return {
		Position = position,
		Remote = remote,
		Volume = remote and 0.45 or 1
	}
end

local HatchAudio = {}

function HatchAudio.start(p, p2, p3)
	local v = workspace:GetServerTimeNow() - p3

	for i = 0, 5 do
		local v2 = EggConfig.HatchShakeSeconds * math.sqrt(i / 6)

		if v2 < v - 0.15 then
			continue
		end

		local v3 = i
		task.delay(math.max(0, v2 - v), function()
			local v4 = workspace:GetServerTimeNow() - p3

			if v2 + 0.2 < v4 then
				return
			end

			local v5 = options(p, p2) -- inferred equivalent call
			v5.Pitch = v3 * 1.2
			Audio.play("HatchTick", v5)
		end)
	end
end

function HatchAudio.reveal(p, p2, p3)
	local v = options(p, p2) -- inferred equivalent call
	Audio.play("Hatch", v)
	Audio.rarity(EggCatalog.Types[p3].Rarity, v)
end

function HatchAudio.update(instance, state, audioStatus, _)
	local v = instance:GetAttribute("OwnerUserId") == Players.LocalPlayer.UserId
	local v2 = {
		Position = state.frame.Position,
		Source = instance,
		Remote = not v,
		Volume = v and 1 or 0.45
	}

	if audioStatus == "Ready" and state.audioStatus == "Growing" and v then
		Audio.play("EggReady", v2)
	end

	state.audioStatus = audioStatus
end

return HatchAudio