local parent = script.Parent
local parent2 = parent.Parent
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer
local hooks = parent.Hooks
local Shared = parent2.Shared
local components = parent.Components
local Util = require(parent.Util)
local ReactRoblox = require(Shared.ReactRoblox)
local Marketplace = require(Shared.Marketplace)
local MusicData = require(Shared.MusicData)
local Boombox = require(Shared.Boombox)
local Recents = require(Shared.Recents)
local Signal = require(Shared.Signal)
local React = require(Shared.React)
local Tags = require(Shared.Tags)
local Enums = require(parent.Enums)
local UserStatus = Enums.UserStatus
local useClock = require(hooks.useClock)
local useSignal = require(hooks.useSignal)
local useStatus = require(hooks.useStatus)
local useTagged = require(hooks.useTagged)
local useChanged = require(hooks.useChanged)
local useRestore = require(hooks.useRestore)
local useSettings = require(hooks.useSettings)
local useFeatures = require(hooks.useFeatures)
local useTabOrder = require(hooks.useTabOrder)
local usePlaylists = require(hooks.usePlaylists)
require(hooks.useFormFactor)
local useBoomboxData = require(hooks.useBoomboxData)
local Auras = require(Shared.Auras)
local RunContext = require(Shared.RunContext)
local GameInfo = require(components.GameInfo)

local function createPorts()
	return {
		SetSong = Signal.new(),
		SetQueue = Signal.new(),
		SetVolume = Signal.new(),
		SetWidget = Signal.new(),
		SetLooped = Signal.new(),
		SetPlaying = Signal.new(),
		SetPosition = Signal.new(),
		SetShuffled = Signal.new(),
		SetSongList = Signal.new(),
		SetWindowTab = Signal.new(),
		SetVolumeMod = Signal.new(),
		SetJumpToTime = Signal.new(),
		SetWindowState = Signal.new(),
		SetEquipWheelOpen = Signal.new(),
		SongChanged = Signal.new(),
		QueueChanged = Signal.new(),
		VolumeChanged = Signal.new(),
		LoopedChanged = Signal.new(),
		PlayingChanged = Signal.new(),
		SongListChanged = Signal.new(),
		ShuffledChanged = Signal.new(),
		WindowTabChanged = Signal.new(),
		HasBoomboxChanged = Signal.new(),
		WindowStateChanged = Signal.new(),
		EquipWheelOpenChanged = Signal.new(),
		ActiveState = {},
		PendingState = {}
	}
end

local function getGlobalBoombox() -- 1 equivalent call inferred from this helper
	local userId = Util.GetUserId()
	return Boombox.FindServerAudio(userId)
end

local function listsEqual(list, list2)
	if #list ~= #list2 then
		return false
	end

	for i = 1, #list do
		if list[i] ~= list2[i] then
			return false
		end
	end

	return true
end

local context = React.createContext({})

local function isPlaylistLocked(data, flag: boolean)
	if not data.IsPublic and data.Name:upper() ~= "FAVORITES" and not flag and not data.IsFree then
		return true
	end

	for _, song in data.Songs do
		if MusicData.GetRequiresOwnership(song) and MusicData.IsSongLockedByBadge(song.Id) then
			if MusicData.UserHasUnlocked(song, Util.GetUserId()) then
				return false
			end
		else
			return false
		end
	end

	return true
end

