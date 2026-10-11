local Players = game:GetService("Players")
local parent = script.Parent
local useEmotes = require(parent.useEmotes)
local useSignal = require(parent.useSignal)
local useAuraData = require(parent.useAuraData)
local useUgcSkins = require(parent.useUgcSkins)
local useAttribute = require(parent.useAttribute)
local useOwnership = require(parent.useOwnership)
local usePlaylists = require(parent.usePlaylists)
local usePlayerData = require(parent.usePlayerData)
local useGamePasses = require(parent.useGamePasses)
local useStyleSheet = require(parent.useStyleSheet)
local useActiveBundle = require(parent.useActiveBundle)
local parent2 = parent.Parent
local Shared = parent2.Parent.Shared
local State = require(parent2.State)
local Enums = require(parent2.Enums)
local Auras = require(Shared.Auras)
local React = require(Shared.React)
local Emotes = require(Shared.Emotes)
local Bundles = require(Shared.Bundles)
local Boombox = require(Shared.Boombox)
local Ownership = require(Shared.Ownership)
require(Shared.MusicData)
require(Shared.GamePasses)
local Marketplace = require(Shared.Marketplace)
local UserId = require(Shared.UserId)
local components = parent2.Components
local SongList = require(components.SongList)
local AuraPreview = require(components.AuraPreview)
local EmotePreview = require(components.EmotePreview)
local BoomboxPreview = require(components.BoomboxPreview)
local v = {}
local LocalPlayer = Players.LocalPlayer

local function useBoomboxConfigs()
	local state, setState = React.useState(Boombox.GetBoomboxConfigs)
	useSignal(Boombox.BoomboxConfigAdded, function(_)
		setState(Boombox.GetBoomboxConfigs)
	end, {})
	useSignal(Boombox.BoomboxConfigRemoved, function(_)
		setState(Boombox.GetBoomboxConfigs)
	end, {})
	return state
end

