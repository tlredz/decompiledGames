local parent = script.Parent.Parent
local Shared = parent.Parent.Shared
local components = parent.Components
local State = require(parent.State)
local Util = require(parent.Util)
local Enums = require(parent.Enums)
local React = require(Shared.React)
require(Shared.GamePasses)
local Button = require(components.Button)
local Upsell = require(components.Upsell)
local ItemPage = require(components.ItemPage)
local EmotePreview = require(components.EmotePreview)
local BoomboxPreview = require(components.BoomboxPreview)
local hooks = parent.Hooks
local useUgcSkins = require(hooks.useUgcSkins)
local useCountdown = require(hooks.useCountdown)
local useStyleSheet = require(hooks.useStyleSheet)
local useProductInfo = require(hooks.useProductInfo)
local useRelicsRotato = require(hooks.useRelicsRotato)
local useRelicsAssetInfo = require(hooks.useRelicsAssetInfo)

local function getRenderParams(gamePass, items)
	local v = nil
	local content = gamePass.Content
	local relicsAssetType = gamePass.RelicsAssetType

	if not content then
		return v
	end

	if relicsAssetType == "EMOTE" and content:IsA("Animation") then
		return {
			Widget = EmotePreview,
			Props = { Emote = content }
		}
	end

	if relicsAssetType ~= "SKIN" then
		return v
	end

	local name = content.Name
	local value = nil

	if content:IsA("IntValue") then
		value = content.Value
	elseif content:IsA("StringValue") then
		value = tonumber(content.Value:match("%d+$")) or value
	elseif content:IsA("Decal") then
		value = tonumber(content.Texture:match("%d+$")) or value
	end

	if value then
		for k, item in items do
			if item.TextureId ~= value then
				continue
			end

			name = k
			break
		end
	end

	return name and {
		Widget = BoomboxPreview,
		Props = { Skin = name }
	} or v
end

