local parent = script.Parent.Parent
local Shared = parent.Parent.Shared
local React = require(Shared.React)
local Favorites = require(Shared.Favorites)
require(Shared.MusicData)
local components = parent.Components
local SongList = require(components.SongList)
local SongInfo = require(components.SongInfo)
local DraggableList = require(components.DraggableList)
local hooks = parent.Hooks
local usePlaylists = require(hooks.usePlaylists)

local function FavoritesView(props)
	local search = props.Search
	local favorites = props.Favorites
	local v = search and #search > 0
	local v2 = usePlaylists()
	local songs = React.useMemo(function()
		local v3 = {}
		local result = {}

		for _, v4 in ipairs(v2) do
			for k in pairs(v4.Songs) do
				if v3[k] then
					continue
				end

				table.insert(result, { Id = k, PlaylistName = v4.Name })
				v3[k] = true
			end
		end

		return result
	end, { v2 })
	local createElement = React.createElement
	local fragment = React.Fragment
	local v3 = {
		Search = React.createElement("Frame", { [React.Tag] = "Design SearchBar ofCustomizePage" }, {
			Icon = React.createElement("ImageLabel", { [React.Tag] = "SearchIcon" }),
			SearchBox = React.createElement("TextBox", {
				[React.Tag] = "SearchBox",
				[React.Change.Text] = props.OnSearchChanged,
				[React.Event.Focused] = props.OnSearchFocused
			})
		}),
		SearchResults = 0,
		List = 0
	}
	local searchResults

	if v then
		searchResults = React.createElement(SongList, {
			[React.Tag] = "SongItemsContainer ofCustomizePage",
			HideIndex = true,
			Songs = songs,
			Search = search
		})
	else
		searchResults = v
	end

	v3.SearchResults = searchResults
	local list = not v

	if list then
		list = React.createElement(DraggableList, {
			[React.Tag] = "SongItemsContainer ofCustomizePage",
			Items = favorites,
			RowHeight = 45,
			OnReorder = function(p)
				Favorites.Reorder(p)
			end,
			InnerComponent = SongInfo,
			InnerProps = {}
		})
	end

	v3.List = list
	return createElement(fragment, {}, v3)
end

return FavoritesView