local function useIsLockedBundleFinalItem(p, value: string?)
	local v2 = useActiveBundle()
	local v3 = useGamePasses()
	local v4 = (v2 and v2.Type) == "LastItemLocked"
	local v5 = usePlaylists({ IncludeInactiveUnowned = true })
	local v6 = React.useMemo(function()
		local result = {}

		for _, v6 in v3 do
			local v7 = Ownership.Get(v6)

			for _, v8 in v7 do
				result[v8.Id] = v6
			end
		end

		return result
	end, { v3 })
	local v7 = React.useMemo(function()
		if not value then
			return nil
		end

		for _, v7 in v3 do
			if v7.RelicsAssetType == p and v7.Name:upper() == value:upper() then
				return v7
			end
		end

		return nil
	end, { value, p, v3 })
	local v8 = React.useMemo(function()
		local result = {}

		for _, v8 in ipairs(v5) do
			local v9 = Ownership.Get(v8)

			for _, v10 in v9 do
				local id = v10.Id

				if id > 0 then
					result[id] = v8
				end
			end
		end

		return result
	end, { v5 })
	local v9 = React.useMemo(function()
		local result = {}

		for _, v9 in ipairs(v5) do
			result[v9.Name:upper()] = v9
		end

		return result
	end, { v5 })
	local v10 = React.useCallback(function(data)
		if not (data and v7 and v4) then
			return { Applies = false, Records = {}, TotalPrereqs = 0 }
		end

		local assetId = data.AssetId

		local function isFinalItemId(p2: number?)
			if not p2 or p2 <= 0 then
				return false
			end

			local v10 = Ownership.Get(v7)

			for _, v11 in v10 do
				if v11.Id == p2 then
					return true
				end
			end

			return false
		end

		local v10

		if assetId and not (assetId <= 0) then
			local v11 = Ownership.Get(v7)
			local flag = true

			for _, v12 in v11 do
				if v12.Id ~= assetId then
					continue
				end

				v10 = true
				flag = false
				break
			end

			if flag then
				v10 = false
			end
		else
			v10 = false
		end

		if not v10 then
			return { Applies = false, Records = {}, TotalPrereqs = 0 }
		end

		local clone = table.clone(data.Items)
		table.sort(clone, function(a, b)
			return (a.Sort or 1e999) < (b.Sort or 1e999)
		end)
		local count = 0
		local records = {}

		for i, v11 in ipairs(clone) do
			local assetId2 = Bundles.ResolveAssetId(v11)

			if assetId2 then
				local id = assetId2.Id
				local flag

				if id and not (id <= 0) then
					local v12 = Ownership.Get(v7)
					local flag2 = true

					for _, v13 in v12 do
						if v13.Id ~= id then
							continue
						end

						flag = true
						flag2 = false
						break
					end

					if flag2 then
						flag = false
					end
				else
					flag = false
				end

				if flag then
					continue
				end
			end

			local formatted = `bundle:{data.Id}:prereq:{i}:{v11.ItemType}:{v11.Id}`
			local v12 = {}
			local v13 = {}

			local function addCandidate(id: number?, infoType)
				if type(id) ~= "number" or id <= 0 or infoType == nil then
					return
				end

				local key = Ownership.KeyOf(id, infoType)

				if v13[key] then
					return
				end

				v13[key] = true
				table.insert(v12, { Id = id, InfoType = infoType })
			end

			if v11.ItemType == "GAME_PASS" then
				local v14 = assetId2 and v6[assetId2.Id]

				if v14 then
					Ownership.Get(v14, v12)
					local v15 = v14.RelicsAssetType == "PLAYLIST" and v9[v14.Name:upper()]

					if v15 then
						Ownership.Get(v15, v12)
					end
				elseif assetId2 then
					addCandidate(assetId2.Id, assetId2.InfoType)
				end
			elseif v11.ItemType == "PLAYLIST" then
				local v14 = assetId2 and v8[assetId2.Id]

				if v14 then
					Ownership.Get(v14, v12)
				elseif assetId2 then
					addCandidate(assetId2.Id, assetId2.InfoType)
				end
			elseif assetId2 then
				addCandidate(assetId2.Id, assetId2.InfoType)
			end

			count += 1

			for _, v14 in ipairs(v12) do
				table.insert(records, { Id = v14.Id, InfoType = v14.InfoType, Key = formatted })
			end
		end

		return { Applies = true, Records = records, TotalPrereqs = count }
	end, { v7, v6, v8, v4, v9 })
	local v11 = React.useMemo(function()
		return v10(v2)
	end, { v2, v7, v6, v8, v9, v4 })
	local _, v12 = useOwnership(v11.Records)
	return v11.Applies and v12 < v11.TotalPrereqs
end

function v.AURA(value, p)
	local v2 = useAuraData()
	local aura = value and value:gsub(" [Aa][Uu][Rr][Aa]", "")
	local v3 = aura and Auras.FindAura(aura)
	local equipped = v2.Aura == aura
	local hideBackground = p and p.View == "ItemPage"
	local locked = useIsLockedBundleFinalItem("AURA", aura)
	local title = aura and aura:upper()
	local v4 = useStyleSheet("Palette", "Color3")

	if title and title:sub(-5) ~= " AURA" then
		title ..= " AURA"
	end

	local gamePass = p and p.GamePass
	local ownership = React.useMemo(function()
		if gamePass then
			return Ownership.Get(gamePass)
		end

		if v3 then
			return Ownership.Get(v3)
		end

		return {}
	end, { gamePass, v3 })
	local owned = useOwnership(ownership)

	if aura then
		owned = v2.Unlocks[aura] or owned
	end

	local purchase = React.useCallback(function()
		if locked or not v3 then
			return
		end

		if v3.ProductId and v3.ProductId > 0 then
			Marketplace.PromptPurchase(v3.ProductId, v3.ProductType)
		end
	end, { v3, locked })
	local equip = React.useCallback(function()
		local equipAura = Auras.EquipAura
		local v5

		if not equipped then
			v5 = aura
		end

		equipAura(v5)
	end, { aura, equipped })
	local render = React.useMemo(function()
		if hideBackground and v3 then
			return {
				Widget = AuraPreview,
				Props = { Aura = aura }
			}
		end

		return nil
	end, { hideBackground, v3, aura })
	return {
		Title = title,
		Purchase = purchase,
		Equip = equip,
		Enabled = true,
		Owned = owned,
		Ownership = ownership,
		Locked = locked,
		Equipped = equipped,
		Product = React.useMemo(function()
			if gamePass or v3 then
				return {
					Id = gamePass and gamePass.ProductId or v3 and v3.ProductId,
					InfoType = gamePass and gamePass.ProductType or v3 and v3.ProductType
				}
			end

			return nil
		end, { gamePass, v3 }),
		Render = render,
		Image = v3 and v3.Image,
		BackgroundImage = v3 and v3.HeaderImage,
		IconSpinStyle = "PerlinNoise",
		StrokeColor = v4("Color-Collection-AurasFeatured"),
		TitleStrokeColor = Color3.new(),
		PreviewBackground = not hideBackground and nil,
		HideBackground = hideBackground
	}
