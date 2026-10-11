local createVector = vector.create
local Players = game:GetService("Players")
local parent = script.Parent
local Auras = require(parent.Auras)
local Backend = require(parent.Backend)
local Emotes = require(parent.Emotes)
local GamePasses = require(parent.GamePasses)
local Guard = require(parent.Guard)
local Marketplace = require(parent.Marketplace)
local Migration = require(parent.Migration)
local MusicData = require(parent.MusicData)
local Mutex = require(parent.Mutex)
local Network = require(parent.Network)
local Ownership = require(parent.Ownership)
local PlayerData = require(parent.PlayerData)
local Promise = require(parent.Promise)
local Recents = require(parent.Recents)
local RunContext = require(parent.RunContext)
local ServerAudio = require(parent.ServerAudio)
local Settings = require(parent.Settings)
local Signal = require(parent.Signal)
local Tags = require(parent.Tags)
local Trove = require(parent.Trove)
local v = {}
local event = Network.Event("RELICSxyz_EquipUGCSkin", Guard.Optional(Guard.String))
local v2 = {}
local v3 = {}
local v4 = {}
local skinAdded = Signal.new()
local skinRemoved = Signal.new()
local boomboxConfigAdded = Signal.new()
local boomboxConfigRemoved = Signal.new()
local PatchFeed = ServerAudio.PatchFeed
local SendAudioPatch = ServerAudio.SendAudioPatch
local fn = nil

local function setBoomboxVisibilityHandler(callback)
	assert(
		RunContext.IsServer or RunContext.IsEdit,
		"Boombox.SetBoomboxVisibilityHandler should only be called on the server."
	)
	fn = callback
end

local function getSkins()
	return table.clone(v)
end

local function createWire(sourceInstance, p) -- 9 equivalent calls inferred from this helper
	local wire = Instance.new("Wire")
	wire.SourceInstance = sourceInstance
	wire.TargetInstance = p
	wire.Parent = p
	return wire
end

local function getBoomboxConfigs(_)
	local result = {}

	for _, v5 in v3 do
		table.insert(result, v5)
	end

	table.sort(result, function(a, b)
		return a.Priority > b.Priority
	end)
	return result
end

Tags.BindWithMaid("RelicsBoombox", function(instance, maid)
	local gamePass = tonumber(instance:GetAttribute("GamePass"))
	local priority = tonumber(instance:GetAttribute("Priority")) or 0
	local accessoryId = instance:GetAttribute("AccessoryId")
		or instance:GetAttribute("AssetId")
		or instance:GetAttribute("ProductId")
	local giftProductId = tonumber(instance:GetAttribute("GiftProductId"))
	local accessoryType = instance:GetAttribute("AccessoryType")
	local productType = instance:GetAttribute("ProductType")
	local legacyIds = instance:GetAttribute("LegacyIds") or instance:GetAttribute("LegacyId")

	if typeof(accessoryType) ~= "EnumItem" or not accessoryType:IsA("AccessoryType") then
		if type(accessoryType) == "string" then
			accessoryType = Enum.AccessoryType:FromName(accessoryType) or Enum.AccessoryType.Back
		else
			accessoryType = Enum.AccessoryType.Back
		end
	end

	if typeof(productType) ~= "EnumItem" or not productType:IsA("InfoType") then
		if type(productType) == "string" then
			productType = Enum.InfoType:FromName(productType) or Enum.InfoType.Asset
		else
			productType = Enum.InfoType.Asset
		end
	end

	local legacyIds2 = not legacyIds and {} or Migration.ParseLegacyIds(legacyIds)

	if gamePass then
		table.insert(legacyIds2, { Id = gamePass, InfoType = Enum.InfoType.GamePass })
	end

	if type(accessoryId) == "number" then
		local changed = Signal.new()
		local renderOffset = instance:GetAttribute("RenderOffset")
		local renderAmbient = instance:GetAttribute("RenderAmbient")
		local renderZoomScale = tonumber(instance:GetAttribute("RenderZoomScale")) or 1
		local attributesByAttributeName = {
			ProductId = accessoryId,
			ProductType = productType,
			LegacyIds = legacyIds2,
			GiftProductId = giftProductId,
			AccessoryType = accessoryType,
			Priority = priority,
			Source = instance,
			RenderOffset = 0,
			RenderAmbient = 0,
			RenderZoomScale = 0,
			Changed = 0,
			AssetId = 0,
			GamePassId = 0
		}

		if typeof(renderOffset) ~= "CFrame" then
			renderOffset = CFrame.identity
		end

		attributesByAttributeName.RenderOffset = renderOffset

		if typeof(renderAmbient) ~= "Color3" then
			renderAmbient = Color3.new(1, 1, 1)
		end

		attributesByAttributeName.RenderAmbient = renderAmbient
		attributesByAttributeName.RenderZoomScale = renderZoomScale
		attributesByAttributeName.Changed = changed
		attributesByAttributeName.AssetId = accessoryId
		attributesByAttributeName.GamePassId = gamePass
		maid:Connect(instance.AttributeChanged, function(attributeName: string)
			local attribute = instance:GetAttribute(attributeName)
			local v5 = attributesByAttributeName[attributeName]

			if typeof(v5) == typeof(attribute) then
				if
					typeof(v5) == "EnumItem"
					and typeof(attribute) == "EnumItem"
					and v5.EnumType ~= attribute.EnumType
				then
					attribute = v5
				end

				attributesByAttributeName[attributeName] = attribute
				changed:Fire(attributeName)
			end
		end)
		v3[instance] = attributesByAttributeName
		boomboxConfigAdded:Fire(attributesByAttributeName)
		maid:Add(function()
			v3[instance] = nil
			boomboxConfigRemoved:Fire(attributesByAttributeName)
			changed:DisconnectAll()
		end)
	end
end)

