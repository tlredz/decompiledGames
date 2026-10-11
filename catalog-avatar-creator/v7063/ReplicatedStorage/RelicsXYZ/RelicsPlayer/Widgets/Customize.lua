local parent = script.Parent.Parent
local Shared = parent.Parent.Shared
local React = require(Shared.React)
local hooks = parent.Hooks
local useStyleSheet = require(hooks.useStyleSheet)
local useTabOrder = require(hooks.useTabOrder)
local State = require(parent.State)
local components = parent.Components
local PillButtonBar = require(components.PillButtonBar)
local SettingsWidget = require(components.SettingsWidget)
local FavoritesWidget = require(components.FavoritesWidget)
local v = {
	Equip = require(components.EquipWheelWidget),
	Settings = SettingsWidget,
	Favorites = FavoritesWidget
}

local function Customize(_)
	local v2, v3 = useStyleSheet("Palette")
	local v4 = useTabOrder()
	local v5 = React.useContext(State.Context)
	local customizeTab = v5.CustomizeTab
	local setCustomizeTab = v5.SetCustomizeTab
	local features = v5.Features
	local buttonInfo = React.useMemo(function()
		local result = {}

		for i, v6 in ipairs(v4) do
			local upper = v6:upper()
			local v7

			if v6 == "Settings" then
				v7 = "Playlists"
			elseif v6 == "Equip" then
				if not features.EmoteWheel then
					continue
				end

				v7 = "Cosmetics"
			else
				v7 = v6
			end

			result[upper] = {
				Order = i,
				Title = upper,
				Color = v2(`Color-Collection-{v7}Pastel`, v2("Color-White", Color3.new())),
				Widget = v[v6]
			}
		end

		return result
	end, { v4, v3 })
	local v6 = buttonInfo[customizeTab]
	local widget = v6 and v6.Widget
	local createElement = React.createElement
	local v7 = { [React.Tag] = "CustomizePageContainer" }
	local v8 = {
		ButtonBar = React.createElement(PillButtonBar, {
			[React.Tag] = "CustomizeButtonsBar",
			ButtonInfo = buttonInfo,
			InitialSelection = customizeTab,
			OnTabSelected = function(p)
				setCustomizeTab(p)
			end
		}),
		Widget = 0
	}

	if widget then
		widget = React.createElement("CanvasGroup", {
			[React.Tag] = "CustomizePageContentContainer"
		}, {
			React.createElement(widget)
		})
	end

	v8.Widget = widget
	return createElement("Frame", v7, v8)
end

return Customize