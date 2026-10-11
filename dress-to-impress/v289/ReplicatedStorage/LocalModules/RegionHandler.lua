local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Timer = require(ReplicatedStorage.Utilities:WaitForChild("Timer"))
local Trove = require(ReplicatedStorage.Utilities:WaitForChild("Trove"))

local function isOnPadInternal(p, humanoidRootPart) -- 1 equivalent call inferred from this helper
	local touchingParts = humanoidRootPart:GetTouchingParts()
	return table.find(touchingParts, p) or false
end

local function isPlayerOnPadInternal(p, localPlayer) -- 2 equivalent calls inferred from this helper
	local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if not humanoidRootPart then
		return false
	end

	if humanoidRootPart then
		humanoidRootPart = isOnPadInternal(p, humanoidRootPart) -- inferred equivalent call
	end

	return humanoidRootPart
end

return function(p)
	if RunService:IsServer() then
		return
	end

	local bindableEvent = Instance.new("BindableEvent")
	local bindableEvent2 = Instance.new("BindableEvent")
	local localPlayer = Players.LocalPlayer
	local playerOnPadInternal = isPlayerOnPadInternal(p, localPlayer) -- inferred equivalent call
	local v = Trove.new()

	local function update() -- 1 equivalent call inferred from this helper
		local playerOnPadInternal2 = isPlayerOnPadInternal(p, localPlayer) -- inferred equivalent call

		if playerOnPadInternal2 ~= playerOnPadInternal then
			if playerOnPadInternal2 then
				bindableEvent:Fire()
			else
				bindableEvent2:Fire()
			end
		end

		playerOnPadInternal = playerOnPadInternal2
	end

	local function isOnPad()
		return playerOnPadInternal
	end

	p.Touched:Connect(function() end)
	Timer.Simple(0, function()
		update() -- inferred equivalent call
	end, true)
	return {
		destroy = function()
			v:Destroy()
		end,
		isOnPad = isOnPad,
		playerEntered = bindableEvent.Event,
		playerExited = bindableEvent2.Event
	}
end