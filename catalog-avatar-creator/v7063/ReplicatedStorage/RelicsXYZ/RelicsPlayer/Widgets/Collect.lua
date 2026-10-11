local parent = script.Parent.Parent
local Shared = parent.Parent.Shared
local Enums = require(parent.Enums)
local State = require(parent.State)
local Util = require(parent.Util)
local React = require(Shared.React)
local Bundles = require(Shared.Bundles)
local Promise = require(Shared.Promise)
local Ownership = require(Shared.Ownership)
require(Shared.GamePasses)
local Marketplace = require(Shared.Marketplace)
local components = parent.Components
local Button = require(components.Button)
local TextButton = require(components.TextButton)
local CollectFlow = require(components.CollectFlow)
local BoomboxPreview = require(components.BoomboxPreview)
local EmotePreview = require(components.EmotePreview)
local GamePassItem = require(components.GamePassItem)
local SongList = require(components.SongList)
local Upsell = require(components.Upsell)
local hooks = parent.Hooks
local useClock = require(hooks.useClock)
local useOwnership = require(hooks.useOwnership)
local usePlaylists = require(hooks.usePlaylists)
local useGamePasses = require(hooks.useGamePasses)
local useStyleSheet = require(hooks.useStyleSheet)
local useActiveBundle = require(hooks.useActiveBundle)
local v = {}
local v2 = utf8.char(57346)

function v.Auras(props)
	local v3 = useStyleSheet("Palette", "Color3")
	local v4 = useStyleSheet("Icons", "string")
	local v5 = useGamePasses({ AssetType = "AURA", Featured = true })
	local v6 = React.useContext(State.Context)

	if not v6.Features.Auras then
		v6.WidgetReturn()
		return nil
	end

	local v7 = false
	local nodes = {}

	for _, gamePass in v5 do
		if not gamePass.IsActive or v7 then
			continue
		end

		table.insert(nodes, { Type = "GamePass", GamePass = gamePass, NoStencil = true })
		break
	end

	local v8 = {
		Title = "BUY AURAS",
		Type = "FlowItem",
		Image = v4("$Image-CollectButton-BuyAuras"),
		ForegroundImage = v4("$Image-CollectButton-BuyAurasForeground"),
		ForegroundImageScale = 0.9,
		StrokeColor = Color3.fromHex("#68C2B3"),
		Widget = require(components.GridAuras),
		BackgroundColor = v3("Color-Collection-Auras")
	}
	table.insert(nodes, v8)
	local flag = true

	for _, gamePass in v5 do
		if not (gamePass.IsActive and gamePass.RelicsAssetType == "AURA") then
			continue
		end

		if flag then
			flag = false
		else
			table.insert(nodes, { Type = "GamePass", GamePass = gamePass, NoStencil = true })
		end
	end

	local v9 = {
		Title = "ROLL FOR AURAS",
		Type = "FlowItem",
		Image = v4("$Image-CollectButton-RollAuras"),
		ForegroundImage = v4("$Image-CollectButton-RollAurasForeground"),
		ForegroundImageScale = 0.6,
		StrokeColor = Color3.fromHex("#68C2B3"),
		Widget = require(components.RollForAuras),
		BackgroundColor = v3("Color-Collection-Auras")
	}
	table.insert(nodes, v9)
	return React.createElement(CollectFlow, {
		[React.Tag] = "ofStartCollectPage ofCollectFlow ofPlaylistsFlow",
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Nodes = nodes
	})
end