local function getRolloffCurve()
	local firstTagged = Tags.FindFirstTagged("RelicsAudioCurve")
	local minDistance = 12
	local maxDistance = 45
	local curveStep = 4

	if firstTagged then
		minDistance = tonumber(firstTagged:GetAttribute("MinDistance")) or minDistance
		maxDistance = tonumber(firstTagged:GetAttribute("MaxDistance")) or maxDistance
		curveStep = tonumber(firstTagged:GetAttribute("CurveStep")) or curveStep
	end

	local result = {}

	for i = minDistance, maxDistance, math.max(math.abs(maxDistance - minDistance) / 20, curveStep) do
		result[i] = math.pow(i - minDistance - (maxDistance - minDistance), 2) / math.pow(maxDistance - minDistance, 2)
	end

	result[maxDistance] = 0
	return result
end

local function isFreemium(instance)
	local playlists = MusicData.GetPlaylists()

	for _, playlist in playlists do
		if playlist.IsFree and playlist.IsActive then
			return true
		end
	end

	local relicSxyz_MockFreemium = instance and instance:GetAttribute("RELICSxyz_MockFreemium")
	return type(relicSxyz_MockFreemium) == "boolean" and relicSxyz_MockFreemium
end

local v5 = 0
local v6 = Signal.new()

local function createAccessory(assetId: number, accessoryType)
	while v5 >= 4 do
		v6:Wait()
	end

	v5 += 1
	local success, result = pcall(function()
		local humanoidDescription = Instance.new("HumanoidDescription")
		local accessoryDescription = Instance.new("AccessoryDescription")
		accessoryDescription.AccessoryType = accessoryType
		accessoryDescription.AssetId = assetId
		accessoryDescription.IsLayered = false
		accessoryDescription.Parent = humanoidDescription
		return Players:CreateHumanoidModelFromDescriptionAsync(humanoidDescription, Enum.HumanoidRigType.R15)
	end)
	v5 -= 1
	v6:Fire()

	if not success then
		error(result, 0)
	end

	return result:FindFirstChildOfClass("Accessory")
end

local function promiseAccessory(value: number, accessoryType)
	local v7 = accessoryType or Enum.AccessoryType.Back

	if type(value) ~= "number" or value <= 0 then
		return Promise.reject("Invalid accessory.")
	end

	local formatted = `{v7.Name}:{value}`
	local v8 = v4[formatted]

	if v8 then
		return v8
	end

	local v9 = Promise.retryWithDelay(function()
		return Promise.new(function(callback, callback2)
			local accessory = createAccessory(value, v7)

			if not accessory then
				callback2("Invalid accessory.")
				return
			end

			local handle = accessory:FindFirstChild("Handle")

			if handle and handle:IsA("BasePart") then
				handle.AudioCanCollide = false
			end

			callback(accessory)
		end)
	end, 5, 2)
	v4[formatted] = v9
	v9:catch(function()
		if v4[formatted] == v9 then
			v4[formatted] = nil
		end
	end)
	return v9
end

local function promiseBoombox(data) -- 2 equivalent calls inferred from this helper
	return promiseAccessory(data.ProductId or data.AssetId, data.AccessoryType)
end

local function addSongToHistory(p: number, id: string)
	local v7 = PlayerData.Get(p)

	if not v7.IsLoaded or (id == "" or MusicData.IsSongOfEmote(id)) then
		return
	end

	v7:Patch(function(p2)
		local recents = p2.Recents
		local v8 = nil

		for k, recent in recents do
			if not (recent.Type == "SONG" and recent.Id == id) then
				continue
			end

			v8 = k
			break
		end

		if v8 then
			table.remove(recents, v8)
		end

		table.insert(recents, 1, { Type = "SONG", Id = id })

		while #recents > 10 do
			table.remove(recents)
		end

		p2.Recents = recents
	end)
end

local function getVector3Value(parent2, name: string, vector: Vector3) -- 2 equivalent calls inferred from this helper
	local vector3Value = parent2:FindFirstChild(name)

	if vector3Value and vector3Value:IsA("Vector3Value") then
		return vector3Value
	end

	local vector3Value2 = Instance.new("Vector3Value")
	vector3Value2.Name = name
	vector3Value2.Value = vector
	vector3Value2.Parent = parent2
	return vector3Value2
end

local function getOriginalSize(parent2)
	return getVector3Value(parent2, "OriginalSize", parent2.Size) -- inferred equivalent call
end

local function getOriginalPosition(parent2)
	return getVector3Value(parent2, "OriginalPosition", parent2.Position) -- inferred equivalent call
end