end

function v.SKIN(skin2, p)
	local v2 = useStyleSheet("Palette", "Color3")
	local v3 = useStyleSheet("Icons", "string")
	local v4 = useUgcSkins()
	local v5 = usePlayerData("UGCSkin/Skin", "Unlocks/Skins")
	local skin = v5.UGCSkin.Skin
	local v6 = skin2 and v4[skin2]
	local gamePass = p and p.GamePass
	local productId = v6 and v6.ProductId
	local productType = v6 and v6.ProductType
	local locked = useIsLockedBundleFinalItem("SKIN", skin2)
	local ownership = React.useMemo(function()
		local v7 = {}

		if gamePass then
			return (Ownership.Get(gamePass))
		end

		if v6 then
			return (Ownership.Get(v6))
		end

		return v7
	end, { v6, gamePass })
	local v7 = useOwnership(ownership)
	local equipped = skin == skin2
	local owned = not v7 and v5.Unlocks and v5.Unlocks.Skins and v5.Unlocks.Skins[skin2] and true or v7

	if productId == 0 then
		equipped = skin == nil or skin == "Default"
		owned = true
	end

	local title

	if skin2 then
		local v8

		if v6 then
			v8 = v6.DisplayName or skin2
		else
			v8 = skin2
		end

		title = string.upper(v8)
	else
		title = skin2
	end

	return {
		Title = title,
		UnequipText = equipped and skin == nil and "EQUIPPED" or nil,
		Purchase = function()
			if locked then
				return
			end

			if productId and productType then
				Marketplace.PromptPurchase(productId, productType)
			end
		end,
		Equip = function()
			if equipped or skin2 == "Default" then
				Boombox.EquipSkin(nil)
			else
				Boombox.EquipSkin(skin2)
			end
		end,
		Render = {
			Widget = BoomboxPreview,
			Props = { Skin = skin2 }
		},
		Product = { Id = productId, InfoType = productType },
		Enabled = true,
		Owned = owned,
		Ownership = ownership,
		Locked = locked,
		Equipped = equipped,
		StrokeColor = v2("Color-Collection-CosmeticsFeatured"),
		BackgroundImage = v3("Image-CategoryBackground-Skins")
	}
end

