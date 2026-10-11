local parent = script.Parent
local parent2 = parent.Parent
local Shared = parent2.Parent.Shared
local React = require(Shared.React)
local Util = require(parent2.Util)
local State = require(parent2.State)
local SongList = require(parent.SongList)
local ScrollFrame = require(parent.ScrollFrame)
local PlaylistItem = require(parent.PlaylistItem)
local hooks = parent2.Hooks
local usePlaylists = require(hooks.usePlaylists)

local function PublicMusicGrid(p)
	local current2 = React.useContext(State.Context)
	local v = usePlaylists({ PublicPlaylists = true })
	React.useEffect(function()
		local v2 = {}

		for _, v3 in ipairs(v) do
			table.insert(v2, { v3.Name, v3.IsPublic })
		end
	end, { v })
	local ref = React.useRef(current2)
	ref.current = current2
	local v2 = React.useMemo(function()
		local children = {}

		for k, v2 in v do
			local playlist = {
				Id = v2.Id,
				Name = v2.Name,
				SortPriority = k,
				Image = v2.Image or "rbxassetid://120184804573917",
				IsFree = true
			}
			local v3 = v2
			children[v2.Id] = React.createElement(PlaylistItem, {
				Index = k,
				Playlist = playlist,
				IsPublic = true,
				SetPlaylist = function()
					local current = ref.current
					local widget = current.Widget
					current.SetWidget({
						ReturnText = v3.Name,
						Widget = function()
							local ids = {}

							for _, song in v3.Songs do
								local id = song.Id

								if not id:match("^rbxassetid://") then
									id = "rbxassetid://" .. id
								end

								table.insert(ids, id)
							end

							return React.createElement(React.Fragment, {}, {
								SongList = React.createElement(SongList, {
									[React.Tag] = "ofLibraryPage",
									Songs = ids
								})
							})
						end,
						ReturnFunc = function()
							current.SetWidget(widget)
						end
					})
				end
			})
		end

		return children
	end, { v })
	return React.createElement(ScrollFrame, {
		[React.Tag] = Util.ClassNames("PlaylistsContainer ofPlaylistGrid", p[React.Tag]),
		Grid = {
			CellSize = UDim2.new(0, 120, 0, 120),
			CellPadding = UDim2.new(0, 5, 0, 5),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
			StartCorner = Enum.StartCorner.TopLeft
		}
	}, v2)
end

return PublicMusicGrid