local function hotPatchAccessory(instance, instance2)
	local handle = instance:FindFirstChild("Handle")
	local handle2 = instance2:FindFirstChild("Handle")

	if not (handle and handle:IsA("MeshPart") and (handle2 and handle2:IsA("MeshPart"))) then
		return false
	end

	local attachment = handle:FindFirstChildOfClass("Attachment")
	local attachment2 = handle2:FindFirstChildOfClass("Attachment")

	if not (attachment and attachment2) then
		return false
	end

	local size = handle.Size
	local v7 = handle:FindFirstChild("OriginalSize")

	if not (v7 and v7:IsA("Vector3Value")) then
		v7 = Instance.new("Vector3Value")
		v7.Name = "OriginalSize"
		v7.Value = size
		v7.Parent = handle
	end

	local size2 = handle2.Size
	local v8 = handle2:FindFirstChild("OriginalSize")

	if not (v8 and v8:IsA("Vector3Value")) then
		v8 = Instance.new("Vector3Value")
		v8.Name = "OriginalSize"
		v8.Value = size2
		v8.Parent = handle2
	end

	local position = attachment.Position
	local v9 = attachment:FindFirstChild("OriginalPosition")

	if not (v9 and v9:IsA("Vector3Value")) then
		v9 = Instance.new("Vector3Value")
		v9.Name = "OriginalPosition"
		v9.Value = position
		v9.Parent = attachment
	end

	local position2 = attachment2.Position
	local v10 = attachment2:FindFirstChild("OriginalPosition")

	if not (v10 and v10:IsA("Vector3Value")) then
		v10 = Instance.new("Vector3Value")
		v10.Name = "OriginalPosition"
		v10.Value = position2
		v10.Parent = attachment2
	end

	local surfaceAppearance = handle:FindFirstChildOfClass("SurfaceAppearance")
	local surfaceAppearance2 = handle2:FindFirstChildOfClass("SurfaceAppearance")
	local wrapLayer = handle:FindFirstChildOfClass("WrapLayer")
	local wrapLayer2 = handle2:FindFirstChildOfClass("WrapLayer")

	if surfaceAppearance then
		surfaceAppearance:Destroy()
	end

	if wrapLayer then
		wrapLayer:Destroy()
	end

	if surfaceAppearance2 then
		local clone = surfaceAppearance2:Clone()
		clone.Parent = handle
	end

	if wrapLayer2 then
		local clone = wrapLayer2:Clone()
		clone.Parent = handle
	end

	local v11 = handle.Size / v7.Value
	handle.TextureContent = handle2.TextureContent
	handle.Size = v8.Value * v11
	handle:ApplyMesh(handle2)
	attachment.Position = v10.Value * v11
	attachment.Orientation = attachment2.Orientation
	v7.Value = v8.Value
	v9.Value = v10.Value

	if attachment.Name == attachment2.Name then
		return true
	end

	local parent2 = instance.Parent

	if parent2 then
		local weld = handle:FindFirstChildOfClass("Weld")
		local rigidConstraint = handle:FindFirstChildOfClass("RigidConstraint")

		for _, part in parent2:GetChildren() do
			if not part:IsA("BasePart") then
				continue
			end

			local attachment3 = part:FindFirstChild(attachment2.Name)

			if not (attachment3 and attachment3:IsA("Attachment")) then
				continue
			end

			if weld then
				weld.Part1 = part
				weld.C1 = attachment3.CFrame
			end

			if rigidConstraint then
				rigidConstraint.Attachment1 = attachment3
			end
		end
	end

	attachment.Name = attachment2.Name
	return true
end

local function updateSkin(clone, relicSxyz_UGCSkin: string?)
	if relicSxyz_UGCSkin == "Default" then
		relicSxyz_UGCSkin = nil
	end

	local v7 = relicSxyz_UGCSkin and v[relicSxyz_UGCSkin]
	local handle = clone and clone:FindFirstChild("Handle")

	if not (handle and handle:IsA("MeshPart")) then
		return false
	end

	if v7 and v7.Accessory then
		if hotPatchAccessory(clone, v7.Accessory) then
			clone:SetAttribute("HotPatched", true)
			return true
		end
	elseif clone:GetAttribute("HotPatched") then
		local v8 = getBoomboxConfigs()[1]

		if not v8 then
			return true
		end

		promiseAccessory(v8.AssetId, v8.AccessoryType):andThen(function(p)
			if hotPatchAccessory(clone, p) then
				clone:SetAttribute("HotPatched", false)
			end

			if v7 and v7.TextureId then
				local textureID = handle.TextureID

				if not handle:GetAttribute("RELICSxyz_DefaultSkin") then
					handle:SetAttribute("RELICSxyz_DefaultSkin", textureID)
				end

				handle.TextureID = `rbxassetid://{v7.TextureId}`
			end
		end):catch(function(p)
			warn("[RelicsXYZ] Failed to load base boombox accessory:", p)
		end)
		return true
	elseif v7 and v7.TextureId then
		local textureID = handle.TextureID

		if not handle:GetAttribute("RELICSxyz_DefaultSkin") then
			handle:SetAttribute("RELICSxyz_DefaultSkin", textureID)
		end

		handle.TextureID = `rbxassetid://{v7.TextureId}`
		return true
	else
		local relicSxyz_DefaultSkin = handle:GetAttribute("RELICSxyz_DefaultSkin")

		if type(relicSxyz_DefaultSkin) == "string" then
			handle.TextureID = relicSxyz_DefaultSkin
		else
			handle:SetAttribute("RELICSxyz_DefaultSkin", handle.TextureID)
		end

		return true
	end

	return false
end