function v.EMOTE(name, p)
	local v2 = useStyleSheet("Palette", "Color3")
	local v3 = useStyleSheet("Icons", "string")
	local v4 = useEmotes()
	local v5 = name and v4[name]
	local gamePass = p and p.GamePass
	local v6 = React.useContext(State.Context)
	local locked = useIsLockedBundleFinalItem("EMOTE", name)
	local v7 = useAttribute(LocalPlayer, Emotes.Mutex, function(value)
		if type(value) == "string" then
			return value
		end

		return nil
	end)
	local v8 = UserId.Get()
	local animation = v5 and v5.Animation
	local v9 = animation and tonumber(animation.AnimationId:match("%d+$"))
	local useState = React.useState
	local v10

	if v5 then
		v10 = v5.Owners[v8] or false
	else
		v10 = false
	end

	local state, setState = useState(v10)
	local equipped

	if v5 and v9 then
		equipped = v7 == `Emote_{v9}`
	else
		equipped = false
	end

	React.useEffect(function()
		if v5 then
			setState(v5.Owners[v8] == true)
		end
	end, { v5 })
	useSignal(Emotes.OwnerAdded, function(p2, p3)
		if p2 == v5 and p3 == v8 then
			setState(true)
		end
	end, { name, v5 })
	useSignal(Emotes.OwnerRemoved, function(p2, p3)
		if p2 == v5 and p3 == v8 then
			setState(false)
		end
	end, { name, v5 })
	local animation2 = v5 and v5.Animation
	local v11

	if (animation2 and animation2:FindFirstChildWhichIsA("ParticleEmitter", true)) == nil then
		v11 = false
	else
		v11 = p and p.View == "ItemPage"
	end

	local ownership = React.useMemo(function()
		if gamePass then
			return Ownership.Get(gamePass)
		end

		if v5 then
			return Ownership.Get(v5)
		end

		return {}
	end, { v5, gamePass })
	local v12 = useOwnership(ownership)

	if name then
		if v5 then
			name = v5.Name or name
		end

		name = string.upper(name)
	end

	return {
		Title = name,
		Purchase = function()
			if locked then
				return
			end

			if v5 and v5.ProductId and v5.ProductType then
				Marketplace.PromptPurchase(v5.ProductId, v5.ProductType)
			end
		end,
		Equip = function()
			if v5 then
				Emotes.PlayEmoteLocal(v5, v6)
			end
		end,
		Enabled = true,
		Owned = state or v12,
		Locked = locked,
		EquipText = "PLAY",
		UnequipText = "STOP",
		Equipped = equipped,
		HideBackground = v11,
		Ownership = ownership,
		Product = v5 and { Id = v5.ProductId, InfoType = v5.ProductType },
		Render = {
			Widget = EmotePreview,
			Props = {
				Emote = v5 and v5.Animation,
				RenderEffect = v11
			}
		},
		StrokeColor = v2("Color-Collection-DancesFeatured"),
		BackgroundImage = v3("Image-CategoryBackground-Emotes"),
		PreviewBackground = not v11 and nil
	}
end

