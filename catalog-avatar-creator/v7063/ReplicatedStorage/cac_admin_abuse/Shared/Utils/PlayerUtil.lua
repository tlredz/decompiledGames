local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
require("@Types")
local module = require("@Packages/Janitor")
local module2 = require("@Packages/Promise")
local PlayerUtil = {}

function PlayerUtil.PromiseCreateCharacterFromUserId(p: number)
	return module2.new(function(callback)
		callback((Players:CreateHumanoidModelFromUserId(p)))
	end)
end

function PlayerUtil.ForEachCharacter(callback)
	local maid = module.new()

	local function callForCharacter(formatted: string, character)
		local maid2 = maid:Add(module.new(), "Destroy", formatted)
		maid2:LinkToInstance(character)
		maid2:Add(function()
			maid:RemoveNoClean(formatted)
		end)
		callback(character, maid2)
	end

	local function bindToPlayer(player)
		local formatted = `{player.UserId}`
		local formatted2 = `{formatted}_character`

		if player.Character then
			callForCharacter(formatted2, player.Character)
		end

		maid:Add(player.CharacterAdded:Connect(function(character)
			callForCharacter(formatted2, character)
		end), "Disconnect", formatted)
	end

	for _, v in Players:GetPlayers() do
		task.spawn(bindToPlayer, v)
	end

	maid:Add(Players.PlayerAdded:Connect(bindToPlayer))
	maid:Add(Players.PlayerRemoving:Connect(function(player)
		maid:Remove(`{player.UserId}`)
	end))
	return maid
end

function PlayerUtil.ForEachPlayer(callback)
	local maid = module.new()

	local function callForPlayer(p)
		local formatted = `{p.UserId}`
		local maid2 = maid:Add(module.new(), "Destroy", formatted)
		maid2:LinkToInstance(p)
		maid2:Add(function()
			maid:RemoveNoClean(formatted)
		end)
		callback(p, maid2)
	end

	for _, v in Players:GetPlayers() do
		task.spawn(callForPlayer, v)
	end

	maid:Add(Players.PlayerAdded:Connect(callForPlayer))
	return maid
end

function PlayerUtil.OnRagdollSettled(player, callback, value: number?, value2: number?)
	local v = value or 0.5
	local v2 = value2 or 1.8
	local character = player.Character

	if not character then
		warn("Player has no character for OnRagdollSettled!")
		return
	end

	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

	if humanoidRootPart then
		return task.spawn(function()
			local total = 0

			while player.Character == character and humanoidRootPart.Parent do
				local v3 = RunService.Heartbeat:Wait()

				if humanoidRootPart.AssemblyLinearVelocity.Magnitude <= v2 then
					total += v3

					if v <= total then
						break
					end
				else
					total = 0
				end
			end

			if player.Character == character then
				callback()
			end
		end)
	end

	warn("Failed to find HumanoidRootPart for Character!")
end

return PlayerUtil