function v.Cosmetics(props)
	local v3 = useStyleSheet("Palette", "Color3")
	local v4 = useStyleSheet("Icons", "string")
	local v5 = useGamePasses({ AssetType = "SKIN", Featured = true })
	local v6 = React.useContext(State.Context)

	if not v6.Features.Skins then
		v6.WidgetReturn()
		return nil
	end

	local v7 = {}
	local nodes = {}

	for _, v8 in v5 do
		if v8.IsActive and v8.RelicsAssetType == "SKIN" then
			table.insert(v7, v8)
		end
	end

	table.sort(v7, function(a, b)
		local sortOrder = tonumber(a.SortOrder) or 1e999
		local sortOrder2 = tonumber(b.SortOrder) or 1e999

		if sortOrder ~= sortOrder2 then
			return sortOrder < sortOrder2
		end

		local v8 = not a.StartDate and 0 or a.StartDate.UnixTimestamp or 0
		local v9 = not b.StartDate and 0 or b.StartDate.UnixTimestamp or 0

		if v8 == v9 then
			return (a.Name or "") < (b.Name or "")
		end

		return v9 < v8
	end)
	local count = #v7

	if count >= 1 then
		table.insert(nodes, {
			Type = "GamePass",
			GamePass = v7[1],
			OverrideBackgroundImage = v4("Image-CategoryBackgrounds-SkinsDropdown")
		})
	end

	local v8 = {
		Title = "BUY SKINS",
		Type = "FlowItem",
		GamePass = v7[2],
		Image = v4("$Image-CollectButton-BuySkins"),
		StrokeColor = Color3.fromHex("#7B19DB"),
		Render = function(props2)
			local createElement = React.createElement
			local skin

			if v7[2] then
				skin = v7[2].Name
			end

			return createElement(BoomboxPreview, {
				Skin = skin,
				Size = props2.Size,
				Position = props2.Position,
				AnchorPoint = props2.AnchorPoint,
				ViewportScale = 0.75
			})
		end,
		Widget = require(components.GridSkins),
		BackgroundColor = v3("Color-Collection-Cosmetics")
	}
	table.insert(nodes, v8)

	if count > 2 then
		for i = 3, count do
			table.insert(nodes, {
				Type = "GamePass",
				GamePass = v7[i],
				OverrideBackgroundImage = v4("Image-CategoryBackground-SkinsDropdown")
			})
		end
	end

	return React.createElement("Frame", { [React.Tag] = "StartCollectCosmeticsContainer" }, {
		Cosmetics = React.createElement(CollectFlow, {
			[React.Tag] = "ofStartCollectPage ofCollectFlow ofPlaylistsFlow",
			Size = props.Size,
			Position = props.Position,
			AnchorPoint = props.AnchorPoint,
			Nodes = nodes
		})
	})
end

function v.Playlists(_)
	local v3 = React.useContext(State.Context)
	local v4 = v3.Status == Enums.UserStatus.BoomboxPurchased
	local v5 = useStyleSheet("Palette", "Color3")
	local features = v3.Features
	local v6 = usePlaylists()
	local v7 = useGamePasses({ AssetType = "PLAYLIST" })
	local v8 = v3.Status == Enums.UserStatus.BoomboxPurchased
	local nodes = {}

	for _, playlist in v6 do
		local sortPrioritiesById = {}
		local songs = {}

		for _, song in playlist.Songs do
			sortPrioritiesById[song.Id] = song.SortPriority or 1e999
			table.insert(songs, { Id = song.Id, PlaylistName = playlist.Name })
		end

		table.sort(songs, function(a, b)
			return sortPrioritiesById[a.Id] < sortPrioritiesById[b.Id]
		end)
		local productId = playlist.ProductId
		local gamePass = nil

		for _, v9 in v7 do
			if not (v9.RelicsAssetType == "PLAYLIST" and (v9.Id == playlist.LimitedInfo or productId and v9.ProductId == productId or v9.Name:lower() == playlist.Name:lower())) then
				continue
			end

			gamePass = v9
			break
		end

		if gamePass then
			if v8 then
				table.insert(nodes, {
					Type = "GamePass",
					GamePass = gamePass,
					NoStencil = true,
					ColorCoded = true
				})
			end
		else
			local productId2 = playlist.ProductId

			if not productId2 or not (productId2 > 0) or v8 then
				v4 = playlist.IsIncluded and v8 and true or v4
				local v9 = playlist
				local v10 = {
					Type = "FlowItem",
					Image = playlist.Image,
					Title = playlist.Name:upper(),
					StrokeColor = v5("Color-Collection-Playlists"),
					NoTextStroke = true,
					Playlist = playlist,
					Widget = function()
						local isFree = v9.IsFree
						local isIncluded = v9.IsIncluded
						local v10 = React.useContext(State.Context).Status == Enums.UserStatus.BoomboxPurchased
						return React.createElement(SongList, {
							Songs = songs,
							SampleMode = not (v4 or isFree or isIncluded and v10)
						})
					end
				}

				if playlist.IsFree then
					table.insert(nodes, 1, v10)
				else
					table.insert(nodes, v10)
				end
			end
		end
	end

	if not features.Playlists then
		v3.WidgetReturn()
		return nil
	end

	local createElement = React.createElement
	local v9 = { [React.Tag] = "StartCollectPlaylistsContainer" }
	local upsell

	if not v4 then
		upsell = React.createElement(Upsell, { [React.Tag] = "ofStartCollectPage ofPlaylistsFlow" }, {})
	end

	return createElement("Frame", v9, {
		Upsell = upsell,
		Playlists = React.createElement(CollectFlow, {
			[React.Tag] = Util.ClassNames("ofStartCollectPage", "ofCollectFlow", "ofPlaylistsFlow", "isCollectPlaylist"),
			Nodes = nodes,
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			FillDirection = Enum.FillDirection.Horizontal,
			Position = UDim2.fromScale(0.5, 0.5),
			LayoutOrder = 1
		})
	})