return table.freeze({
	Driver = function(p)
		local ports = p.Ports or createPorts()
		local boombox = useBoomboxData()
		local v = usePlaylists()
		local features = useFeatures()
		local status = useStatus()
		local v2 = status == Enums.UserStatus.BoomboxPurchased
		local v3 = useSettings()
		local proximityAudio = v3.ProximityAudio
		local globalMute = v3.GlobalMute
		local localMute = v3.LocalMute

		if RunContext.IsEdit then
			proximityAudio = false
		end

		if proximityAudio and status ~= UserStatus.Freemium and status ~= UserStatus.BoomboxPurchased then
			proximityAudio = false
		end

		local useState = React.useState
		local v4

		if ports.Playing == nil then
			v4 = features.AutoPlay
		else
			v4 = ports.Playing
		end

		local state, setState = useState(v4)
		useSignal(ports.SetPlaying, setState)
		ports.Playing = state
		React.useEffect(function()
			if features.AutoPlay then
				ports.SetPlaying:Fire(true)
			end
		end, { features.AutoPlay })
		local state2, setState2 = React.useState(nil)
		useSignal(ports.SetJumpToTime, setState2)
		local v5, setVolume = useRestore("Volume", ports.Volume == nil and 1 or ports.Volume, ports.VolumeChanged)
		useSignal(ports.SetVolume, setVolume)
		ports.Volume = v5
		local v6

		if ports.Looped == nil then
			v6 = false
		else
			v6 = ports.Looped
		end

		local looped, setLooped = useRestore("Looped", v6, ports.LoopedChanged)
		useSignal(ports.SetLooped, setLooped)
		ports.Looped = looped
		local v7

		if ports.Shuffled == nil then
			v7 = false
		else
			v7 = ports.Shuffled
		end

		local v8, setShuffled = useRestore("Shuffled", v7, ports.ShuffledChanged)
		useSignal(ports.SetShuffled, setShuffled)
		ports.Shuffled = v8
		local state3, setState3 = React.useState(nil)
		useSignal(ports.SetWidget, setState3)
		local windowTab, setWindowTab = useRestore(
			"WindowTab",
			ports.WindowTab or Enums.WindowTab.Collect,
			ports.WindowTabChanged
		)
		useSignal(ports.SetWindowTab, setWindowTab)
		ports.WindowTab = windowTab
		local songList, setSongList = useChanged(ports.SongList or {}, ports.SongListChanged)
		useSignal(ports.SetSongList, setSongList)
		ports.SongList = songList
		local v9, v10 = useChanged(ports.Queue or {}, ports.QueueChanged)
		local song2, setSong = useRestore("Song", ports.Song, ports.SongChanged)
		local setQueue = React.useCallback(function(list)
			if #list == 0 and #songList > 0 then
				return
			end

			local v11 = v9
			local v12

			if #v11 == #list then
				local flag = true

				for i = 1, #v11 do
					if v11[i] == list[i] then
						continue
					end

					v12 = false
					flag = false
					break
				end

				if flag then
					v12 = true
				end
			else
				v12 = false
			end

			if not v12 then
				v10(list)
			end
		end, { v9, songList })
		local state4, setState4 = React.useState({})
		local addSongOverride = React.useCallback(function(p2: string, data)
			setState4(function(p3)
				local v11 = p3[p2]

				if
					v11
					and v11.Priority == data.Priority
					and v11.Song == data.Song
					and v11.SampleMode == data.SampleMode
					and v11.SuppressRemote == data.SuppressRemote
					and v11.Title == data.Title
					and v11.Artist == data.Artist
				then
					return p3
				end

				local clone = table.clone(p3)
				clone[p2] = {
					Song = data.Song,
					Priority = data.Priority,
					SampleMode = data.SampleMode,
					SuppressRemote = data.SuppressRemote,
					Title = data.Title,
					Artist = data.Artist
				}
				return clone
			end)
		end, {})
		local removeSongOverride = React.useCallback(function(p2: string)
			setState4(function(p3)
				local clone = table.clone(p3)

				if not clone[p2] then
					return p3
				end

				clone[p2] = nil
				return clone
			end)
		end, {})
		useSignal(ports.SetQueue, setQueue, { songList })
		useSignal(ports.SetSong, setSong)
		local queue = React.useMemo(function()
			if not song2 or #v9 <= 1 then
				return v9
			end

			local index = table.find(v9, song2)

			if not index then
				return v9
			end

			local result = {}

			for i = index, #v9 do
				table.insert(result, v9[i])
			end

			for i = 1, index - 1 do
				table.insert(result, v9[i])
			end

			return result
		end, { v9, song2 })
		ports.Queue = queue
		ports.Song = song2
		local v11 = useTabOrder()
		local libraryTab, setLibraryTab = useRestore("LibraryTab", "PLAYLISTS")
		local libraryCanvasX, setLibraryCanvasX = useRestore("LibraryCanvasX", 0)
		local customizeTab, setCustomizeTab = useRestore("CustomizeTab", v11[1]:upper())
		local state5, setState5 = React.useState(nil)
		local state6, setState6 = React.useState(false)
		local state7, setState7 = React.useState(false)
		React.useEffect(function()
			setCustomizeTab(v11[1]:upper())
		end, { v11 })
		local ref = React.useRef({})
		local ref2 = React.useRef(proximityAudio)
		ref2.current = proximityAudio
		local ref3 = React.useRef(globalMute)
		ref3.current = globalMute
		local ref4 = React.useRef(localMute)
		ref4.current = localMute
		local ref5 = React.useRef(v5)
		ref5.current = v5
		local useRef = React.useRef(state)
		useRef.current = state
		local ref6 = React.useRef(false)
		local ref7 = React.useRef(false)
		local priority = -1e999
		local flag = false
		local v12 = nil

		for _, v13 in state4 do
			if priority < v13.Priority then
				priority = v13.Priority
				v12 = v13
			end

			if v13.SuppressRemote then
				flag = true
			end
		end

		local ref8 = React.useRef(state7)
		ref6.current = flag
		ref7.current = v12 ~= nil and not flag

		if flag then
			ref2.current = false
			proximityAudio = false
		end

		if v12 and v12.SampleMode then
			ref8.current = true
		else
			ref8.current = state7
		end

		local ref9 = React.useRef(nil)
		local ref10 = React.useRef(nil)
		local ref11 = React.useRef(nil)
		local ref12 = React.useRef(nil)
		local ref13 = React.useRef(nil)
		local ref14 = React.useRef(nil)
		local ref15 = React.useRef(nil)
		local ref16 = React.useRef(nil)
		local ref17 = React.useRef(nil)
		local v13 = React.useCallback(function()
			local current = ref10.current
			local current2 = ref9.current

			if not current then
				return
			end

			local current3 = tonumber(ref5.current) or 1
			local v13 = (ref4.current or ref2.current and not ref3.current) and 0 or current3
			local volume = 1

			for _, v14 in pairs(ref.current) do
				volume *= tonumber(v14) or 1
			end

			current.Volume = v13 * volume

			if current2 then
				if ref7.current and not ref2.current then
					current2.Volume = 0
				else
					current2.Volume = volume
				end
			end
		end, {})
		React.useEffect(function()
			local volumeMods = ports.VolumeMods
			local current = ref.current

			if volumeMods and current then
				for k, volumeMod in pairs(volumeMods) do
					current[k] = volumeMod
				end

				v13()
			end
		end, {})
		useSignal(ports.SetVolumeMod, function(p2, p3)
			ref.current[p2] = p3
			v13()
		end, {})
		React.useEffect(function()
			v13()
		end, { state4, proximityAudio })
		useSignal(Boombox.AudioPatchFeed, function(data)
			if data and data.SongId ~= nil then
				setSong(data.SongId)
			end

			if data and data.TimePosition ~= nil then
				setState2(data.TimePosition)
			end

			if data and data.Volume ~= nil then
				setVolume(data.Volume)
			end

			if data and data.Playing ~= nil then
				setState(data.Playing and true or false)
			end
		end, {})
		local ref18 = React.useRef(nil)
		local ref19 = React.useRef(nil)
		local ref20 = React.useRef(nil)
		local ref21 = React.useRef(nil)
		local ref22 = React.useRef(nil)
		local ref23 = React.useRef(nil)
		local ref24 = React.useRef(getGlobalBoombox())
		local ref25 = React.useRef(nil)
		local ref26 = React.useRef({})
		local ref27 = React.useRef(v8)
		local v14 = useTagged("RelicsEmoteAudio")
		local ref28 = React.useRef(0)
		React.useEffect(function()
			if #songList == 0 then
				ref26.current = {}
				ref27.current = v8
			else
				local current = ref26.current
				local v15 = songList
				local v16

				if #current == #v15 then
					local flag2 = true

					for i = 1, #current do
						if current[i] == v15[i] then
							continue
						end

						v16 = false
						flag2 = false
						break
					end

					if flag2 then
						v16 = true
					end
				else
					v16 = false
				end

				local v17 = ref27.current ~= v8

				if v16 and not v17 then
					return
				end

				ref26.current = table.clone(songList)
				ref27.current = v8

				if not v8 then
					setQueue(table.clone(songList))
					return
				end

				local v18 = {}
				local v19 = {}

				for i = 1, #songList do
					table.insert(v18, i)
				end

				while #v18 > 0 do
					local v20 = math.random(1, #v18)
					local v21 = v18[v20]
					table.insert(v19, songList[v21])
					table.remove(v18, v20)
				end

				setQueue(v19)
			end
		end, { songList, v8 })
		useClock(5, function()
			local current = ref14.current

			if not current then
				return
			end

			local v15 = 0

			for _, audioEmitter in v14 do
				if not audioEmitter:IsA("AudioEmitter") then
					continue
				end

				local v16 = audioEmitter:GetAudibilityFor(current) * 4

				if v15 < v16 then
					v15 = v16
				end
			end

			local current2 = math.round(v15 * 40) / 40

			if ref28.current ~= current2 then
				ref.current.__relicsEmoteVolume = math.clamp(1 - current2, 0, 1)
				ref28.current = current2
				v13()
			end
		end, { v14 })
		local v15 = React.useCallback(function()
			if song2 then
				return table.find(v9, song2)
			end

			return nil
		end, { v9, song2 })
		local goBack = React.useCallback(function()
			local current = ref11.current

			if #v9 == 0 then
				if current then
					current.TimePosition = 0
					Boombox.SendAudioPatch({ TimePosition = 0 })
				end
			else
				if not song2 then
					return
				end

				if current and current.TimePosition > 5 then
					current.TimePosition = 0
					Boombox.SendAudioPatch({ TimePosition = 0 })
				else
					local v16 = v15() or 1
					local v17

					if v16 <= 1 then
						v17 = #v9
					else
						v17 = #v9 < v16 and 1 or v16 - 1
					end

					setSong(v9[v17])
				end
			end
		end, { v9, song2 })
		local v16 = React.useCallback(function()
			ref25.current = ref11.current and ref11.current.Asset or song2

			if #v9 == 0 then
				local current = ref11.current

				if current then
					current.TimePosition = 0
					Boombox.SendAudioPatch({ TimePosition = 0 })
				end
			else
				local v16 = v15() or 0
				local v17

				if #v9 <= v16 then
					v17 = 1
				elseif v16 < 1 then
					v17 = #v9
				else
					v17 = v16 + 1
				end

				setSong(v9[v17])
			end
		end, { v9, song2 })
		local ref29 = React.useRef(v16)
		ref29.current = v16
		React.useEffect(function()
			local current = ref11.current
			local v17 = tonumber(v5) or 1
			local volume = (localMute or proximityAudio and not globalMute) and 0 or v17

			if current then
				Boombox.SendAudioPatch({ Volume = volume })
			end

			v13()
		end, { v5, proximityAudio, localMute, globalMute })
		React.useEffect(function()
			if state2 then
				local current = ref11.current

				if current then
					current.TimePosition = state2
				end

				Boombox.SendAudioPatch({ TimePosition = state2 })
				setState2(nil)
			end
		end, { proximityAudio, state2 })
		useClock(30, function()
			if not ref24.current then
				ref24.current = getGlobalBoombox() -- inferred equivalent call
			end

			local current = ref24.current
			local audio = current and current.Audio
			local current2 = ref11.current
			local v17 = {}

			if ref8.current and current2 then
				local timeLength = current2.TimeLength
				local samplePreviewRange, v18 = Util.GetSamplePreviewRange(timeLength)
				local v19 = samplePreviewRange + v18
				local asset = current2.Asset

				if ref25.current ~= asset then
					ref25.current = nil
				end

				local timePosition = current2.TimePosition

				if timePosition < samplePreviewRange - 0.05 or v19 + 0.05 < timePosition then
					current2.TimePosition = samplePreviewRange
				elseif v19 < timePosition and ref25.current ~= asset then
					ref25.current = asset
					ref29.current()
				end
			end

			if ref6.current and audio then
				if audio.Volume ~= 0 then
					audio.Volume = 0
					v17.Volume = 0
				end

				if audio.IsPlaying then
					audio:Stop()
					v17.Playing = false
				end
			elseif ref2.current and current2 and audio then
				local timePosition = current2.TimePosition

				if math.abs(audio.TimePosition - timePosition) > 0.2 then
					v17.TimePosition = timePosition + 0.1
				end

				if ref3.current or ref4.current then
					audio.Volume = 0
				elseif audio.Volume ~= ref5.current then
					audio.Volume = ref5.current
					v17.Volume = ref5.current
				end

				if audio.Asset ~= current2.Asset then
					audio.Asset = current2.Asset

					if current2.Asset ~= "" then
						v17.SongId = current2.Asset
					end
				end

				if audio.IsPlaying ~= current2.IsPlaying then
					if current2.IsPlaying then
						audio:Play()
					else
						audio:Stop()
					end

					v17.Playing = current2.IsPlaying
				end
			end

			if next(v17) then
				Boombox.SendAudioPatch(v17)
			end
		end, {})
		useClock(40, function(p2)
			Auras.Update(v3.AuraToggle, p2)
		end, { v3 })
		React.useEffect(function()
			local v17 = {}
			local v18 = 0

			local function onBoneAdded(bone)
				if bone:IsA("Bone") then
					v17[bone] = true
				end
			end

			local function onBoneRemoved(bone)
				if bone:IsA("Bone") then
					v17[bone] = nil
				end
			end

			local thread = task.spawn(function()
				if RunContext.IsEdit then
					return
				end

				while task.wait(0.05) do
					local now = os.clock()
					local v19 = math.sin(now)
					local v20 = now - v18 > 0.5
					local character = LocalPlayer.Character
					local transform = CFrame.Angles(0, now % 6.28, 0) * CFrame.new(0, v19 / 8, 0)
					local v21 = false

					for k in v17 do
						local worldPosition = k.WorldPosition
						v21 = v20
							and not v21
							and character
							and (worldPosition - character:GetPivot().Position).Magnitude < 16
							and true
							or v21
						k.Transform = transform
					end

					if not v20 then
						continue
					end

					LocalPlayer:SetAttribute("RELICSxyz_Trial", v21 and true or nil)
					v18 = now
				end
			end)
			local v19 = Tags.Bind("RelicsTrialMount", onBoneAdded, onBoneRemoved)
			return function()
				v19:Clean()
				task.cancel(thread)
			end
		end, {})
		local v17 = {}

		if Util.IsDemo() then
			for k, adornee in useTagged("RelicsTrialMount") do
				if adornee:HasTag("NoUI") then
					continue
				end

				local billboardGui = adornee:FindFirstChildOfClass("BillboardGui")

				if billboardGui and not billboardGui:HasTag("RelicsGameInfo") then
					billboardGui:Destroy()
				end

				v17[`Game{k}`] = ReactRoblox.createPortal({
					GameInfo = React.createElement(GameInfo, { Adornee = adornee })
				}, adornee)
			end
		end

		table.sort(v, function(a, b)
			if a.RequiresPurchase == b.RequiresPurchase then
				return a.SortPriority < b.SortPriority
			end

			return not a.RequiresPurchase
		end)
		React.useEffect(function()
			local current = ref11.current

			if current and current.Asset ~= "" and current.IsPlaying then
				return
			end

			local v18 = nil

			for _, v19 in v do
				if isPlaylistLocked(v19, v2) then
					continue
				end

				v18 = v19
				break
			end

			local thread = task.spawn(function()
				if v18 == nil then
					return
				end

				local songs = v18.Songs

				while next(songs) == nil do
					v18.SongAdded:Wait()
				end

				local songIds = MusicData.GetSongIds(v18)
				setSongList(songIds)

				if not current or current.Asset == "" or not current.IsPlaying then
					local songId = songIds[1]
					setState(features.AutoPlay)
					setSong(songId)
				end
			end)
			return function()
				task.cancel(thread)
			end
		end, { status, v, v2, features.AutoPlay })
		local windowState = ports.WindowState

		if not windowState then
			if features.StartActive then
				windowState = Enums.WindowState.Full
			else
				windowState = Enums.WindowState.Hidden
			end
		end

		local windowState2, setWindowState = useRestore("WindowState", windowState, ports.WindowStateChanged)
		useSignal(ports.SetWindowState, setWindowState)
		ports.WindowState = windowState2

		if windowState2 == Enums.WindowState.Hidden and RunContext.IsEdit then
			warn("cannot hide window in edit mode!")
			setWindowState(Enums.WindowState.Full)
		end

		local ref30 = React.useRef(nil)
		local ref31 = React.useRef(nil)
		React.useEffect(function()
			local current = ref11.current

			if not current then
				return
			end

			if windowState2 == Enums.WindowState.Hidden and status == Enums.UserStatus.None then
				setState(false)
			end

			local current3 = nil

			for _, v18 in state4 do
				if not current3 or v18.Priority > current3.Priority then
					current3 = v18
				end
			end

			local timePosition = nil
			local playing = nil

			if current3 then
				if not ref30.current then
					ref30.current = {
						Song = song2,
						TimePosition = current.TimePosition,
						Playing = state
					}
				end
			elseif ref30.current then
				local current2 = ref30.current
				timePosition = current2.TimePosition
				playing = current2.Playing
				ref30.current = nil
			end

			local song

			if current3 then
				song = current3.Song
			else
				song = song2
			end

			local sampleMode

			if current3 then
				sampleMode = current3.SampleMode or false
			else
				sampleMode = false
			end

			local v18

			if current3 == nil then
				v18 = false
			else
				v18 = current3.SuppressRemote == true
			end

			local v19 = current3 ~= ref31.current
			ref31.current = current3

			if current.Asset == song then
				if timePosition then
					current.TimePosition = timePosition
				elseif v19 and current3 then
					local timePosition2 = sampleMode and 15 or 0
					current.TimePosition = timePosition2

					if not v18 then
						Boombox.SendAudioPatch({ SongId = song, TimePosition = timePosition2 })
					end
				end
			else
				local timePosition2 = timePosition or (sampleMode or not current3 and state7) and 15 or 0
				current.TimePosition = timePosition2

				if song and song ~= "" and MusicData.ShouldSongBeEncrypted(song) then
					if MusicData.IsSecretRegistered(song) then
						current.Asset = song or ""
					else
						MusicData.WaitForSecretRegistered(song, 2):andThen(function()
							current.Asset = song or ""
						end):catch(function(p2)
							warn(`[RelicsXYZ.State] ✗ FAILED to wait for secret registration: {song2}`, p2)
							warn("[RelicsXYZ.State]   This song may not play correctly (Error 31 likely)")
							current.Asset = song or ""
						end)
					end
				else
					current.Asset = song or ""
				end

				if not v18 then
					if song and song ~= "" then
						Boombox.SendAudioPatch({ SongId = song, TimePosition = timePosition2 })
					else
						Boombox.SendAudioPatch({ TimePosition = timePosition2 })
					end
				end

				if song and song ~= "" and not (current3 or MusicData.IsSongOfEmote(song) or state7) then
					Recents.PushRecentSong(song)
				end
			end

			if current3 then
				playing = true
			elseif playing == nil then
				playing = state
			end

			if playing and not current.IsPlaying then
				current:Play()
			elseif not playing and current.IsPlaying then
				current:Stop()
			end

			local endedConnection = current.Ended:Connect(function()
				if current3 or looped then
					setState2(0)
					setState(true)
				else
					local count = #v9

					if (count == 0 and #songList or count) <= 1 then
						setState(false)
					else
						v16()
					end
				end
			end)

			if not v18 then
				local sendAudioPatch = Boombox.SendAudioPatch

				if not (proximityAudio or current3) then
					playing = false
				end

				sendAudioPatch({ Playing = playing })
			end

			return function()
				endedConnection:Disconnect()
			end
		end, {
			song2,
			v9,
			looped,
			state,
			proximityAudio,
			songList,
			state2,
			windowState2,
			state4
		})
		local position, setPosition = useRestore("Position", ports.Position)
		useSignal(ports.SetPosition, setPosition)
		ports.Position = position
		local hasBoombox, v18 = useChanged(false, ports.HasBoomboxChanged)
		ports.WindowState = windowState2
		ports.HasBoombox = hasBoombox
		React.useEffect(function()
			v18(status == Enums.UserStatus.BoomboxPurchased or status == Enums.UserStatus.Freemium)

			if status == Enums.UserStatus.TrialMode then
				local v19 = Boombox.GetBoomboxConfigs()[1]
				local productId = v19 and v19.ProductId

				if productId then
					Marketplace.PromptPurchase(productId, Enum.InfoType.Asset)
				end
			end
		end, { status })
		local v19

		if ports.EquipWheelOpen == nil then
			v19 = false
		else
			v19 = ports.EquipWheelOpen
		end

		local equipWheelOpen, setEquipWheelOpen = useChanged(v19, ports.EquipWheelOpenChanged)
		ports.EquipWheelOpen = equipWheelOpen
		useSignal(ports.SetEquipWheelOpen, setEquipWheelOpen)
		local v20 = {
			Ports = ports,
			Status = status,
			Features = features,
			Boombox = boombox,
			GetAudioPlayer = React.useCallback(function()
				return ref11.current
			end, {}),
			GetSpectrogram = React.useCallback(function()
				return ref12.current
			end, {}),
			GoBack = goBack,
			GoForward = v16,
			Playing = state,
			SetPlaying = setState,
			Volume = v5,
			SetVolume = setVolume,
			Looped = looped,
			SetLooped = setLooped,
			Shuffled = v8,
			SetShuffled = setShuffled,
			Widget = state3,
			SetWidget = setState3,
			WindowTab = windowTab,
			SetWindowTab = setWindowTab,
			WindowState = windowState2,
			SetWindowState = setWindowState,
			Queue = queue,
			SetQueue = setQueue,
			Song = song2,
			SetSong = setSong,
			SongList = songList,
			SetSongList = setSongList,
			SampleMode = state7,
			SetSampleMode = setState7,
			Position = position,
			SetPosition = setPosition,
			JumpToTime = state2,
			SetJumpToTime = setState2,
			WidgetReturn = function()
				if state3 and state3.ReturnFunc then
					state3.ReturnFunc()
				end
			end,
			LibraryTab = libraryTab,
			SetLibraryTab = setLibraryTab,
			LibraryCanvasX = libraryCanvasX,
			SetLibraryCanvasX = setLibraryCanvasX,
			CustomizeTab = customizeTab,
			SetCustomizeTab = setCustomizeTab,
			EquipTargetSlot = state5,
			SetEquipTargetSlot = setState5,
			EquipReturnToWheel = state6,
			SetEquipReturnToWheel = setState6,
			EquipWheelOpen = equipWheelOpen,
			SetEquipWheelOpen = setEquipWheelOpen,
			ReturnEvent = React.useState(Signal.new),
			SongOverrides = state4,
			SetSongOverrides = setState4,
			AddSongOverride = addSongOverride,
			RemoveSongOverride = removeSongOverride
		}
		React.useEffect(function()
			if not song2 then
				return
			end

			local song = MusicData.GetSongById(song2)

			if not song then
				return
			end

			if
				MusicData.GetRequiresOwnership(song)
				and MusicData.IsSongLockedByBadge(song.Id)
				and not MusicData.UserHasUnlocked(song, Util.GetUserId())
			then
				v16()
			end
		end, { song2, v9 })
		return React.createElement(context.Provider, { value = v20 }, p.children, {
			Turntable = React.createElement("Folder", {}, {
				Music = React.createElement("AudioPlayer", {
					[React.Tag] = "RelicsClientAudioPlayer",
					ref = ref11
				}),
				Volume = React.createElement("AudioFader", { ref = ref10 }),
				Spectrogram = React.createElement("AudioAnalyzer", {
					[React.Tag] = "RelicsAudioAnalyzer_Loudness",
					WindowSize = Enum.AudioWindowSize.Small,
					ref = ref12
				}),
				Output = React.createElement("AudioDeviceOutput", { ref = ref13 }),
				Bass = React.createElement(
					"AudioAnalyzer",
					{
						[React.Tag] = "RelicsAudioAnalyzer_Bass",
						SpectrumEnabled = false,
						ref = ref19
					},
					{
						BassFilter = React.createElement("AudioFilter", {
							FilterType = Enum.AudioFilterType.Lowpass24dB,
							Frequency = 100,
							Q = 2,
							ref = ref18
						})
					}
				),
				Treble = React.createElement(
					"AudioAnalyzer",
					{
						[React.Tag] = "RelicsAudioAnalyzer_Treble",
						SpectrumEnabled = false,
						ref = ref21
					},
					{
						TrebleFilter = React.createElement("AudioFilter", {
							ref = ref20,
							FilterType = Enum.AudioFilterType.Bandpass,
							Frequency = 1100,
							Q = 4
						})
					}
				),
				Percussion = React.createElement(
					"AudioAnalyzer",
					{
						[React.Tag] = "RelicsAudioAnalyzer_Percussion",
						SpectrumEnabled = false,
						ref = ref23
					},
					{
						PercussionFilter = React.createElement("AudioFilter", {
							FilterType = Enum.AudioFilterType.Highpass48dB,
							Frequency = 3000,
							Q = 0.5,
							ref = ref22
						})
					}
				),
				Wiring = React.createElement("Folder", nil, {
					MusicToVolume = React.createElement("Wire", {
						SourceInstance = ref11,
						TargetInstance = ref10
					}),
					VolumeToOutput = React.createElement("Wire", {
						SourceInstance = ref10,
						TargetInstance = ref13
					}),
					MusicToSpectrogram = React.createElement("Wire", {
						SourceInstance = ref11,
						TargetInstance = ref12
					}),
					MusicToBassFilter = React.createElement("Wire", {
						SourceInstance = ref11,
						TargetInstance = ref18
					}),
					BassFilterToBass = React.createElement("Wire", {
						SourceInstance = ref18,
						TargetInstance = ref19
					}),
					MusicToTrebleFilter = React.createElement("Wire", {
						SourceInstance = ref11,
						TargetInstance = ref20
					}),
					TrebleFilterToTreble = React.createElement("Wire", {
						SourceInstance = ref20,
						TargetInstance = ref21
					}),
					MusicToPercussionFilter = React.createElement("Wire", {
						SourceInstance = ref11,
						TargetInstance = ref22
					}),
					PercussionFilterToPercussion = React.createElement("Wire", {
						SourceInstance = ref22,
						TargetInstance = ref23
					})
				})
			}),
			Global_Camera = not globalMute and ReactRoblox.createPortal({
				AudioListener = React.createElement("AudioListener", { ref = ref14 }, {
					Wire = React.createElement("Wire", {
						SourceInstance = ref14,
						TargetInstance = ref17
					})
				}),
				RELICSxyz_Listener = React.createElement(
					"AudioListener",
					{ AudioInteractionGroup = "RELICSxyz", ref = ref15 },
					{
						ListenerToFader = React.createElement("Wire", {
							SourceInstance = ref15,
							TargetInstance = ref9
						})
					}
				),
				RELICSxyz_Fader = React.createElement("AudioFader", { ref = ref9 }, {
					FaderToOutput = React.createElement("Wire", {
						SourceInstance = ref9,
						TargetInstance = ref16
					})
				}),
				RELICSxyz_Output = React.createElement("AudioDeviceOutput", { ref = ref16 })
			}, workspace.CurrentCamera),
			Global_SoundService = not globalMute and ReactRoblox.createPortal({
				AudioDeviceOutput = React.createElement("AudioDeviceOutput", { ref = ref17 })
			}, SoundService),
			EmotePrompts = React.createElement(React.Fragment, {}, {}),
			GameInfoNodes = React.createElement(React.Fragment, {}, v17)
		})
	end,
	Context = context,
	CreatePorts = createPorts
})