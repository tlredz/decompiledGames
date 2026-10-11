local parent = script.Parent.Parent
local Shared = parent.Parent.Shared
local components = parent.Components
local hooks = parent.Hooks
local useStyleSheet = require(hooks.useStyleSheet)
local React = require(Shared.React)
local State = require(parent.State)
local PillButtonBar = require(components.PillButtonBar)
local PlaylistsWidget = require(components.PlaylistsWidget)
local RecentsWidget = require(components.RecentsWidget)
require(components.ItemInventory)
local GridAuras = require(components.GridAuras)
local GridEmotes = require(components.GridEmotes)
local GridSkins = require(components.GridSkins)
local v = { "Playlists", "Recents", "Dances", "Auras", "Cosmetics" }
local v2 = string.upper(v[1])

local function requireOwnership(p) -- 3 equivalent calls inferred from this helper
	return function(p2)
		local clone = table.clone(p2)
		clone.RequireOwnership = true
		return React.createElement(p, clone)
	end
end

local v3 = { Recents = RecentsWidget, Playlists = PlaylistsWidget }
local v4 = {
	Cosmetics = requireOwnership(GridSkins), -- inferred equivalent call
	Dances = requireOwnership(GridEmotes), -- inferred equivalent call
	Auras = requireOwnership(GridAuras) -- inferred equivalent call
}

local function LibraryWidget()
	local v5, v6 = useStyleSheet("Palette", "Color3")
	local v7 = React.useContext(State.Context)
	local features = v7.Features
	local libraryTab = v7.LibraryTab or v2
	local buttonInfo = React.useMemo(function()
		local result = {}

		for i, v8 in ipairs(v) do
			local upper = v8:upper()

			if
				(v8 ~= "Dances" or features.Emotes)
				and (v8 ~= "Auras" or features.Auras)
				and (v8 ~= "Cosmetics" or features.Skins)
			then
				result[upper] = {
					Order = i,
					Title = upper,
					Color = v5(`Color-Collection-{v8 .. "Pastel"}`, v5("Color-White")),
					Widget = v4[v8] or v3[v8]
				}
			end
		end

		return result
	end, { v6, features })
	local v8 = buttonInfo[libraryTab]
	React.useEffect(function()
		if not buttonInfo[libraryTab] then
			for _, v9 in ipairs(v) do
				local upper = v9:upper()

				if not buttonInfo[upper] then
					continue
				end

				v7.SetLibraryTab(upper)
				return
			end
		end
	end, { buttonInfo, libraryTab })
	local widget = v8 and v8.Widget
	local createElement = React.createElement
	local v9 = { [React.Tag] = "LibraryPageContainer" }
	local v10 = {
		ButtonBar = React.createElement(PillButtonBar, {
			[React.Tag] = "LibraryTabsButtonBar",
			ButtonInfo = buttonInfo,
			InitialSelection = libraryTab,
			InitialCanvasX = v7.LibraryCanvasX,
			OnTabSelected = function(p)
				v7.SetLibraryTab(p)
			end,
			OnCanvasXChanged = function(p)
				v7.SetLibraryCanvasX(p)
			end
		}),
		Widget = 0
	}

	if widget then
		widget = React.createElement(widget, { [React.Tag] = "ofLibraryPage" })
	end

	v10.Widget = widget
	return createElement("Frame", v9, v10)
end

return LibraryWidget