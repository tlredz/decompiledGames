local parent = script.Parent.Parent
local components = parent.Components
local Button = require(components.Button)
local SongInfo = require(components.SongInfo)
local PlayButton = require(components.PlayButton)
local TextButton = require(components.TextButton)
local VolumeSlider = require(components.VolumeSlider)
local DraggableList = require(components.DraggableList)
local DurationSlider = require(components.DurationSlider)
local FavoriteButton = require(components.FavoriteButton)
local SettingsWidget = require(components.SettingsWidget)
local Widgets = require(parent.Widgets)
local Enums = require(parent.Enums)
local State = require(parent.State)
local Util = require(parent.Util)
local Shared = parent.Parent.Shared
local React = require(Shared.React)
local Emotes = require(Shared.Emotes)
local hooks = parent.Hooks
local useSpring = require(hooks.useSpring)
local useMetadata = require(hooks.useMetadata)
local useAttribute = require(hooks.useAttribute)
local useStyleSheet = require(hooks.useStyleSheet)
local useCurrentSong = require(hooks.useCurrentSong)
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function shuffleTailWithPinnedCurrent(list, song: string?)
	if #list <= 1 then
		return list
	end

	if not (song and table.find(list, song) and song) then
		song = list[1]
	end

	local v = false
	local v2 = {}

	for _, v3 in ipairs(list) do
		if v or v3 ~= song then
			table.insert(v2, v3)
		else
			v = true
		end
	end

	for i = #v2, 2, -1 do
		local v3 = math.random(1, i)
		local v4 = v2[v3]
		local v5 = v2[i]
		v2[i] = v4
		v2[v3] = v5
	end

	local result = { song }

	for _, v3 in ipairs(v2) do
		table.insert(result, v3)
	end

	return result
end

