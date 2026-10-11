local Selection = game:GetService("Selection")
local Shared = script.Parent.Parent.Parent.Parent.Shared
local React = require(Shared.React)

local function DevNodeIdentifier(p)
	local state, setState = React.useState(nil)
	React.useEffect(function()
		local selectionChangedConnection = Selection.SelectionChanged:Connect(function()
			local v = Selection:Get()

			for _, v2 in v do
				if v2 and p.ValidateSelection(v2) then
					setState(v)
				end
			end
		end)
		return function()
			selectionChangedConnection:Disconnect()
		end
	end, {})

	if not state then
		return state
	end

	local createElement = React.createElement
	local v = {
		AnchorPoint = Vector2.new(1, 1),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = Color3.fromRGB(206, 254, 255),
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		Position = UDim2.new(1, 0, 0, -5),
		Text = "Identify Node",
		TextColor3 = Color3.new(1, 1, 1),
		TextWrapped = true
	}
	local v2 = state

	v[React.Event.Activated] = function()
		print(p.GetId(v2))
	end

	state = createElement("TextButton", v, {
		UIPadding = React.createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 2),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 2),
			PaddingTop = UDim.new(0, 2)
		})
	})
	return state
end

return DevNodeIdentifier