end

function v.Dances(props)
	local v3 = useStyleSheet("Palette", "Color3")
	local v4 = useStyleSheet("Icons", "string")
	local v5 = React.useContext(State.Context)
	local features = v5.Features
	local v6 = useGamePasses({ AssetType = "EMOTE", Featured = true })

	if not features.Emotes then
		v5.WidgetReturn()
		return nil
	end

	local v7 = {}
	local nodes = {}

	for _, v8 in v6 do
		table.insert(v7, v8)
	end

	if #v7 >= 1 then
		table.insert(nodes, {
			Type = "GamePass",
			GamePass = v7[1],
			OverrideBackgroundImage = v4("Image-CategoryBackground-DancesFirst"),
			NoStencil = true,
			ColorCoded = true,
			ColorCodedPadding = 0.08
		})
	end

	local v8 = {
		Type = "FlowItem",
		Title = "BUY DANCES",
		Image = v4("$Image-CollectButton-BuyDances"),
		BackgroundColor = v3("Color-Collection-Dances"),
		StrokeThickness = 3,
		StrokeColor = Color3.fromHex("#FA4AF8"),
		Render = function(props2)
			local createElement = React.createElement
			local emote

			if v7[2] then
				emote = v7[2].Content
			end

			return createElement(EmotePreview, {
				Emote = emote,
				Size = props2.Size,
				Position = props2.Position,
				AnchorPoint = props2.AnchorPoint,
				ViewportScale = 0.75
			})
		end,
		Widget = require(components.GridEmotes)
	}
	table.insert(nodes, v8)

	for i = 3, #v7 do
		table.insert(nodes, {
			Type = "GamePass",
			GamePass = v7[i],
			OverrideBackgroundImage = v4("Image-CategoryBackground-DancesDefault"),
			NoStencil = true,
			ColorCoded = true,
			ColorCodedPadding = 0.08
		})
	end

	return React.createElement(CollectFlow, {
		[React.Tag] = "ofStartCollectPage ofCollectFlow ofPlaylistsFlow",
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Nodes = nodes
	})
end

local function CollectPage(props)
	local v3 = React.useContext(State.Context)
	return React.createElement(React.Fragment, {}, {
		Header = React.createElement(Button, {
			[React.Tag] = "CollectHeaderButton",
			OnActivated = function()
				v3.SetWidget(props.Return)
			end,
			HoverScale = 1.01,
			PressScale = 0.99
		}, {
			Back = React.createElement("ImageLabel", { [React.Tag] = "BackIcon" }, {
				Text = React.createElement("TextLabel", { Text = props.Header })
			})
		}),
		Body = React.createElement(props.Body, {
			[React.Tag] = "ofStartCollectPage",
			Size = UDim2.fromScale(1, 0.8),
			Position = UDim2.fromScale(0, 0.2),
			AnchorPoint = Vector2.zero
		})
	})
end