local function PlayWidget(props)
	local v = useStyleSheet("Palette", "Color3")
	local v2 = useStyleSheet("Icons", "string")
	local v3 = useStyleSheet("Sizes", "UDim2")
	local v4 = React.useContext(State.Context)
	local v5 = v4.WindowState == Enums.WindowState.Full
	local v6 = useCurrentSong()
	local isOverride = v6.IsOverride
	local song = v6.Song
	local v7 = useMetadata(song)
	local sampleMode = v6.SampleMode

	if isOverride then
		v7.Title = v6.Title or v7.Title
		v7.Artist = v6.Artist or v7.Artist
	end

	local stopEmote = useAttribute(LocalPlayer, Emotes.Mutex, function(value)
		return type(value) == "string" and value or nil
	end)
	local v8, v9 = React.useBinding(v4.Looped)
	v9(v4.Looped)
	local v10, v11 = React.useBinding(v4.Shuffled)
	v11(v4.Shuffled)
	local state, setState = React.useState(nil)
	local v12, v13 = React.useBinding(false)
	local v14, v15 = React.useBinding(false)
	local ref = React.useRef(nil)
	local promoImage = props.PromoImage
	local v16 = promoImage and `rbxassetid://{promoImage:match("%d+")}`
	local v17 = useSpring(v12:map(function(p)
		if p then
			return 1
		end

		return 0
	end), { tension = 300, friction = 30 })
	local v18 = useSpring(v14:map(function(p)
		if p then
			return 1
		end

		return 0
	end), { tension = 300, friction = 30 })
	local v19 = useSpring(v8:map(function(p)
		if p then
			return 1
		end

		return 0
	end), { tension = 800, friction = 30 })
	local v20 = useSpring(v10:map(function(p)
		if p then
			return 1
		end

		return 0
	end), { tension = 800, friction = 30 })
	local expanded = props.Expanded
	local v21, v22 = React.useBinding(expanded)
	local v23 = useSpring(v21:map(function(p)
		if p then
			return 1
		end

		return 0
	end), { tension = 600, friction = 50 })

	if isOverride and state == "Queue" then
		setState(nil)
	end

	local v24 = expanded
	React.useEffect(function()
		v22(v24)
	end, { expanded })
	React.useEffect(function()
		local widget = v4.Widget
		local current = props.HomeNode.current

		if not (widget and current) then
			return
		end

		if state == "Settings" then
			v4.SetWidget({
				ReturnText = "Music Settings",
				ReturnColor = v("Color-White"),
				Widget = current.Widget,
				HideArrow = true,
				ReturnFunc = function()
					setState(nil)
					v4.SetWidget(widget)
				end
			})
			v13(true)
			v15(false)
		elseif state == "Queue" then
			v4.SetWidget({
				ReturnText = "Music Queue",
				Widget = current.Widget,
				HideArrow = true,
				ReturnFunc = function()
					setState(nil)
					v4.SetWidget(current)
				end
			})
			v13(false)
			v15(true)
		elseif widget then
			if widget.ReturnFunc then
				widget.ReturnFunc()
			end

			v4.SetWidget(current)
			v13(false)
			v15(false)
		end
	end, { state })
	React.useEffect(function()
		local function onInput(p)
			if p.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end

			local current = ref.current

			if not current or state ~= "Queue" then
				return
			end

			local mouseLocation = UserInputService:GetMouseLocation()
			local absolutePosition = current.AbsolutePosition
			local absoluteSize = current.AbsoluteSize
			local v25 = mouseLocation.X < absolutePosition.X
				or mouseLocation.X > absolutePosition.X + absoluteSize.X
				or mouseLocation.Y < absolutePosition.Y
				or mouseLocation.Y > absolutePosition.Y + absoluteSize.Y
			local v26

			if
				mouseLocation.X >= absolutePosition.X
				and mouseLocation.X <= absolutePosition.X + absoluteSize.X
				and mouseLocation.Y >= absolutePosition.Y
			then
				v26 = mouseLocation.Y < absolutePosition.Y + 60
			else
				v26 = false
			end

			if v25 or v26 then
				setState(nil)
			end
		end

		UserInputService.InputBegan:Connect(onInput)
	end, { state })
	local createElement = React.createElement
	local fragment = React.Fragment
	local v25 = {
		SinkInput = expanded and React.createElement("TextButton", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Text = "",
			ZIndex = 3
		}),
		MusicPlayer = 0
	}
	local createElement2 = React.createElement
	local v26 = {
		[React.Tag] = "Design MusicPlayer",
		GroupTransparency = v23:map(function(p)
			return 1 - p
		end),
		Size = v23:map(function(p)
			return UDim2.new(1, -10, 0.15, 0):Lerp(v3("Size-PlayerFullSize"), p)
		end),
		Position = v23:map(function(p)
			return UDim2.fromOffset(5, 284):Lerp(UDim2.new(), p)
		end),
		Visible = v23:map(function(p)
			return p > 0
		end)
	}
	local createElement3 = React.createElement

	if expanded then
		if v16 then
			v16 = React.createElement(Button, {
				[React.Tag] = "Design PromoBanner",
				HoverScale = 1.02,
				PressScale = 0.98,
				Image = v16,
				OnActivated = function()
					v4.WidgetReturn()
					v4.SetWindowTab(Enums.WindowTab.Collect)
					v4.SetWidget({ Widget = Widgets.Collect, Context = "OpenBundle" })
				end
			})
		end
	else
		v16 = expanded
	end

	local children2 = {
		PromoBanner = v16,
		Backdrop = React.createElement("Frame", { [React.Tag] = "Design Backdrop" }),
		Settings = 0,
		Queue = 0
	}
	local createElement4 = React.createElement
	local v27 = {
		[React.Tag] = "Design SettingsPanel",
		AnchorPoint = v17:map(function(p)
			return Vector2.new(1 - p, 1)
		end),
		Visible = v17:map(function(p)
			return p > 0
		end)
	}
	local widget

	if state == "Settings" then
		widget = React.createElement(SettingsWidget, { [React.Tag] = "ofPlayer" })
	else
		widget = false
	end

	children2.Settings = createElement4("CanvasGroup", v27, {
		Widget = widget,
		Close = React.createElement(Button, {
			[React.Tag] = "CloseSettings",
			ImageTransparency = v17:map(function(p)
				return 1 - p
			end),
			OnActivated = function()
				setState(nil)
			end
		}),
		Backdrop = React.createElement("Frame", {
			[React.Tag] = Util.ClassNames("Design", "Backdrop", "ofSettings")
		})
	})
	local queue = not isOverride

	if queue then
		queue = React.createElement("CanvasGroup", {
			[React.Tag] = "Design QueuePanel",
			AnchorPoint = v18:map(function(p)
				return Vector2.new(0, p)
			end),
			Visible = v18:map(function(p)
				return p > 0
			end),
			ref = ref
		}, {
			Collapse = React.createElement(Button, {
				[React.Tag] = "CollapseButton",
				OnActivated = function()
					setState(nil)
				end
			}),
			Songs = React.createElement(DraggableList, {
				[React.Tag] = "SongList",
				Items = v4.Queue,
				ActiveItem = v4.Song,
				DragMinCell = 2,
				OnReorder = function(p)
					if not v4.Shuffled then
						v4.SetQueue(p)
						return
					end

					local v28 = shuffleTailWithPinnedCurrent(p, v4.Song)
					v4.SetQueue(v28)
				end,
				InnerComponent = SongInfo
			})
		})
	end

	children2.Queue = queue
	local children = {
		NoList = createElement3("Folder", {}, children2),
		UpperBlock = 0,
		MiddleBlock = 0,
		LowerBlock = 0
	}
	local upperBlock

	if expanded then
		local createElement5 = React.createElement
		local v28 = { [React.Tag] = "UpperBlockContainer" }
		local createElement6 = React.createElement
		local v29 = { [React.Tag] = "SongInfoContainer ofPlayer" }
		local v30 = {
			List = React.createElement("UIListLayout", {
				Padding = UDim.new(),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			Padding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 15),
				PaddingRight = UDim.new(0, 15)
			}),
			Authorship = React.createElement("Frame", {
				[React.Tag] = "Authorship ofPlayer",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				LayoutOrder = 1
			}, {
				Flex = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
				List = React.createElement("UIListLayout", {
					Padding = UDim.new(),
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				SongTitle = React.createElement("TextLabel", {
					[React.Tag] = "SongInfoTitle ofPlayer",
					Text = v7.Title .. (sampleMode and " [PREVIEW]" or "")
				}),
				SongArtist = React.createElement("TextLabel", {
					[React.Tag] = "SongInfoArtist ofPlayer",
					Text = v7.Artist
				})
			}),
			Actions = 0
		}
		local actions = not isOverride

		if actions then
			local createElement7 = React.createElement
			local v31 = {
				[React.Tag] = "Actions ofPlayer",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				LayoutOrder = 2
			}
			local v32 = {
				List = React.createElement("UIListLayout", {
					Padding = UDim.new(0, 10),
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				ShuffleButton = React.createElement(Button, {
					[React.Tag] = "ShuffleButton",
					BackgroundTransparency = 1,
					Position = UDim2.new(1, -128, 0.5, 0),
					Size = UDim2.fromOffset(30, 30),
					AnchorPoint = Vector2.one / 2,
					Image = v2("Icon-Shuffle"),
					ImageColor3 = v20:map(function(p)
						return v("Color-Gray"):Lerp(v("Color-Active"), p)
					end),
					OnActivated = function()
						v4.SetShuffled(not v4.Shuffled)
					end
				}),
				FavoriteButton = song and not v4.SampleMode and React.createElement(FavoriteButton, {
					SongId = song
				}),
				LoopButton = 0
			}

			if song then
				song = React.createElement(Button, {
					[React.Tag] = "LoopButton",
					ImageColor3 = v19:map(function(p)
						return v("Color-Gray"):Lerp(v("Color-Active"), p)
					end),
					OnActivated = function()
						v4.SetLooped(not v4.Looped)
					end
				})
			end

			v32.LoopButton = song
			actions = createElement7("Frame", v31, v32)
		end

		v30.Actions = actions
		local v31 = {
			SongInfoContainer = createElement6("Frame", v29, v30),
			DurationSlider = 0
		}
		local durationSlider

		if v5 then
			durationSlider = React.createElement(DurationSlider, { [React.Tag] = "ofPlayer" })
		else
			durationSlider = v5
		end

		v31.DurationSlider = durationSlider
		upperBlock = createElement5("Frame", v28, v31, {
			List = React.createElement("UIListLayout", {
				Padding = UDim.new(0, 0),
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		})
	else
		upperBlock = expanded
	end

	children.UpperBlock = upperBlock

	if expanded then
		local createElement5 = React.createElement
		local v28 = { [React.Tag] = "MiddleBlockContainer" }
		local musicPlayerControls = not isOverride

		if musicPlayerControls then
			musicPlayerControls = React.createElement("Frame", {
				[React.Tag] = Util.ClassNames("MusicControlsContainer", v5 and "isFull" or nil)
			}, {
				Play = React.createElement(PlayButton, { [React.Tag] = "ofFullPlayer" }),
				Backward = React.createElement(Button, {
					[React.Tag] = "BackwardButton",
					OnActivated = v4.GoBack
				}),
				Forward = React.createElement(Button, {
					[React.Tag] = "ForwardButton",
					OnActivated = v4.GoForward
				})
			})
		end

		if stopEmote then
			stopEmote = React.createElement(TextButton, {
				[React.Tag] = "ItemInteractButton",
				Text = "STOP EMOTE",
				LayoutOrder = -1,
				OnActivated = function()
					local relicSxyz_EmoteAnimation = LocalPlayer
						and LocalPlayer:GetAttribute("RELICSxyz_EmoteAnimation")
					local emote = Emotes.GetEmoteByAnimationId(relicSxyz_EmoteAnimation)

					if emote then
						Emotes.PlayEmoteLocal(emote, v4)
					end
				end
			})
		end

		expanded = createElement5("Frame", v28, {
			MusicPlayerControls = musicPlayerControls,
			StopEmote = stopEmote,
			VolumeSlider = React.createElement(VolumeSlider, { [React.Tag] = "ofPlayer" })
		})
	end

	children.MiddleBlock = expanded
	local createElement5 = React.createElement
	local v28 = { [React.Tag] = "LowerBlockContainer" }
	local v29 = {
		SettingsButton = React.createElement(Button, {
			[React.Tag] = "SettingsButton",
			OnActivated = function()
				if state == "Settings" then
					setState(nil)
				else
					setState("Settings")
				end
			end
		}),
		QueueButton = 0
	}
	local queueButton = not isOverride

	if queueButton then
		queueButton = React.createElement(Button, {
			[React.Tag] = "QueueButton",
			OnActivated = function()
				if state == "Queue" then
					setState(nil)
				else
					setState("Queue")
				end
			end
		})
	end

	v29.QueueButton = queueButton
	children.LowerBlock = createElement5("Frame", v28, v29)
	v25.MusicPlayer = createElement2("CanvasGroup", v26, children)
	return createElement(fragment, nil, v25)
end

return PlayWidget