local function createServerAudio(userId: number)
	local v7 = v2[userId]

	if v7 then
		return v7
	end

	if RunContext.IsClient and not RunContext.IsEdit then
		error("CreateServerAudio should only be called on the server.")
	end

	while true do
		local v8 = ServerAudio.Find(userId)

		if not v8 then
			break
		end

		v8.Bin:Destroy()
	end

	local folder = Instance.new("Folder")
	folder.Name = `ServerAudio{userId}`
	folder:SetAttribute("UserId", userId)
	folder:AddTag("RELICSxyz_ServerAudio")
	folder.Parent = ServerAudio.Bin
	folder.Archivable = false
	local audioPlayer = Instance.new("AudioPlayer")
	audioPlayer.Parent = folder
	local audioAnalyzer = Instance.new("AudioAnalyzer")
	audioAnalyzer.SpectrumEnabled = false
	audioAnalyzer.Name = "Bass"
	audioAnalyzer.Parent = folder
	local audioFilter = Instance.new("AudioFilter")
	audioFilter.FilterType = Enum.AudioFilterType.Lowpass24dB
	audioFilter.Frequency = 100
	audioFilter.Q = 1.2
	audioFilter.Name = "FilterBass"
	audioFilter.Parent = audioAnalyzer
	local audioAnalyzer2 = Instance.new("AudioAnalyzer")
	audioAnalyzer2.SpectrumEnabled = false
	audioAnalyzer2.Name = "Treble"
	audioAnalyzer2.Parent = folder
	local audioFilter2 = Instance.new("AudioFilter")
	audioFilter2.FilterType = Enum.AudioFilterType.Bandpass
	audioFilter2.Frequency = 1100
	audioFilter2.Q = 4
	audioFilter2.Name = "FilterTreble"
	audioFilter2.Parent = audioAnalyzer2
	local audioAnalyzer3 = Instance.new("AudioAnalyzer")
	audioAnalyzer3.SpectrumEnabled = false
	audioAnalyzer3.Name = "Percussion"
	audioAnalyzer3.Parent = folder
	local audioFilter3 = Instance.new("AudioFilter")
	audioFilter3.FilterType = Enum.AudioFilterType.Highpass24dB
	audioFilter3.Frequency = 2130
	audioFilter3.Q = 2.2
	audioFilter3.Name = "FilterPercussion"
	audioFilter3.Parent = audioAnalyzer3
	local audioAnalyzer4 = Instance.new("AudioAnalyzer")
	audioAnalyzer4.SpectrumEnabled = false
	audioAnalyzer4.Name = "Loudness"
	audioAnalyzer4.Parent = folder
	local maid = Trove.new()
	maid:Add(folder)
	createWire(audioPlayer, audioAnalyzer4) -- inferred equivalent call
	createWire(audioPlayer, audioFilter) -- inferred equivalent call
	createWire(audioPlayer, audioFilter2) -- inferred equivalent call
	createWire(audioPlayer, audioFilter3) -- inferred equivalent call
	createWire(audioFilter, audioAnalyzer) -- inferred equivalent call
	createWire(audioFilter2, audioAnalyzer2) -- inferred equivalent call
	createWire(audioFilter3, audioAnalyzer3) -- inferred equivalent call
	maid:Connect(PatchFeed, function(data)
		if data.Owner == userId then
			if data.SongId then
				if MusicData.ShouldSongBeEncrypted(data.SongId) then
					if MusicData.IsSecretRegistered(data.SongId) then
						audioPlayer.Asset = data.SongId
					else
						MusicData.WaitForSecretRegistered(data.SongId, 10):andThen(function()
							audioPlayer.Asset = data.SongId
						end):catch(function(p)
							warn(`[RelicsXYZ.Boombox] ✗ FAILED to wait for secret registration: {data.SongId}`, p)
							audioPlayer.Asset = data.SongId
						end)
					end
				else
					audioPlayer.Asset = data.SongId
				end

				task.spawn(addSongToHistory, userId, data.SongId)
			end

			if data.Volume then
				audioPlayer.Volume = data.Volume
			end

			if data.TimePosition then
				audioPlayer.TimePosition = data.TimePosition
			end

			if data.Playing ~= nil then
				if data.Playing then
					audioPlayer:Play()
				else
					audioPlayer:Stop()
				end
			end
		end
	end)
	v2[userId] = { Audio = audioPlayer, Bin = folder, Maid = maid }
	maid:Add(function()
		v2[userId] = nil
		folder:Destroy()
	end)
	return v2[userId]
end

local function createBoomboxAsyncImpl(instance, humanoid, _: number?)
	local userId = instance.UserId
	local rolloffCurve = getRolloffCurve()
	local v7 = Trove.new()
	local expect = promiseBoombox(getBoomboxConfigs()[1]):expect() -- inferred equivalent call
	local v8 = ServerAudio.Await(userId, 5)
	local clone = expect:Clone()
	local handle = clone.Handle
	local audioEmitter = Instance.new("AudioEmitter")
	audioEmitter.AudioInteractionGroup = "RELICSxyz"
	audioEmitter:SetDistanceAttenuation(rolloffCurve)
	audioEmitter.Name = "Emitter"
	audioEmitter.Parent = handle

	if v8 then
		createWire(v8.Audio, audioEmitter) -- inferred equivalent call
	else
		warn("[RelicsXYZ] Failed to find server audio for userId", userId)
	end

	if humanoid then
		if humanoid:IsA("Humanoid") then
			humanoid:AddAccessory(clone)
		else
			clone.Parent = humanoid
		end
	end

	local function onAuraChanged()
		local relicSxyz_Aura = instance:GetAttribute("RELICSxyz_Aura")
		local v9

		if type(relicSxyz_Aura) == "string" then
			v9 = Auras.FindAura(relicSxyz_Aura)
		end

		local attachment = handle:FindFirstChildOfClass("Attachment")
		local aura = handle:FindFirstChild("Aura")

		if aura then
			aura:Destroy()
		end

		if not (v9 and v9.Effect and v9.Effect:IsA("BasePart")) then
			return
		end

		local clone2 = v9.Effect:Clone()
		local v10 = Auras.BindEffect(clone2)
		local rigidConstraint = Instance.new("RigidConstraint")
		rigidConstraint.Attachment0 = attachment
		rigidConstraint.Attachment1 = v10
		rigidConstraint.Parent = v10
		clone2.Parent = handle
	end

	local function onAuraAdded(p: string)
		if instance:GetAttribute("RELICSxyz_Aura") == p then
			onAuraChanged()
		end
	end

	local function onSkinChanged()
		local relicSxyz_UGCSkin = instance:GetAttribute("RELICSxyz_UGCSkin")

		if
			(type(relicSxyz_UGCSkin) == "string" or type(relicSxyz_UGCSkin) == "nil")
			and not updateSkin(clone, relicSxyz_UGCSkin)
		then
			warn("[RelicsXYZ] Unknown/invalid UGC skin:", relicSxyz_UGCSkin, "for player", instance.Name)
		end
	end

	local function onSkinAdded(p: string)
		if instance:GetAttribute("RELICSxyz_UGCSkin") == p then
			onSkinChanged()
		end
	end

	local function onShowChanged() -- 1 equivalent call inferred from this helper
		local relicSxyz_ShowBoombox = instance:GetAttribute("RELICSxyz_ShowBoombox")

		if type(relicSxyz_ShowBoombox) == "boolean" then
			fn(handle, relicSxyz_ShowBoombox)
		end
	end

	local attributeChangedSignal = instance:GetAttributeChangedSignal("RELICSxyz_Aura")
	v7:Connect(Auras.AuraAdded, onAuraAdded)
	v7:Connect(attributeChangedSignal, onAuraChanged)
	onAuraChanged()
	v7:Connect(instance:GetAttributeChangedSignal("RELICSxyz_UGCSkin"), onSkinChanged)
	v7:Connect(skinAdded, onSkinAdded)
	onSkinChanged()
	v7:Connect(instance:GetAttributeChangedSignal("RELICSxyz_ShowBoombox"), onShowChanged)
	onShowChanged() -- inferred equivalent call
	v7:Connect(clone.Destroying, function()
		v7:Clean()
	end)
	return clone, v7
