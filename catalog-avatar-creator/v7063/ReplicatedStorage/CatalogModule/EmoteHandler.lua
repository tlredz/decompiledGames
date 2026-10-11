local EmoteHandler = {}
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local function GetEquippedAssetIdMap(humanoidDescription) -- 1 equivalent call inferred from this helper
	local parentModule = require(script.Parent)
	local _, v = parentModule:GetEquippedAssetIds(humanoidDescription)
	return v
end

local function DoAssetIdMapsMatch(items, items2)
	for k in pairs(items) do
		if not items2[k] then
			return false
		end
	end

	for k in pairs(items2) do
		if not items[k] then
			return false
		end
	end

	return true
end

local function GetVPFAnimators(flag: boolean?)
	local localPlayer = Players.LocalPlayer
	local animators = {}

	if not (localPlayer and localPlayer:FindFirstChild("PlayerGui")) then
		return animators
	end

	local v

	if flag then
		local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid")
		local humanoidDescription = humanoid and humanoid:FindFirstChildOfClass("HumanoidDescription")

		if not humanoidDescription then
			return animators
		end

		local parentModule = require(script.Parent)
		local equippedAssetIds
		equippedAssetIds, v = parentModule:GetEquippedAssetIds(humanoidDescription)
	end

	for _, v2 in pairs(CollectionService:GetTagged("AvatarViewportFrame")) do
		local worldModel = v2:FindFirstChild("WorldModel")
		local npc = worldModel and worldModel:FindFirstChild("NPC")
		local humanoid = npc and npc:FindFirstChild("Humanoid")

		if not (humanoid and v2:IsDescendantOf(localPlayer.PlayerGui)) then
			continue
		end

		local v3

		if v then
			local humanoidDescription = humanoid:FindFirstChildOfClass("HumanoidDescription")

			if humanoidDescription == nil then
				v3 = false
			else
				v3 = DoAssetIdMapsMatch(v, GetEquippedAssetIdMap(humanoidDescription)) -- inferred equivalent call
			end
		else
			v3 = true
		end

		if v3 then
			table.insert(animators, humanoid:FindFirstChild("Animator") or Instance.new("Animator", humanoid))
		end
	end

	return animators
end

local function GetCharacterAnimator() -- 1 equivalent call inferred from this helper
	local localPlayer = Players.LocalPlayer
	local humanoid = localPlayer and localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid")

	if humanoid then
		return humanoid:FindFirstChild("Animator") or Instance.new("Animator", humanoid)
	end
end

local function StopEmotesOnAnimator(object)
	for _, v in pairs(object and object:GetPlayingAnimationTracks() or {}) do
		if not v:HasTag("Emote") then
			continue
		end

		v.Name = "StoppedEmote"
		v:Stop()
	end
end

function EmoteHandler:StopEmotes(flag: boolean?)
	for _, v in pairs((GetVPFAnimators())) do
		StopEmotesOnAnimator(v)
	end

	if flag then
		StopEmotesOnAnimator(GetCharacterAnimator())
	end
end

local function PlayEmoteOnAnimator(animator, animation, name: string, timePosition: number?)
	if not animator then
		return nil
	end

	local track = animator:LoadAnimation(animation)
	track.Name = name
	track.Looped = true
	track.Priority = Enum.AnimationPriority.Action
	track:Play()

	if timePosition then
		track.TimePosition = timePosition
	end

	track:AddTag("Emote")

	if track.Length == 0 then
		task.spawn(function()
			local lastTime = os.clock()

			while track.Length == 0 and os.clock() - lastTime < 10 do
				task.wait(0.1)
			end

			track.Looped = true
		end)
	end

	return track
end

local function PlayEmoteOnCharacter(p, name: string, timePosition: number?)
	local playEmoteOnAnimator = PlayEmoteOnAnimator(GetCharacterAnimator(), p, name, timePosition) -- inferred equivalent call

	if playEmoteOnAnimator then
		local runningConnection = nil
		runningConnection = Players.LocalPlayer.Character.Humanoid.Running:Connect(function(p2)
			if p2 > 5 then
				runningConnection:Disconnect()
				runningConnection = nil
				playEmoteOnAnimator:Stop()
			end
		end)
	end
end

function EmoteHandler.PlayEmote(_, id: number)
	EmoteHandler:StopEmotes(true)
	local v = game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
		Action = "InsertEmoteAnimation",
		Id = id,
		CheckBlacklist = true
	})

	if not v then
		return
	end

	local formatted = `{id or "N/A"}`
	PlayEmoteOnCharacter(v, formatted)

	for _, v2 in pairs((GetVPFAnimators(true))) do
		PlayEmoteOnAnimator(v2, v, formatted)
	end
end

local function FindPlayingEmoteTrack(player)
	local humanoid = player and player.Character and player.Character:FindFirstChild("Humanoid")
	local animator = humanoid and humanoid:FindFirstChild("Animator")

	for _, v in pairs(animator and animator:GetPlayingAnimationTracks() or {}) do
		if v.Priority == Enum.AnimationPriority.Action and v.Animation then
			return v
		end
	end

	return nil
end