function v.PLAYLIST(name, p)
	local v2 = React.useContext(State.Context)
	local v3 = usePlaylists({ IncludeInactiveUnowned = true })
	local locked = useIsLockedBundleFinalItem("PLAYLIST", name)
	local v4 = useStyleSheet("Palette", "Color3")
	local v5 = useStyleSheet("Icons", "string")
	local v6 = name
	local v7 = React.useMemo(function()
		if not v6 then
			return nil
		end

		for _, v7 in v3 do
			if not (v7.LimitedInfo ~= v6 and v7.Name:lower() ~= v6:lower()) then
				return v7
			end

			if v7.Id:lower() == v6:lower() then
				return v7
			end
		end

		return nil
	end, { name, v3 })
	local productId = v7 and v7.ProductId
	local gamePass = p and p.GamePass
	local v8 = useBoomboxConfigs()
	local songs = React.useMemo(function()
		if not v7 then
			return {}
		end

		local sortPrioritiesById = {}
		local ids = {}

		for _, song in v7.Songs do
			sortPrioritiesById[song.Id] = song.SortPriority or 1e999
			table.insert(ids, song.Id)
		end

		table.sort(ids, function(a, b)
			return sortPrioritiesById[a] < sortPrioritiesById[b]
		end)
		return ids
	end, { v7 })
	local ownership = React.useMemo(function()
		local v9 = {}
		local v10 = {}

		local function addOwnership(id: number?, p2)
			if type(id) ~= "number" or id <= 0 then
				return
			end

			local infoType = p2 or Enum.InfoType.GamePass
			local key = Ownership.KeyOf(id, infoType)

			if v10[key] then
				return
			end

			v10[key] = true
			table.insert(v9, { Id = id, InfoType = infoType })
		end

		if gamePass then
			for _, v11 in Ownership.Get(gamePass) do
				addOwnership(v11.Id, v11.InfoType)
			end
		end

		if not v7 then
			return v9
		end

		for _, v11 in Ownership.Get(v7) do
			addOwnership(v11.Id, v11.InfoType)
		end

		if not v7.IsIncluded then
			return v9
		end

		for _, v11 in v8 do
			local assetId = v11.AssetId
			local gamePassId = v11.GamePassId

			if gamePassId then
				addOwnership(gamePassId, Enum.InfoType.GamePass)
			end

			addOwnership(assetId, Enum.InfoType.Asset)
		end

		return v9
	end, { v7, gamePass })
	local owned = useOwnership(ownership)
	local product = productId and {
		Id = productId,
		InfoType = v7 and v7.ProductType or Enum.InfoType.GamePass
	} or nil
	local v9 = v2.Status == Enums.UserStatus.BoomboxPurchased
	local isPublic

	if v7 then
		isPublic = v7.IsPublic or false
	else
		isPublic = false
	end

	local v10 = v7 and v7.Name:upper() == "FAVORITES"
	local isFree = v7 and v7.IsFree

	if name then
		if v7 then
			name = v7.Name or name
		end

		name = string.upper(name)
	end

	return {
		Title = name,
		StrokeColor = v4("Color-Collection-PlaylistsFeatured"),
		TitleStrokeColor = Color3.new(),
		Purchase = function()
			if locked then
				return
			end

			if productId then
				Marketplace.PromptPurchase(productId, v7 and v7.ProductType or Enum.InfoType.GamePass)
			end
		end,
		Equip = function()
			v2.SetSongList(songs)

			if #songs > 0 then
				local v11 = not v2.Shuffled and 1 or math.random(1, #songs)
				v2.SetSong(songs[v11])
			end
		end,
		BackgroundImage = v7 and v7.Image,
		Image = v5("Icon-MusicRecord"),
		IconSpinStyle = "MusicAccented",
		Ownership = ownership,
		Owned = owned,
		PageRender = {
			Widget = SongList,
			Props = {
				Songs = songs,
				IsGamePass = true,
				SampleMode = not owned,
				[React.Tag] = "PreviewSongList"
			}
		},
		Enabled = (isPublic or v10) and true or v9 and true or isFree,
		Equipped = false,
		EquipText = "PLAY",
		Product = product,
		Locked = locked
	}
end

local function useRelicsAssetInfo(value)
	local v2 = useGamePasses()
	local gamePass = v2[React.useMemo(function()
		if type(value) == "string" then
			if v2[value] then
				return value
			end

			for _, v3 in v2 do
				if v3.Name:lower() == value:lower() then
					return v3.Id
				end
			end
		elseif type(value) == "table" and value.Type ~= nil and value.Id ~= nil then
			for _, v3 in v2 do
				if v3.RelicsAssetType == value.Type and v3.Name:lower() == value.Id:lower() then
					return v3.Id
				end
			end
		end

		return nil
	end, { value, v2 })]
	local v3 = React.useMemo(function()
		local kind = nil

		if gamePass then
			return gamePass.RelicsAssetType
		end

		if type(value) == "table" then
			kind = value.Type
		end

		return kind
	end, { value, gamePass })
	local v4 = React.useMemo(function()
		if gamePass then
			return gamePass.Name
		end

		if type(value) == "table" then
			return value.Id
		end

		return nil
	end, { value, gamePass })
	local v5 = {}
	local view

	if type(value) == "table" then
		view = value.RenderContext
	end

	local v6 = { View = view, GamePass = gamePass }
	local aura = v.AURA
	local v7

	if v3 == "AURA" then
		v7 = v4
	end

	local v8

	if v3 == "AURA" then
		v8 = v6
	end

	local v9 = aura(v7, v8)
	local skin = v.SKIN
	local v10

	if v3 == "SKIN" then
		v10 = v4
	end

	local v11

	if v3 == "SKIN" then
		v11 = v6
	end

	local v12 = skin(v10, v11)
	local emote = v.EMOTE
	local v13

	if v3 == "EMOTE" then
		v13 = v4
	end

	local v14

	if v3 == "EMOTE" then
		v14 = v6
	end

	local v15 = emote(v13, v14)
	local playlist = v.PLAYLIST
	local v16

	if v3 == "PLAYLIST" then
		v16 = v4
	end

	if v3 ~= "PLAYLIST" then
		v6 = nil
	end

	local v17 = playlist(v16, v6)

	if not v4 then
		return v5
	end

	if v3 == "AURA" then
		return v9
	elseif v3 == "SKIN" then
		return v12
	elseif v3 == "EMOTE" then
		return v15
	elseif v3 == "PLAYLIST" then
		return v17
	end

	return v5
end

return useRelicsAssetInfo