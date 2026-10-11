local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local AnimalRarities = require(Shared.AnimalRarities)
local Playback = require(script.Playback)
local Interactions = require(script.Interactions)
local Audio = { play = Playback.play }

function Audio.start()
	Playback.start()
	Interactions.start()
end

function Audio.rarity(p, p2)
	local index = table.find(AnimalRarities.Order, p) or 1

	if index >= 5 then
		Playback.play("LegendaryFind", p2)
	elseif index >= 3 then
		Playback.play("RareFind", p2)
	end
end

function Audio.impact(position, p, p2, p3, p4)
	local v

	if p2 then
		v = p and "FindBreak" or p2 == "Egg" and "EggHit" or "OreHit"
	elseif not p3 or p3 == "Topsoil" or p3 == "Sand" or p3 == "Packed Dirt" or p3 == "Clay" then
		v = p and "DirtBreak" or "DirtHit"
	else
		v = p and "RockBreak" or "RockHit"
	end

	local remote

	if p4 == nil then
		remote = false
	else
		remote = p4 ~= Players.LocalPlayer
	end

	Playback.play(v, {
		Position = position,
		Remote = remote,
		Volume = remote and 0.48 or 1
	})
end

function Audio.result(p, value)
	if p == "Upgraded" or p == "Purchased" then
		Playback.play(value or "Upgrade")
	elseif p == "Equipped" or p == "Updated" then
		Playback.play(value or "Equip")
	elseif p == "Sold" or p == "SoldAll" then
		Playback.play(value or "Sell")
	elseif p == "Prompted" then
		Playback.play("Prompt")
	elseif p ~= "Ready" and p ~= "Loading" then
		Playback.play("Error")
	end
end

return Audio