local parent = script.Parent.Parent
local Util = require(parent.Util)
local Shared = parent.Parent.Shared
local React = require(Shared.React)
local hooks = parent.Hooks
local useClock = require(hooks.useClock)
local parent2 = script.Parent
local PillButton = require(parent2.PillButton)

local function PillButtonBar(data)
	local state, setState = React.useState(data.InitialSelection or "RECENTS")
	local textTransparency, v = React.useBinding(0)
	local ref = React.useRef(nil)
	React.useEffect(function()
		local current = ref.current

		if current and data.InitialCanvasX then
			current.CanvasPosition = Vector2.new(data.InitialCanvasX, 0)
		end
	end, {})
	useClock(30, function()
		local current = ref.current

		if current then
			local x = current.CanvasPosition.X
			v((math.clamp(x / 100, 0, 1)))

			if data.OnCanvasXChanged then
				data.OnCanvasXChanged(x)
			end
		end
	end, {})
	local count = 0
	local children = {}

	for _, _ in pairs(data.ButtonInfo) do
		count += 1
	end

	for _, info in pairs(data.ButtonInfo) do
		local title = info.Title
		local title2 = info.Title
		children[title2] = React.createElement(PillButton, {
			[React.Tag] = `is{Util.FormatTitle(title)}`,
			Info = info,
			IsSelected = state == title,
			OnClick = function()
				setState(title)
				data.OnTabSelected(title)
			end
		})
	end

	local createElement = React.createElement
	local v2 = {
		[React.Tag] = Util.ClassNames("ButtonBar", data[React.Tag])
	}
	local children2 = {
		Header = React.createElement("Frame", { [React.Tag] = "Header" }, {
			TextLabel = React.createElement("TextLabel", {
				[React.Tag] = "HeaderText",
				TextTransparency = textTransparency,
				Visible = textTransparency:map(function(p: number)
					return p < 0.999
				end)
			})
		}),
		Scrolling = 0
	}
	local createElement2 = React.createElement
	local canvasSize

	if count < 3 then
		canvasSize = UDim2.fromScale(0, 0)
	else
		canvasSize = UDim2.fromScale(1.85, 0)
	end

	children2.Scrolling = createElement2("ScrollingFrame", { CanvasSize = canvasSize, ref = ref }, children, {
		TextBuffer = React.createElement("Frame", { [React.Tag] = "TextBuffer" })
	})
	return createElement("Frame", v2, children2)
end

return PillButtonBar