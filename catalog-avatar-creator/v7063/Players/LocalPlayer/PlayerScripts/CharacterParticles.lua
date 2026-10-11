local characterParticlesRemoteEvent = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("CharacterParticlesRemoteEvent")
local particles = game.ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Particles")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local v = 10

for _, v2 in pairs(Enum.SavedQualitySetting:GetEnumItems()) do
	local value = v2.Value
	v = math.max(v, value)
end

local function PlayParticles(player, instance)
	local clones = {}

	for _, part in pairs(instance:FindFirstChild("AllRigs") and instance.AllRigs:GetChildren() or instance[player.Character.Humanoid.RigType.Name]:GetChildren()) do
		if not part:IsA("BasePart") then
			continue
		end

		for _, child in pairs(part:GetChildren()) do
			if not (child:IsA("ParticleEmitter") or child:IsA("Attachment") and child:FindFirstChildOfClass("ParticleEmitter")) then
				continue
			end

			local v2 = part
			local v3 = child
			pcall(function()
				local child2 = player.Character:FindFirstChild(v2.Name)

				if child2 then
					local clone = v3:Clone()
					clone.Parent = child2
					table.insert(clones, clone)
				end
			end)
		end
	end

	local max = 0
	local function Emit(emitter)
		if emitter:IsA("ParticleEmitter") then
			emitter.LockedToPart = true
			local emitCount = emitter:GetAttribute("EmitCount") or 1
			local v2 = UserGameSettings.SavedQualityLevel.Value == Enum.SavedQualitySetting.Automatic.Value and v / 2
				or UserGameSettings.SavedQualityLevel.Value
			emitter:Emit((math.ceil(emitCount / (v + 1 - v2))))

			if max < emitter.Lifetime.Max then
				max = emitter.Lifetime.Max
			end
		end

		for _, child in pairs(emitter:GetChildren()) do
			Emit(child)
		end
	end

	for _, v2 in pairs(clones) do
		Emit(v2)
	end

	task.delay(max + 1, function()
		for _, v2 in pairs(clones) do
			v2:Destroy()
		end
	end)
end

characterParticlesRemoteEvent.OnClientEvent:Connect(PlayParticles)
game.TextChatService.ChatCommands.Particles.Triggered:Connect(function(_, value: string)
	local v2 = string.gsub(value, "/particles%s*", "")
	local child = v2 and particles:FindFirstChild(v2)

	if child then
		PlayParticles(game.Players.LocalPlayer, child)
	end
end)

local function OnPlayerAdded(player) -- 1 equivalent call inferred from this helper
	if game.ReplicatedStorage.Configs.VFX:GetAttribute("CharacterSmokeParticlesEnabled") then
		player.CharacterAdded:Connect(function(character)
			character:WaitForChild("Humanoid").ApplyDescriptionFinished:Connect(function(_)
				PlayParticles(player, particles.OutfitChanged)
			end)
			local thread = nil
			character.ChildAdded:Connect(function(part)
				if
					thread == nil
					and part:IsA("BasePart")
					and particles.OutfitChanged[player.Character.Humanoid.RigType.Name]:FindFirstChild(part.Name)
				then
					thread = task.delay(0.025, function()
						thread = nil
						PlayParticles(player, particles.OutfitChanged, true)
					end)
				end
			end)
		end)
	end
end

game.Players.PlayerAdded:Connect(OnPlayerAdded)

for _, v2 in pairs(game.Players:GetPlayers()) do
	OnPlayerAdded(v2) -- inferred equivalent call
end