end

local function createAudioEmitterAsyncImpl(p: number, parent2, p2: number?)
	local v7

	if p2 then
		v7 = ServerAudio.Await(p, p2)
	else
		v7 = ServerAudio.Await(p)
	end

	local audioEmitter = Instance.new("AudioEmitter")
	audioEmitter.AudioInteractionGroup = "RELICSxyz"
	audioEmitter.Name = "Emitter" .. tostring(p)
	audioEmitter:SetDistanceAttenuation((getRolloffCurve()))
	audioEmitter.Parent = parent2

	if not v7 then
		warn("[RelicsXYZ] Failed to find server audio for userId", p)
		return audioEmitter
	end

	createWire(v7.Audio, audioEmitter) -- inferred equivalent call
	return audioEmitter
end

local function getBoomboxOwnershipChangedSignal(p)
	local boomboxConfigs = getBoomboxConfigs()
	local v7 = Signal.new()

	for _, boomboxConfig in boomboxConfigs do
		local v8 = Ownership.Get(boomboxConfig)

		for _, v9 in ipairs(v8) do
			Marketplace.GetOwnershipChangedSignal(p, v9.Id, v9.InfoType):Connect(function()
				v7:Fire()
			end)
		end
	end

	return v7
end

local function promiseBoomboxOwnership(p) -- 2 equivalent calls inferred from this helper
	return Promise.new(function(callback, callback2)
		if Backend.IsDemo() then
			callback(true)
			return
		end

		local boomboxConfigs = getBoomboxConfigs()
		local v7 = {}

		for _, boomboxConfig in ipairs(boomboxConfigs) do
			for _, v8 in Ownership.Get(boomboxConfig) do
				table.insert(v7, (Marketplace.GetOwnership(p, v8.Id, v8.InfoType)))
			end
		end

		local v8 = false

		if not Promise.allSettled(v7):await() then
			callback2("Failed to check ownership.")
			return
		end

		for _, v9 in v7 do
			local v10, v11 = v9:await()

			if not (v10 and v11) then
				continue
			end

			v8 = true
			break
		end

		callback(v8)
	end)
end

local function playerOwnsBoomboxAsync(p)
	local v7, v8 = promiseBoomboxOwnership(p):await() -- inferred equivalent call
	return v7 and v8
end

local function validateSkinOwnership(p, skin: string?)
	if not (skin and v[skin]) then
		return Promise.reject("Invalid skin name.")
	end

	if skin == "Default" then
		return Promise.resolve(true)
	end

	local v7 = PlayerData.Read(p.UserId)

	if v7 and v7.Unlocks and v7.Unlocks.Skins and v7.Unlocks.Skins[skin] then
		return Promise.resolve(true)
	end

	local v8 = v[skin]
	local v9 = {}
	local v10 = {}

	local function addOwnershipCheck(id: number?, infoType)
		if type(id) ~= "number" or id <= 0 then
			return
		end

		local infoType2 = infoType or Enum.InfoType.Asset
		local key = Ownership.KeyOf(id, infoType2)

		if v10[key] then
			return
		end

		v10[key] = true
		table.insert(v9, { Id = id, InfoType = infoType2 })
	end

	for _, v11 in Ownership.Get(v8) do
		addOwnershipCheck(v11.Id, v11.InfoType)
	end

	return Marketplace.BulkResolveOwnership(p, v9):andThen(function(list)
		local v11 = false

		for _, v12 in ipairs(list) do
			if not v12 then
				continue
			end

			v11 = true
			break
		end

		return Promise.resolve(v11)
	end)
end

local function equipSkinImpl(p, skin: string?)
	local v7 = PlayerData.Get(p.UserId)

	if not v7 then
		return Promise.reject("Player data not found.")
	end

	if skin == "Default" then
		skin = nil
	end

	local firstTagged = Tags.FindFirstTagged("RelicsFeatures")

	if firstTagged and not firstTagged:GetAttribute("Skins") and skin ~= nil then
		return Promise.reject("Skins feature disabled")
	end

	if (skin and v[skin]) == nil then
		return v7:Patch(function(p2)
			p2.UGCSkin.Skin = nil
		end):andThen(function()
			Recents.PushRecentSkin("Default", p.UserId)
		end)
	end

	return validateSkinOwnership(p, skin):andThen(function(p2)
		if p2 then
			return v7:Patch(function(p3)
				p3.UGCSkin.Skin = skin
			end):andThen(function()
				if skin then
					Recents.PushRecentSkin(skin, p.UserId)
				end
			end)
		end

		return Promise.reject("Player does not own the skin.")
	end)
end

local function equipSkin(p: string?, userId: number?)
	if not (RunContext.IsServer or RunContext.IsEdit) then
		event:Client():Fire(p)
		return
	end

	if RunContext.IsEdit then
		local StudioService = game:GetService("StudioService")
		userId = StudioService:GetUserId()
	end

	local playerByUserId = userId and Players:GetPlayerByUserId(userId)
	assert(playerByUserId, "Expected provided player to be in the server")
	equipSkinImpl(playerByUserId, p):catch(function(p2)
		warn("[RelicsXYZ] Failed to equip skin for player", playerByUserId.Name, ":", p2, debug.traceback())
		return false
	end)
end

local function temporarilyEnableMusicPlayer(p, p2: string)
	assert(RunContext.IsServer or RunContext.IsEdit, "Should only be called on the server.")
	Mutex.AddLock(p, "RELICSxyz_TemporaryBoombox", p2)
