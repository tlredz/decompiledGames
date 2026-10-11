local Shared = script:FindFirstAncestor("RelicsXYZ").Shared
local React = require(Shared.React)

local function useScaler(instance, value: number?)
	local state, setState = React.useState(nil)
	local v = value or 720
	local state2, setState2 = React.useState(0)
	React.useEffect(function()
		if not instance then
			return
		end

		local function onAncestryChanged() -- 1 equivalent call inferred from this helper
			local parent = instance.Parent

			if parent and parent:IsA("GuiObject") then
				setState(parent)
			else
				setState(nil)
			end
		end

		local ancestryChangedConnection = instance.AncestryChanged:Connect(onAncestryChanged)
		onAncestryChanged() -- inferred equivalent call
		return function()
			ancestryChangedConnection:Disconnect()
		end
	end, { instance })
	React.useEffect(function()
		if not state then
			return
		end

		local function updateScale() -- 1 equivalent call inferred from this helper
			local absoluteSize = state.AbsoluteSize
			local x = absoluteSize.X
			local y = absoluteSize.Y
			local v2 = 1 / v
			local v3

			if y < x then
				v3 = v2 * y
			else
				v3 = v2 * x
			end

			setState2(v3)
		end

		updateScale() -- inferred equivalent call
		local absoluteSizeChangedConnection = state:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateScale)
		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { v, state })
	return state2
end

return useScaler