local function BundleBody(props)
	local v3 = useStyleSheet("Icons", "string")
	local bundleItems = props.BundleItems
	local assetId = props.AssetId
	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(0)
	local state3, setState3 = React.useState()
	React.useEffect(function()
		if assetId then
			local v4 = Marketplace.GetProductInfo(assetId, Enum.InfoType.Asset, true):andThen(setState3)
			return function()
				v4:cancel()
			end
		else
			setState3(nil)
		end
	end, { assetId })
	local children = {}
	local productInfos = {}

	for i = 1, #bundleItems do
		local bundleItem = bundleItems[i]
		local overrideBackgroundImage = nil

		if bundleItem.RelicsAssetType == "SKIN" then
			overrideBackgroundImage = v3("Image-CategoryBackground-SkinsCollect")
		elseif bundleItem.RelicsAssetType ~= "AURAS" and bundleItem.RelicsAssetType ~= "PLAYLIST" then
			overrideBackgroundImage = v3("Image-CategoryBackground-FeaturedSecond")

			if i == 1 then
				overrideBackgroundImage = v3("Image-CategoryBackground-FeaturedFirst")
			elseif i == 2 then
				overrideBackgroundImage = v3("Image-CategoryBackground-FeaturedSecond")
			end
		end

		local productId = bundleItem.ProductId
		local productType = bundleItem.ProductType
		local productInfo = Marketplace.GetProductInfo(productId, productType, true)
		local id = bundleItem.Id
		children[id] = React.createElement(GamePassItem, {
			[React.Tag] = "ofCollectPage",
			GamePass = bundleItem,
			LayoutOrder = i,
			Compact = false,
			Vertical = true,
			ShowCategoryBadge = true,
			OverrideBackgroundImage = overrideBackgroundImage,
			ColorCoded = true
		})
		table.insert(productInfos, productInfo)
	end

	React.useEffect(function()
		local v4 = Promise.allSettled(productInfos):andThen(function()
			local total = 0
			local count = 0

			for _, v4 in productInfos do
				local v5, v6 = v4:await()

				if not v5 then
					continue
				end

				total += v6.PriceInRobux
				count += 1
			end

			setState(total)
			setState2(count)
		end)
		return function()
			v4:cancel()
		end
	end, { bundleItems })
	local textColor, v4 = React.useBinding(Color3.new(1, 0, 0))
	local priceInRobux = state3 and state3.PriceInRobux or 0
	local v5 = priceInRobux > 0 and priceInRobux or "..."
	local v6 = (not (state > 0) or #bundleItems ~= state2 or not state) and "..." or state
	local text = (v6 == "..." or v5 == "...") and "<font color=\"#7F7F7F\">(Loading Price...)</font>"
		or `<s><font color="#7F7F7F">{v2}{v6}</font></s> {v2}{v5}`
	useClock(30, function()
		local v7 = os.clock() / 2
		v4((Color3.fromHSV(v7 % 1, 1, 1)))
	end)
	local createElement = React.createElement
	local v7 = {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = 1
	}
	local assetId2 = props.AssetId

	if assetId2 then
		assetId2 = React.createElement("Folder", {}, {
			SafeZone = React.createElement("Frame", { [React.Tag] = "CollectHeaderSafeZone" }, {
				Discount = React.createElement("TextLabel", {
					Text = text,
					TextColor3 = textColor,
					[React.Tag] = "CollectHeaderDiscountLabel"
				}),
				BuyButton = React.createElement(Button, {
					[React.Tag] = "UpsellBuyButton",
					Size = UDim2.fromScale(0.75, 0.3),
					OnActivated = function()
						Marketplace.PromptPurchase(props.AssetId)
					end
				}, {
					Text = React.createElement("TextLabel", {
						Text = "BUY",
						[React.Tag] = "UpsellBuyButtonLabel"
					})
				})
			})
		})
	end

	return createElement("Frame", v7, children, {
		NoList = assetId2,
		List = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8)
		}),
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8)
		})
	})
end