end

local function clearTemporaryMusicPlayer(p, p2: string)
	assert(RunContext.IsServer or RunContext.IsEdit, "Should only be called on the server.")
	Mutex.RemoveLock(p, "RELICSxyz_TemporaryBoombox", p2)
end

local function hasTemporaryPermission(p, p2: string?)
	return Mutex.HasLock(p, "RELICSxyz_TemporaryBoombox", p2)
end

Tags.BindWithMaid("RelicsUGCSkin", function(parent2, maid)
	local itemId = parent2:GetAttribute("ItemId")
	local itemType = parent2:GetAttribute("ItemType")
	local legacyIds = parent2:GetAttribute("LegacyIds") or parent2:GetAttribute("LegacyId")
	local textureId = parent2:GetAttribute("TextureId")
	local displayName = parent2:GetAttribute("DisplayName")
	local limitedInfo = parent2:GetAttribute("LimitedInfo")
	local accessoryId = parent2:GetAttribute("AccessoryId")
	local renderOffset = parent2:GetAttribute("RenderOffset")
	local accessoryType = parent2:GetAttribute("AccessoryType")
	local accessory = parent2:FindFirstChildOfClass("Accessory")
	local renderZoomScale = parent2:GetAttribute("RenderZoomScale")
	local gamePassId = parent2:GetAttribute("GamePassId")

	if accessoryId == nil and itemType == Enum.InfoType.Asset then
		if typeof(accessoryType) ~= "EnumItem" or not accessoryType:IsA("AccessoryType") then
			accessoryType = Enum.AccessoryType.Back
		end

		accessoryId = itemId
	end

	if type(itemId) ~= "number" then
		warn("[RelicsXYZ] Invalid skin item ID.", parent2)
		return
	end

	if legacyIds and type(legacyIds) ~= "number" and type(legacyIds) ~= "string" then
		warn("[RelicsXYZ] Invalid skin legacy IDs (expected number or string).", parent2)
		return
	end

	if type(displayName) ~= "string" then
		displayName = nil
	end

	if type(limitedInfo) ~= "string" then
		limitedInfo = nil
	end

	if not limitedInfo and itemId ~= 0 then
		return
	end

	local legacyIds2

	if legacyIds then
		legacyIds2 = Migration.ParseLegacyIds(legacyIds)
	end

	if type(accessoryId) ~= "number" then
		accessoryId = nil
	end

	if typeof(itemType) ~= "EnumItem" or not itemType:IsA("InfoType") then
		itemType = Enum.InfoType.Asset
	end

	if accessoryId and accessoryId > 0 and accessoryId ~= itemId then
		if itemId and itemId > 0 then
			legacyIds2 = legacyIds2 or {}
			local v7 = false

			for _, v8 in legacyIds2 do
				if not (v8.Id == itemId and v8.InfoType == itemType) then
					continue
				end

				v7 = true
				break
			end

			if not v7 then
				table.insert(legacyIds2, { Id = itemId, InfoType = itemType })
			end
		end

		itemType = Enum.InfoType.Asset
		itemId = accessoryId
	end

	if type(gamePassId) ~= "number" or not (gamePassId > 0) then
		gamePassId = nil
	end

	if gamePassId then
		legacyIds2 = legacyIds2 or {}
		local v7 = false

		for _, v8 in legacyIds2 do
			if not (v8.Id == gamePassId and v8.InfoType == Enum.InfoType.GamePass) then
				continue
			end

			v7 = true
			break
		end

		if not v7 then
			table.insert(legacyIds2, { Id = gamePassId, InfoType = Enum.InfoType.GamePass })
		end
	end

	if legacyIds2 and #legacyIds2 > 0 then
		local v7 = {}

		for _, v8 in legacyIds2 do
			table.insert(v7, `{v8.Id}:{v8.InfoType.Name}`)
		end

		parent2:SetAttribute("LegacyIds", table.concat(v7, ","))
	end

	if typeof(accessoryType) ~= "EnumItem" or not accessoryType:IsA("AccessoryType") then
		if type(accessoryType) == "string" then
			accessoryType = Enum.AccessoryType:FromName(accessoryType) or Enum.AccessoryType.Back
		else
			accessoryType = Enum.AccessoryType.Back
		end
	end

	if type(textureId) ~= "number" then
		textureId = nil
	end

	if typeof(renderOffset) ~= "CFrame" then
		renderOffset = nil
	end

	if type(renderZoomScale) ~= "number" or not (renderZoomScale > 0) then
		renderZoomScale = nil
	end

	local changed = Signal.new()
	local name = parent2.Name
	local attributesByAttributeName = {
		ProductId = itemId,
		ProductType = itemType,
		TextureId = textureId,
		DisplayName = displayName,
		LimitedInfo = limitedInfo,
		AccessoryType = accessoryType,
		RenderZoomScale = renderZoomScale,
		RenderOffset = renderOffset,
		AccessoryId = accessoryId,
		Accessory = accessory,
		LegacyIds = legacyIds2,
		Changed = changed
	}

	local function updateAccessory()
		if
			attributesByAttributeName.AccessoryId
			and attributesByAttributeName.AccessoryId > 0
			and attributesByAttributeName.AccessoryType
			and (RunContext.IsServer or RunContext.IsEdit)
		then
			promiseAccessory(attributesByAttributeName.AccessoryId, attributesByAttributeName.AccessoryType):andThen(function(accessory2)
				if not accessory2 then
					return
				end

				local accessory3 = parent2:FindFirstChildOfClass("Accessory")

				if accessory3 then
					accessory3:Destroy()
				end

				local clone = accessory2:Clone()
				clone.Name = "Accessory"
				clone.Parent = parent2
				attributesByAttributeName.Accessory = accessory2
				changed:Fire("Accessory")
			end):catch(function(p)
				warn("[RelicsXYZ] Failed to load accessory for skin", name, ":", p)
			end)
		end
	end

	maid:Connect(parent2.AttributeChanged, function(attributeName: string)
		local attribute = parent2:GetAttribute(attributeName)
		local v7 = attributesByAttributeName[attributeName]

		if typeof(v7) == typeof(attribute) then
			if typeof(v7) == "EnumItem" and typeof(attribute) == "EnumItem" and v7.EnumType ~= attribute.EnumType then
				attribute = v7
			end

			attributesByAttributeName[attributeName] = attribute
			changed:Fire(attributeName)

			if attributeName == "AccessoryId" or attributeName == "AccessoryType" then
				updateAccessory()
			end
		end
	end)
	maid:Connect(parent2.ChildAdded, function(accessory2)
		if accessory2:IsA("Accessory") then
			attributesByAttributeName.Accessory = accessory2
			changed:Fire("Accessory")
		end
	end)
	maid:Add(function()
		v[name] = nil
		skinRemoved:Fire(name, attributesByAttributeName)
		changed:DisconnectAll()
	end)
	updateAccessory()
	v[name] = attributesByAttributeName
	skinAdded:Fire(name, attributesByAttributeName)
end)

