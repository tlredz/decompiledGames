local Shared = script:FindFirstAncestor("RelicsXYZ").Shared
local React = require(Shared.React)
local parent = script.Parent
local useTagged = require(parent.useTagged)
local useAttribute = require(parent.useAttribute)

local function useBoolean(p, p2: string, flag: boolean?) -- 11 equivalent calls inferred from this helper
	return useAttribute(p, p2, function(p3)
		if type(p3) == "boolean" then
			return p3
		end

		return flag or false
	end)
end

local function useFeatures()
	local v = useTagged("RelicsFeatures")[1]
	local v2 = useTagged("RelicsUGCSkin")[1]
	local v3 = useTagged("RelicsEmote")[1]
	local v4 = useTagged("RelicsAura")[1]
	local v5 = useTagged("RelicsPlaylist")[1]
	local v6 = useBoolean(v, "RelicsPlaylists", nil) -- inferred equivalent call
	local v7 = useBoolean(v, "Playlists", nil) or v6 -- inferred equivalent call
	local v8 = useBoolean(v, "Emotes", false) -- inferred equivalent call
	local v9 = useBoolean(v, "Auras", false) -- inferred equivalent call
	local v10 = useBoolean(v, "Skins", false) -- inferred equivalent call

	if not v then
		v8 = true
		v9 = true
		v10 = true
	end

	local emotes = v8 and (v3 and true or false)
	local auras = v9 and (v4 and true or false)
	local skins = v10 and (v2 and true or false)
	local playlists = v7 and (v5 and true or false)
	local spectrogram = useBoolean(v, "Spectrogram", true) -- inferred equivalent call
	local favorites = useBoolean(v, "Favorites", true) -- inferred equivalent call
	local autoPlay = useBoolean(v, "AutoPlay", true) -- inferred equivalent call
	local startActive = useBoolean(v, "StartActive", false) -- inferred equivalent call
	local publicPlaylists = useBoolean(v, "PublicPlaylists", false) -- inferred equivalent call
	local emoteWheel = useBoolean(v, "EmoteWheel", false) and (emotes or auras or skins) -- inferred equivalent call
	return React.useMemo(function()
		return {
			Spectrogram = spectrogram,
			Favorites = favorites,
			AutoPlay = autoPlay,
			StartActive = startActive,
			PublicPlaylists = publicPlaylists,
			EmoteWheel = emoteWheel,
			Playlists = playlists,
			Emotes = emotes,
			Skins = skins,
			Auras = auras
		}
	end, {
		spectrogram,
		favorites,
		autoPlay,
		publicPlaylists,
		emoteWheel,
		playlists,
		emotes,
		skins,
		auras
	})
end

return useFeatures