local function Collect(_)
	local v3 = useStyleSheet("Icons", "string")
	local v4 = React.useContext(State.Context)
	local v5 = useGamePasses()
	local widget = v4.Widget
	local context = widget and widget.Context
	local textColor, v6 = React.useBinding(Color3.fromHSV(1, 1, 1))
	local v7 = usePlaylists({ IncludeInactiveUnowned = true })
	local state, setState = React.useState({})
	local features = v4.Features
	React.useEffect(function()
		local v8 = {}

		if features.Emotes then
			table.insert(v8, "Dances")
		end

		if features.Playlists then
			table.insert(v8, "Playlists")
		end

		if features.Skins then
			table.insert(v8, "Cosmetics")
		end

		if features.Auras then
			table.insert(v8, "Auras")
		end

		setState(v8)
	end, { features })
	local children = {}
	local children2 = {}
	local v8 = useActiveBundle()
	local v9 = useGamePasses()
	local v10 = React.useMemo(function()
		local result = {}

		for _, v10 in v9 do
			result[v10.ProductId] = v10
		end

		return result
	end, { v9 })
	local v11 = React.useMemo(function()
		if v8 then
			return v8.Type == "LastItemLocked"
		end

		return false
	end, { v8 })
	useClock(30, function()
		local v12 = os.clock() / 2 % 1
		v6(Color3.fromHSV(v12, 1, 1))
	end)
	local v12 = React.useCallback(function(p)
		if not p then
			return {}
		end

		local clone = table.clone(p.Items)
		table.sort(clone, function(a, b)
			return (a.Sort or 1e999) < (b.Sort or 1e999)
		end)
		local assetId = p.AssetId
		local result = {}

		for _, v12 in ipairs(clone) do
			local assetId2 = Bundles.ResolveAssetId(v12)
			local id = assetId2 and assetId2.Id

			if id == assetId then
				continue
			end

			local v13 = assetId2 and v10[id]

			if not v13 then
				continue
			end

			local relicsAssetType = v13.RelicsAssetType
			local auras

			if relicsAssetType == "AURA" then
				auras = features.Auras
			elseif relicsAssetType == "SKIN" then
				auras = features.Skins
			elseif relicsAssetType == "EMOTE" then
				auras = features.Emotes
			else
				auras = relicsAssetType ~= "PLAYLIST" or features.Playlists
			end

			if auras then
				table.insert(result, v13)
			end
		end

		local v12 = v10[p.AssetId]

		if v12 then
			table.insert(result, v12)
		end

		return result
	end, { v10, features })
	local bundleItems = React.useMemo(function()
		return v12(v8)
	end, { v8, v10, features })
	local assetId

	if v8 then
		assetId = v8.AssetId or nil
	else
		assetId = nil
	end

	local v13 = React.useMemo(function()
		local result = {}
		local v13 = {}
		local v14 = {}

		if v8 then
			local v15 = v12(v8)

			for _, v16 in v15 do
				v14[v16.ProductId] = true
			end
		end

		local v15 = {}

		for _, v16 in v5 do
			if
				v16.IsActive == false
				or v14[v16.ProductId]
				or not (not assetId or v16.ProductId ~= assetId)
				or not v16.IsFeatured
			then
				continue
			end

			local relicsAssetType = v16.RelicsAssetType
			local playlists = relicsAssetType == "PLAYLIST" and features.Playlists
				or relicsAssetType == "EMOTE" and features.Emotes
				or relicsAssetType == "AURA" and features.Auras

			if not playlists then
				if relicsAssetType == "SKIN" then
					playlists = features.Skins
				else
					playlists = false
				end
			end

			if playlists then
				table.insert(v15, v16)
			end
		end

		table.sort(v15, function(a, b)
			return (a.SortOrder or 0) < (b.SortOrder or 0)
		end)

		for _, v16 in v15 do
			table.insert(result, v16)
			v13[v16.ProductId] = true
		end

		if not v8 then
			return result
		end

		local v16 = v12(v8)

		for _, v17 in v16 do
			if v17.ProductId == assetId or not v17.IsFeatured or v13[v17.ProductId] then
				continue
			end

			table.insert(result, v17)
			v13[v17.ProductId] = true
		end

		return result
	end, { features, v5, v8, v10, assetId })
	local v14 = React.useMemo(function()
		local records = {}

		for _, v14 in bundleItems do
			Ownership.Get(v14, records, v14.Id)
		end

		return { Records = records, AutoOwnedCount = 0 }
	end, { bundleItems, v7 })
	local count = #bundleItems
	local count2 = #v13
	local body = React.useCallback(function(props, _)
		local createElement = React.createElement
		local v15 = {
			Size = props.Size,
			Position = props.Position,
			AnchorPoint = props.AnchorPoint,
			AssetId = 0,
			BundleItems = 0
		}
		local assetId2

		if not v11 then
			assetId2 = assetId
		end

		v15.AssetId = assetId2
		v15.BundleItems = bundleItems
		return createElement(BundleBody, v15)
	end, { bundleItems })

	for k, gamePass in v13 do
		local overrideBackgroundImage = nil
		local disabledOverlay = assetId and gamePass.ProductId == assetId

		if disabledOverlay then
			overrideBackgroundImage = "rbxassetid://132855273143799"
		elseif gamePass.RelicsAssetType == "SKIN" then
			overrideBackgroundImage = v3("Image-CategoryBackground-SkinsCollect")
		elseif gamePass.RelicsAssetType == "EMOTE" then
			overrideBackgroundImage = v3("Image-CategoryBackground-FeaturedSecond")

			if k == 1 then
				overrideBackgroundImage = v3("Image-CategoryBackground-FeaturedFirst")
			elseif k == 2 then
				overrideBackgroundImage = v3("Image-CategoryBackground-FeaturedSecond")
			end
		end

		local v15 = "Item" .. tostring(k)
		children2[v15] = React.createElement(GamePassItem, {
			[React.Tag] = "ofCollectPage",
			GamePass = gamePass,
			LayoutOrder = k,
			Compact = count2 > 4,
			NoStencil = true,
			ColorCoded = true,
			OverrideBackgroundImage = overrideBackgroundImage,
			ColorCodedPadding = 0.125,
			DisabledOverlay = disabledOverlay
		})
	end

	local _, v15 = useOwnership(v14.Records)
	local v16 = v15 + v14.AutoOwnedCount

	for k, text in pairs(state) do
		local createElement = React.createElement
		local v17 = {
			[React.Tag] = Util.ClassNames("StartCollectingButton", `is{text}`),
			Text = text,
			LayoutOrder = k,
			HoverScale = 1.025,
			PressScale = 0.9,
			Flex = { FlexMode = Enum.UIFlexMode.Fill }
		}
		local v18 = text

		function v17.OnActivated()
			local v19 = assert(v4.Widget)
			local body2 = v[v18]

			if body2 then
				v4.SetWidget({
					ReturnFunc = function()
						v4.SetWidget(v19)
					end,
					Widget = function()
						return React.createElement(CollectPage, {
							Header = `COLLECT {v18:upper()}`,
							Return = v19,
							Body = body2
						})
					end
				})
			else
				warn("[RelicsPlayer] No widget found for collection:", v18)
			end
		end

		children[text] = createElement(TextButton, v17)
	end

	local collected

	if v8 == nil then
		collected = false
	else
		collected = count > 0
	end

	local items = count2 > 0
	local itemHeader = collected or items
	local onActivated = React.useCallback(function()
		local v17 = assert(v4.Widget)
		local name = v8 and v8.Name or "FEATURE BUNDLE"

		if v17.Context == "OpenBundle" then
			v17.Context = nil
		end

		v4.SetWidget({
			ReturnFunc = function()
				v4.SetWidget(v17)
			end,
			Widget = function()
				return React.createElement(CollectPage, {
					Header = name:upper(),
					Return = v17,
					Body = body
				})
			end
		})
	end, { v4, v8, body })

	if context == "OpenBundle" and v8 then
		onActivated()
	elseif v[context] then
		local v17 = assert(v4.Widget)
		local body2 = v[context]
		v4.SetWidget({
			ReturnFunc = function()
				v4.SetWidget(v17)
			end,
			Widget = function()
				return React.createElement(CollectPage, {
					Header = `COLLECT {context:upper()}`,
					Return = v17,
					Body = body2
				})
			end
		})
		v17.Context = nil
	end

	local createElement = React.createElement
	local v17 = { [React.Tag] = "CollectPageContainer" }
	local children3 = {
		StartCollecting = React.createElement("TextLabel", { [React.Tag] = "StartCollectingHeader" }),
		CategoryButtons = React.createElement("Frame", {
			[React.Tag] = Util.ClassNames(
				"StartCollectingButtonsContainer",
				#state > 2 and "isVertical" or "isHorizonal"
			)
		}, children),
		ItemHeader = 0,
		Items = 0
	}

	if itemHeader then
		local createElement2 = React.createElement
		local v18 = { [React.Tag] = "FeaturedItemsHeader" }

		if collected then
			collected = React.createElement(
				Button,
				{
					[React.Tag] = "ItemsCollectedButton",
					OnActivated = onActivated,
					HoverScale = 1.02,
					PressScale = 0.98
				},
				{
					Text = React.createElement("TextLabel", {
						Text = "<b>" .. (v8 and v8.Name:upper() or "FEATURE BUNDLE") .. "</b> >" .. (not v11 and "" or `\n<font size="8">({v16}/{count} COLLECTED)      </font>`),
						RichText = true,
						TextColor3 = textColor
					})
				}
			)
		end

		itemHeader = createElement2("TextLabel", v18, { Collected = collected })
	end

	children3.ItemHeader = itemHeader

	if items then
		items = React.createElement("Frame", { [React.Tag] = "FeaturedItemsButtonsContainer" }, children2)
	end

	children3.Items = items
	return createElement("Frame", v17, children3)
end

return Collect