if RunContext.IsServer or RunContext.IsEdit then
	local server = event:Server()

	if not script:FindFirstChild("Default") then
		local configuration = Instance.new("Configuration")
		configuration.Name = "Default"
		configuration.Archivable = false
		configuration:SetAttribute("ItemId", 0)
		configuration:SetAttribute("TextureId", 0)
		configuration:SetAttribute("DisplayName", "Default Skin")
		configuration:SetAttribute("ItemType", Enum.InfoType.Asset)
		configuration.Parent = script
		configuration:AddTag("RelicsUGCSkin")
	end

	PatchFeed:Connect(function(p)
		local songId = p.SongId
		local owner = p.Owner
		local playerByUserId = songId and owner and Players:GetPlayerByUserId(owner)

		if playerByUserId then
			local relicSxyz_EmoteAnimation = playerByUserId:GetAttribute("RELICSxyz_EmoteAnimation")
			local emote = Emotes.GetEmoteBySongId(songId)

			if emote then
				local character = playerByUserId and playerByUserId.Character
				local animate = character and character:FindFirstChild("Animate")
				local playEmote = animate and animate:FindFirstChild("PlayEmote")

				if playEmote and playEmote:IsA("BindableFunction") then
					playEmote:Invoke(emote.Animation)
					return
				end
			end

			local v7

			if type(relicSxyz_EmoteAnimation) == "number" or type(relicSxyz_EmoteAnimation) == "string" then
				v7 = Emotes.GetEmoteByAnimationId(relicSxyz_EmoteAnimation)
			end

			if v7 then
				local character = playerByUserId and playerByUserId.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				local rootPart = humanoid and humanoid.RootPart

				if rootPart then
					rootPart:ApplyImpulse(createVector(0, 1, 0))
				end
			end
		end
	end)
	server:On(function(instance, p: string?)
		equipSkinImpl(instance, p):andThen(function()
			local v7 = PlayerData.Read(instance.UserId)

			if v7 then
				local firstTagged = Tags.FindFirstTagged("RelicsFeatures")
				local v8 = not firstTagged or (firstTagged:GetAttribute("Skins") and true or false)
				local skin = v7.UGCSkin.Skin
				instance:SetAttribute("RELICSxyz_UGCSkin", v8 and skin or nil)
			end
		end):catch(function(p2)
			warn("[RelicsXYZ] Failed to equip skin for player", instance.Name, ":", p2, debug.traceback())
		end)
	end)
	assert(
		RunContext.IsServer or RunContext.IsEdit,
		"Boombox.SetBoomboxVisibilityHandler should only be called on the server."
	)

	fn = function(p, p2)
		p.Transparency = p2 and 0 or 1
	end

	Tags.BindWithMaid("RelicsTrialMount", function(attachment, object)
		if not attachment:IsA("Attachment") or attachment:GetAttribute("NoBoombox") then
			return
		end

		local boomboxId = tonumber(attachment:GetAttribute("BoomboxId"))
		local boomboxConfigs = getBoomboxConfigs()
		local boomboxConfig = boomboxConfigs[1]

		if boomboxId then
			for _, boomboxConfig2 in boomboxConfigs do
				if boomboxConfig2.AssetId ~= boomboxId then
					continue
				end

				boomboxConfig = boomboxConfig2
				break
			end
		end

		local v7 = boomboxConfig and promiseBoombox(boomboxConfig) -- inferred equivalent call

		if v7 then
			v7:andThen(function(object2)
				local scale = tonumber(attachment:GetAttribute("Scale")) or 1
				local v8 = object2:QueryDescendants("MeshPart")[1]

				if v8 then
					local clone = v8:Clone()
					clone.Size = clone.MeshSize * scale

					for _, child in attachment:GetChildren() do
						if child:IsA("RigidConstraint") or child:IsA("BasePart") then
							child:Destroy()
						end
					end

					local attachment2 = Instance.new("Attachment")
					attachment2.Parent = clone
					local rigidConstraint = Instance.new("RigidConstraint")
					rigidConstraint.Attachment0 = attachment
					rigidConstraint.Attachment1 = attachment2
					rigidConstraint.Parent = clone
					clone.Parent = attachment
					attachment.Position = Vector3.new(0, 0.5 + clone.Size.Y / 2, 0)
					object:Add(clone)
				end
			end):catch(function(p)
				warn("[RelicsXYZ] Failed to load boombox for trial mount:", p)
			end)
		end
	end)
	local v7 = {}

	local function onPlayerAdded(instance)
		local userId = instance.UserId
		createServerAudio(userId)
		PlayerData.Load(userId):andThen(function()
			if not instance:IsDescendantOf(game) then
				return
			end

			local v8 = PlayerData.Get(userId)

			local function updateSkin2(skin: string?) -- 1 equivalent call inferred from this helper
				local firstTagged = Tags.FindFirstTagged("RelicsFeatures")
				instance:SetAttribute(
					"RELICSxyz_UGCSkin",
					(not firstTagged or (firstTagged:GetAttribute("Skins") and true or false)) and skin or nil
				)
			end

			local function updateBoombox() -- 1 equivalent call inferred from this helper
				instance:SetAttribute("RELICSxyz_ShowBoombox", (Settings.GetBool("BoomboxIdol", userId)))
			end

			v8:Connect("UGCSkin/Skin", updateSkin2)
			v8:Connect("Settings/BoomboxIdol", updateBoombox)
			updateSkin2(v8.CurrentData.UGCSkin.Skin) -- inferred equivalent call
			updateBoombox() -- inferred equivalent call
		end)
		promiseBoomboxOwnership(instance):andThen(function(p) -- inferred equivalent call
			if not instance:IsDescendantOf(game) then
				return
			end

			if p then
				instance:SetAttribute("RELICSxyz_OwnsBoombox", true)
				return
			end

			local boomboxConfigs = getBoomboxConfigs()
			local maid = Trove.new()
			maid:Add(function()
				v7[userId] = nil
			end)

			for _, boomboxConfig in boomboxConfigs do
				for _, v8 in Ownership.Get(boomboxConfig) do
					maid:Connect(Marketplace.GetOwnershipChangedSignal(instance, v8.Id, v8.InfoType), function()
						maid:Clean()
						instance:SetAttribute("RELICSxyz_OwnsBoombox", true)
					end)
				end
			end

			v7[userId] = maid
		end):catch(function(p)
			warn("[RelicsXYZ] Failed to determine boombox ownership for", instance.Name, ":", p)
		end)
	end

	local function onPlayerRemoving(p)
		local userId = p.UserId
		local v8 = v2[userId]
		local maid = v8 and v8.Maid

		if maid then
			maid:Clean()
		end

		local v9 = v7[userId]

		if v9 then
			v9:Clean()
			v7[userId] = nil
		end
	end

	for _, v8 in Players:GetPlayers() do
		task.defer(onPlayerAdded, v8)
	end

	local firstTagged = Tags.FindFirstTagged("RelicsFeatures")

	if firstTagged then
		local function updateFeatures()
			if firstTagged:GetAttribute("Skins") then
				return
			end

			for _, v8 in Players:GetPlayers() do
				local v9 = v8
				PlayerData.Load(v8.UserId):andThen(function(object)
					if object.CurrentData.UGCSkin.Skin ~= nil then
						object:Patch(function(p)
							p.UGCSkin.Skin = nil
						end)
					end

					v9:SetAttribute("RELICSxyz_UGCSkin", nil)
				end)
			end
		end

		firstTagged:GetAttributeChangedSignal("Skins"):Connect(updateFeatures)
	end

	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	Tags.BindWithMaid(GamePasses.ContentTag, function(instance, object)
		local gamePass = GamePasses.FindGamePassFromContent(instance)

		if not gamePass or gamePass.RelicsAssetType ~= "SKIN" then
			return
		end

		local v8

		if instance:IsA("Configuration") then
			instance:SetAttribute("LimitedInfo", gamePass.Id)
			v8 = instance
		else
			v8 = Instance.new("Configuration")

			if instance:IsA("IntValue") then
				v8:SetAttribute("TextureId", instance.Value)
			elseif instance:IsA("StringValue") then
				local v9 = tonumber(instance.Value:match("%d+$"))

				if v9 then
					v8:SetAttribute("TextureId", v9)
				end
			elseif instance:IsA("Decal") then
				local v9 = tonumber(instance.Texture:match("%d+$"))

				if v9 then
					v8:SetAttribute("TextureId", v9)
				end
			end
		end

		v8.Name = gamePass.Name
		v8:SetAttribute("ItemId", gamePass.ProductId)
		v8:SetAttribute("ItemType", gamePass.ProductType)
		v8:SetAttribute("LimitedInfo", gamePass.Id)

		if gamePass.LegacyIds and #gamePass.LegacyIds > 0 then
			local v9 = {}

			for _, legacyId in gamePass.LegacyIds do
				table.insert(v9, `{legacyId.Id}:{legacyId.InfoType.Name}`)
			end

			v8:SetAttribute("LegacyIds", table.concat(v9, ","))
		else
			v8:SetAttribute("LegacyIds", nil)
		end

		object:Add(v8)
		v8:AddTag("RelicsUGCSkin")
		v8.Parent = instance.Parent
	end)
