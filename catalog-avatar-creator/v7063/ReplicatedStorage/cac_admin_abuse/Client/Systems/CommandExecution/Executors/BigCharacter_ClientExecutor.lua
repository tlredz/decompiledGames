local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@CameraShakeController")
local module3 = require("@SFX")
local v = {}

for k, _ in module3.BigCharacter do
	table.insert(v, k)
end

local v2 = {
	MaxMagnitude = 0.9,
	Roughness = 6,
	Intensity = 0,
	FadeIn = 0.1,
	FadeOut = 0.5,
	PositionInfluence = createVector(0.1, 0.1, 0.05),
	RotationInfluence = createVector(0.8, 0.8, 0.5)
}
local v3 = {
	MaxMagnitude = 0.5,
	Roughness = 5,
	Intensity = 0,
	FadeIn = 0.1,
	FadeOut = 0.4,
	PositionInfluence = createVector(0.08, 0.08, 0.04),
	RotationInfluence = createVector(0.6, 0.6, 0.4)
}

local function applyFootstepsToCharacter(character, janitor)
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

	if not humanoidRootPart then
		return
	end

	local running = humanoidRootPart:FindFirstChild("Running")

	if not running then
		return
	end

	local soundId = running.SoundId

	local function pickRandom() -- 2 equivalent calls inferred from this helper
		local v4 = v[math.random(1, #v)]
		running.SoundId = `rbxassetid://{module3.BigCharacter[v4].SoundId}`
	end

	pickRandom() -- inferred equivalent call
	janitor:Add(running.DidLoop:Connect(function()
		pickRandom() -- inferred equivalent call
	end))
	janitor:Add(function()
		if running.Parent then
			running.SoundId = soundId
		end
	end)
end

local BigCharacterClientExecutor = {}
BigCharacterClientExecutor.PayloadType = module.strictInterface({ ExecutorId = module.number })

function BigCharacterClientExecutor.Start(p)
	local janitor = p.Janitor

	for _, v4 in Players:GetPlayers() do
		if v4.Character then
			applyFootstepsToCharacter(v4.Character, janitor)
		end

		janitor:Add(v4.CharacterAdded:Connect(function(character)
			applyFootstepsToCharacter(character, janitor)
		end))
	end

	janitor:Add(Players.PlayerAdded:Connect(function(player)
		janitor:Add(player.CharacterAdded:Connect(function(character)
			applyFootstepsToCharacter(character, janitor)
		end))
	end))
	local v4 = "BigCharacter_Inflate" .. p.InstanceId
	module2:BeginDynamic(v4, v2)
	module2:UpdateDynamic(v4, 1)
	local thread = task.delay(1.6, function()
		module2:EndDynamic(v4, v2.FadeOut)
	end)
	janitor:Add(function()
		task.cancel(thread)
		module2:EndDynamic(v4, v2.FadeOut)
	end)
end

function BigCharacterClientExecutor.Stop(p)
	local v4 = "BigCharacter_Deflate" .. p.InstanceId
	module2:BeginDynamic(v4, v3)
	module2:UpdateDynamic(v4, 1)
	local thread = task.delay(1.3, function()
		module2:EndDynamic(v4, v3.FadeOut)
	end)
	p.Janitor:Add(function()
		task.cancel(thread)
		module2:EndDynamic(v4, v3.FadeOut)
	end)
end

return BigCharacterClientExecutor