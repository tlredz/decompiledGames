local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
local module2 = require("@Assets")
local LocalPlayer = Players.LocalPlayer
local children = module2.EmoteAnimations:GetChildren()
local ClassicConcertClientExecutor = {}
ClassicConcertClientExecutor.PayloadType = module.interface({})

function ClassicConcertClientExecutor.Start(p)
	local payload = p.Payload
	print("ClassicConcert:Start (Client)", payload)
	local vfx = module2.ClassicConcert.VFX
	local add = p.Janitor:Add(vfx:Clone())
	add.Parent = workspace

	local function playRandomDance(character)
		local v = children[math.random(1, #children)]
		local humanoid = character:WaitForChild("Humanoid", 15)

		if not humanoid then
			return
		end

		local animator = humanoid:WaitForChild("Animator", 15)

		if not animator then
			return
		end

		task.wait()
		local track = animator:LoadAnimation(v)
		track:Play()
		p.Janitor:Add(function()
			track:Stop()
		end, nil, "StopAnimation")
	end

	if LocalPlayer.Character then
		playRandomDance(LocalPlayer.Character)
	end

	p.Janitor:Add(LocalPlayer.CharacterAdded:Connect(playRandomDance), "Disconnect")
	p.Janitor:Add(LocalPlayer.CharacterRemoving:Connect(function()
		p.Janitor:RemoveNoClean("StopAnimation")
	end), "Disconnect")
end

function ClassicConcertClientExecutor:Stop()
	print("ClassicConcert:Stop (Client)")
end

return ClassicConcertClientExecutor