end

return table.freeze({
	GetSkins = getSkins,
	EquipSkin = equipSkin,
	UpdateSkin = updateSkin,
	SkinAdded = skinAdded,
	SkinRemoved = skinRemoved,
	IsFreemium = isFreemium,
	PromiseBoombox = promiseBoombox,
	SendAudioPatch = SendAudioPatch,
	AudioPatchFeed = PatchFeed,
	FindServerAudio = ServerAudio.Find,
	HotPatchAccessory = hotPatchAccessory,
	WaitForServerAudio = ServerAudio.Await,
	ValidateSkinOwnership = validateSkinOwnership,
	TemporarilyEnableMusicPlayer = temporarilyEnableMusicPlayer,
	ClearTemporaryMusicPlayer = clearTemporaryMusicPlayer,
	HasTemporaryPermission = hasTemporaryPermission,
	GetBoomboxConfigs = getBoomboxConfigs,
	BoomboxConfigAdded = boomboxConfigAdded,
	BoomboxConfigRemoved = boomboxConfigRemoved,
	CreateBoomboxAsync = createBoomboxAsyncImpl,
	CreateAudioEmitterAsync = createAudioEmitterAsyncImpl,
	SetBoomboxVisibilityHandler = setBoomboxVisibilityHandler,
	PlayerOwnsBoomboxAsync = playerOwnsBoomboxAsync,
	PromiseBoomboxOwnership = promiseBoomboxOwnership,
	GetBoomboxOwnershipChangedSignal = getBoomboxOwnershipChangedSignal
})