function EmoteHandler.CanSyncWithPlayer(_, p)
	return p ~= Players.LocalPlayer and FindPlayingEmoteTrack(p) ~= nil
end

local function GetCharacterPosition(player) -- 2 equivalent calls inferred from this helper
	local humanoidRootPart = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return humanoidRootPart and humanoidRootPart.Position
end

local function FindNearbyEmotingPlayer()
	local characterPosition = GetCharacterPosition(Players.LocalPlayer) -- inferred equivalent call

	if not characterPosition then
		return nil
	end

	local v = {}

	for _, player in pairs(Players:GetPlayers()) do
		local v2

		if player == Players.LocalPlayer then
			v2 = false
		else
			v2 = GetCharacterPosition(player) -- inferred equivalent call
		end

		if v2 then
			table.insert(v, {
				Player = player,
				Distance = (v2 - characterPosition).Magnitude
			})
		end
	end

	table.sort(v, function(a, b)
		return a.Distance < b.Distance
	end)

	for k, v2 in pairs(v) do
		if k > 1 and v2.Distance > 15 then
			break
		end

		if FindPlayingEmoteTrack(v2.Player) then
			return v2.Player
		end
	end

	return nil
end

local function FindPlayerFromName(value: string)
	local v = string.lower(value)
	local v2 = nil

	for _, v3 in pairs(Players:GetPlayers()) do
		if v3 == Players.LocalPlayer then
			continue
		end

		local name = string.lower(v3.Name)
		local displayName = string.lower(v3.DisplayName)

		if name == v or displayName == v then
			return v3
		end

		if v2 or not (string.sub(name, 1, #v) == v or string.sub(displayName, 1, #v) == v) then
			continue
		end

		v2 = v3
	end

	return v2
end

function EmoteHandler:SyncEmote(p)
	local playingEmoteTrack = FindPlayingEmoteTrack(p)

	if not playingEmoteTrack then
		return false
	end

	EmoteHandler:StopEmotes(true)
	PlayEmoteOnCharacter(
		playingEmoteTrack.Animation,
		`{string.match(playingEmoteTrack.Animation.AnimationId, "%d+") or "SyncedEmote"}`,
		playingEmoteTrack.TimePosition
	)
	game.ReplicatedStorage.Events.SyncEmoteRemoteEvent:FireServer(p)
	return true
end

if not RunService:IsClient() then
	return EmoteHandler
end

game.ReplicatedStorage.Events.StopEmotesRemoteEvent.OnClientEvent:Connect(function()
	EmoteHandler:StopEmotes(true)
end)
task.spawn(function()
	local TextChatService = game:GetService("TextChatService")
	TextChatService:WaitForChild("ChatCommands"):WaitForChild("SyncEmote").Triggered:Connect(function(_, value: string)
		local v = string.split(value, " ")
		table.remove(v, 1)

		if string.lower(v[1] or "") == "emote" then
			table.remove(v, 1)
		end

		local v2 = v[1]

		if v2 and v2 ~= "" then
			local playerFromName = FindPlayerFromName(v2)

			if not playerFromName then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire(`No player named '{v2}' was found.`)
			elseif not EmoteHandler:SyncEmote(playerFromName) then
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire(playerFromName.DisplayName .. " is not playing an emote.")
			end
		else
			local nearbyEmotingPlayer = FindNearbyEmotingPlayer()

			if nearbyEmotingPlayer then
				EmoteHandler:SyncEmote(nearbyEmotingPlayer)
			else
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Nobody near you is playing an emote.")
			end
		end
	end)
end)

local function AlignSyncedEmote(instance)
	local player = Players:FindFirstChild(instance:GetAttribute("SyncEmoteTo") or "")

	if player and player:IsA("Player") then
		task.spawn(function()
			for _ = 1, 20 do
				local playingEmoteTrack = FindPlayingEmoteTrack(instance)
				local playingEmoteTrack2 = FindPlayingEmoteTrack(player)

				if
					playingEmoteTrack
					and playingEmoteTrack2
					and string.match(playingEmoteTrack.Animation.AnimationId, "%d+") == string.match(
						playingEmoteTrack2.Animation.AnimationId,
						"%d+"
					)
				then
					playingEmoteTrack.TimePosition = playingEmoteTrack2.TimePosition
					break
				else
					task.wait(0.25)
				end
			end
		end)
	end
end

local function WatchPlayerForEmoteSync(instance)
	instance:GetAttributeChangedSignal("SyncEmoteTo"):Connect(function()
		AlignSyncedEmote(instance)
	end)

	if instance:GetAttribute("SyncEmoteTo") then
		AlignSyncedEmote(instance)
	end
end

Players.PlayerAdded:Connect(WatchPlayerForEmoteSync)

for _, v in pairs(Players:GetPlayers()) do
	WatchPlayerForEmoteSync(v)
end

local function OnCharacterAdded(instance)
	instance:WaitForChild("Humanoid").ApplyDescriptionFinished:Connect(function()
		EmoteHandler:StopEmotes()
	end)
end

local LocalPlayer = Players.LocalPlayer
LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	task.defer(OnCharacterAdded, LocalPlayer.Character)
end

return EmoteHandler