local function GamePassItem(data)
	local v = useStyleSheet("Icons", "string")
	local v2 = useStyleSheet("Palette", "Color3")
	local v3 = React.useContext(State.Context)
	local v4 = useUgcSkins()
	local gamePass = data.GamePass
	local compact = data.Compact or false
	local text, v5 = useCountdown(gamePass, gamePass.IsActive)
	local v6 = {
		RenderContext = "ItemTile",
		GamePass = gamePass,
		Type = gamePass.RelicsAssetType,
		Id = gamePass.Name
	}
	local target = {
		RenderContext = "ItemPage",
		GamePass = gamePass,
		Type = gamePass.RelicsAssetType,
		Id = gamePass.Name
	}
	local v7 = useRelicsAssetInfo(v6)
	local v8 = useRelicsAssetInfo(target)
	local v9 = getRenderParams(gamePass, v4) or v7.Render
	local product = v7.Product
	local v10 = useProductInfo(product and product.Id, product and product.InfoType)
	local v11 = useProductInfo(gamePass.ProductId, gamePass.ProductType)
	local v12 = v10 or v11
	local rotation = useRelicsRotato(v7.IconSpinStyle)
	local disabledOverlay = data.DisabledOverlay or v8.Locked or false
	local enabled = v8.Enabled

	if v8.Owned then
		disabledOverlay = false
	end

	local strokeColor

	if disabledOverlay then
		strokeColor = v2("Color-Locked")
	else
		strokeColor = v7.StrokeColor or v2("Color-White")
	end

	local v13

	if enabled then
		if disabledOverlay then
			v13 = v("Image-Locked-Background-GamePass")
		else
			v13 = Util.CoerceImage(gamePass.BackgroundImageAssetId)
				or Util.CoerceImage(data.OverrideBackgroundImage)
				or Util.CoerceImage(gamePass.ItemImageAssetId)
				or Util.CoerceImage(v7.BackgroundImage)
				or v("Image-Background-GamePass")
		end
	else
		v13 = v("Image-LockedPlaylist")
	end

	if v9 and (v9.Widget == BoomboxPreview or v9.Widget == EmotePreview) then
		local props = v9.Props

		if not props then
			props = {}
			v9.Props = props
		end

		props.SkyboxImg = v13
	end

	local countdown = gamePass.EndDate and text

	if not v5 then
		return v5
	end

	local createElement = React.createElement
	local v14 = {
		[React.Tag] = Util.ClassNames("GamepassProductButtonWrapper", data[React.Tag])
	}
	local layoutOrder

	if enabled then
		layoutOrder = data.LayoutOrder
	else
		layoutOrder = 1000 + (data.LayoutOrder or 0)
	end

	v14.LayoutOrder = layoutOrder
	v14.Size = data.Size
	v14.Position = data.Position
	v14.AnchorPoint = data.AnchorPoint
	local createElement2 = React.createElement
	local v15 = {
		[React.Tag] = Util.ClassNames(
			"GamepassProductButton",
			data[React.Tag],
			data.ColorCoded and "isColorCoded" or nil
		),
		BackgroundColor3 = strokeColor,
		OnActivated = function()
			local widget = v3.Widget

			if enabled then
				v3.SetWidget({
					HideBackground = v8.HideBackground,
					Widget = function(props)
						return React.createElement(ItemPage, {
							Size = props.Size,
							Position = props.Position,
							AnchorPoint = props.AnchorPoint,
							Locked = disabledOverlay,
							Target = target
						})
					end,
					ReturnFunc = function()
						v3.SetWidget(widget)
					end,
					ReturnText = gamePass.Name
				})
				return
			end

			local widget2 = v3.Widget
			v3.SetWidget({
				Widget = Upsell,
				ReturnText = "Collect",
				ReturnFunc = function()
					v3.SetWindowTab(Enums.WindowTab.Collect)
					v3.SetWidget(widget2)
				end
			})
			v3.SetWindowTab(Enums.WindowTab.Upsell)
		end
	}
	local showCategoryBadge = data.ShowCategoryBadge

	if showCategoryBadge then
		showCategoryBadge = React.createElement("Frame", { [React.Tag] = "CategoryContainer" }, {
			CategoryLabel = React.createElement("TextLabel", {
				[React.Tag] = "CategoryLabel",
				Text = gamePass.RelicsAssetType == "EMOTE" and "Dance" or gamePass.RelicsAssetType == "AURA" and "Aura" or gamePass.RelicsAssetType == "SKIN" and "Skin" or gamePass.RelicsAssetType == "PLAYLIST" and "Playlist" or gamePass.RelicsAssetType
			}),
			Checkmark = React.createElement("ImageLabel", {
				[React.Tag] = "CheckmarkIcon",
				Image = disabledOverlay and v("Icon-Lock") or v("Icon-Checkmark"),
				ImageTransparency = (v7.Owned or disabledOverlay) and 0 or 1
			}, {})
		})
	end

	local createElement3 = React.createElement
	local v16 = { [React.Tag] = "Design Backdrop ofGamePassItem" }
	local v17 = {
		Background = React.createElement("ImageLabel", {
			[React.Tag] = "Design Background",
			Image = v13
		}),
		Item = 0,
		Title = 0,
		Render = 0,
		DisabledOverlay = 0,
		Countdown = 0
	}
	local v18 = enabled and not v9

	if v18 then
		v18 = React.createElement("ImageLabel", {
			[React.Tag] = "Design ItemImage",
			Image = v7.Image or gamePass.ItemImageAssetId,
			Rotation = rotation
		})
	end

	v17.Item = v18
	local displayTitleOnTile = enabled and not v9 and compact and v7.DisplayTitleOnTile

	if displayTitleOnTile then
		displayTitleOnTile = React.createElement("TextLabel", {
			[React.Tag] = "Design Title",
			Text = v7.Title or ""
		})
	end

	v17.Title = displayTitleOnTile
	v17.Render = enabled and v9 and React.createElement(v9.Widget, v9.Props)
	local disabledOverlay2

	if enabled and data.DisabledOverlay then
		disabledOverlay2 = React.createElement("Frame", { [React.Tag] = "Design DisabledOverlay" }, {
			Lock = React.createElement("ImageLabel", { [React.Tag] = "LockIcon" }, {})
		}) or nil
	end

	v17.DisabledOverlay = disabledOverlay2

	if enabled then
		if countdown then
			countdown = React.createElement("Frame", {
				[React.Tag] = Util.ClassNames(
					"CountdownContainer",
					"ofGamePassItem",
					data.Vertical and "isVertical" or nil
				)
			}, {
				Icon = React.createElement("ImageLabel", { [React.Tag] = "CountdownIcon" }),
				Timer = React.createElement("TextLabel", {
					[React.Tag] = "ElapsedText",
					Text = text
				})
			})
		end
	else
		countdown = enabled
	end

	v17.Countdown = countdown
	local v19 = {
		CategoryBadge = showCategoryBadge,
		Backdrop = createElement3("CanvasGroup", v16, v17),
		Title = 0,
		Price = 0
	}
	local title = enabled and not compact

	if title then
		title = React.createElement("TextLabel", {
			[React.Tag] = "TitleHeading",
			Text = (v7.Title or gamePass.Name):upper()
		}, {})
	end

	v19.Title = title
	local price = enabled and not compact

	if price then
		price = React.createElement("TextLabel", {
			[React.Tag] = Util.ClassNames("PriceHeading"),
			Text = string.format(utf8.char(57346) .. "%s", v12 and tostring(v12.PriceInRobux or "...") or "...")
		})
	end

	v19.Price = price
	return (createElement("Frame", v14, {
		Button = createElement2(Button, v15, v19)
	}))
end

return GamePassItem