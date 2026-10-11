local parent = script.Parent.Parent
local Shared = parent.Parent.Shared
require(Shared.GamePasses)
local components = parent.Components
local Button = require(components.Button)
local ItemPage = require(components.ItemPage)
local EmotePreview = require(components.EmotePreview)
local BoomboxPreview = require(components.BoomboxPreview)
local Util = require(parent.Util)
local State = require(parent.State)
local React = require(Shared.React)
local hooks = parent.Hooks
local useSpring = require(hooks.useSpring)
local useRelicsAssetInfo = require(hooks.useRelicsAssetInfo)

local function ItemTile(data)
	local target = data.Target
	local target2 = type(target) == "table" and {
			RenderContext = "ItemPage",
			Type = target.Type,
			Id = target.Id
		}
		or target
	local v = useRelicsAssetInfo(target2)
	local v2 = useRelicsAssetInfo(target)
	local v3 = React.useContext(State.Context)
	local state, setState = React.useState(false)
	local v4, v5 = React.useBinding(1)
	local v6 = useSpring(v4, { tension = 200, friction = 20 })
	local owned = v2.Owned
	local locked = v2.Locked

	if owned then
		locked = false
	end

	local image = v2.Image or ""
	local overrideBackgroundImage = data.OverrideBackgroundImage or v2.BackgroundImage
	local overrideStrokeColor = data.OverrideStrokeColor or v2.StrokeColor
	local overrideGlowImage = data.OverrideGlowImage

	if overrideGlowImage then
		overrideBackgroundImage = nil
		overrideStrokeColor = nil
	end

	local coerceImage = Util.CoerceImage(overrideBackgroundImage)
	v5(state and 0 or 1)
	local v7 = React.useCallback(function(p)
		if not p then
			return nil
		end

		local props = p.Props
			or {
				Size = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				ZIndex = 0
			}

		if coerceImage and (p.Widget == BoomboxPreview or p.Widget == EmotePreview) then
			props = table.clone(props)
			props.SkyboxImg = coerceImage
		end

		return React.createElement(p.Widget, props)
	end, { coerceImage })
	local onActivated = React.useCallback(function()
		local widget = v3.Widget
		v3.SetWidget({
			HideBackground = v.HideBackground,
			ReturnText = v2.Title,
			ReturnFunc = function()
				v3.SetWidget(widget)
			end,
			Widget = function(props)
				return React.createElement(ItemPage, {
					Size = props.Size,
					Position = props.Position,
					AnchorPoint = props.AnchorPoint,
					ZIndex = props.ZIndex,
					Locked = v.Locked,
					Target = target2
				})
			end
		})
	end, { v2, v, target2 })
	local createElement = React.createElement
	local v8 = {
		[React.Tag] = Util.ClassNames("PurchaseableItem", data[React.Tag]),
		LayoutOrder = data.LayoutOrder,
		OnActivated = onActivated,
		HoverScale = 1.05,
		PressScale = 0.95,
		OnHoverStart = function()
			setState(true)
		end,
		OnHoverEnd = function()
			setState(false)
		end
	}

	if overrideGlowImage then
		overrideGlowImage = React.createElement("ImageLabel", {
			[React.Tag] = "GlowImage",
			Image = overrideGlowImage
		})
	end

	if overrideBackgroundImage then
		overrideBackgroundImage = React.createElement("ImageLabel", {
			[React.Tag] = "BackgroundImage",
			Image = overrideBackgroundImage
		})
	end

	local children = {
		GlowImage = overrideGlowImage,
		BackgroundImage = overrideBackgroundImage,
		Title = React.createElement("TextLabel", {
			[React.Tag] = "ItemTitleHeading",
			TextStrokeTransparency = v6,
			TextTransparency = v6,
			Size = v6:map(function(p: number)
				local v9 = (1 - p) / 2
				return UDim2.fromScale(v9, v9)
			end),
			Visible = v6:map(function(p: number)
				return p < 1
			end),
			Text = v2.Title,
			TextScaled = true,
			ZIndex = 100
		}),
		Image = 0,
		ButtonLabel = 0
	}
	local createElement2 = React.createElement
	local v9 = {
		[React.Tag] = "ItemImage",
		LayoutOrder = data.LayoutOrder,
		BackgroundColor3 = overrideStrokeColor,
		Image = image
	}

	if overrideStrokeColor then
		overrideStrokeColor = React.createElement("UIStroke", {
			[React.Tag] = "UIStroke",
			Color = overrideStrokeColor
		})
	end

	if owned then
		owned = React.createElement("Frame", { [React.Tag] = "Unlocked" }, {
			Checkmark = React.createElement("TextLabel", {})
		})
	end

	local createElement3 = React.createElement
	local fragment = React.Fragment
	local v10 = { OverrideRender = v7(data.OverrideRender), DefaultRender = 0 }
	local defaultRender

	if not data.OverrideRender then
		defaultRender = v7(v2.Render)
	end

	v10.DefaultRender = defaultRender
	children.Image = createElement2("ImageLabel", v9, {
		Stroke = overrideStrokeColor,
		Unlocked = owned,
		Render = createElement3(fragment, nil, v10)
	})
	children.ButtonLabel = React.createElement("Frame", { [React.Tag] = "ButtonLabel" }, {
		Text = React.createElement("TextLabel", {
			Text = locked and "[LOCKED]" or v2.Product and not v2.Owned and "BUY" or "VIEW"
		})
	})
	return createElement(Button, v8, children)
end

return ItemTile