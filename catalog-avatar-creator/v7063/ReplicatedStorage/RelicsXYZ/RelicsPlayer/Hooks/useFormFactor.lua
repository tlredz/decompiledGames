local Shared = script:FindFirstAncestor("RelicsXYZ").Shared
local React = require(Shared.React)
local parent = script.Parent
local useSignal = require(parent.useSignal)
local useProperty = require(parent.useProperty)
local GuiService = game:GetService("GuiService")

local function useFormFactor()
	local state, setState = React.useState("Desktop")
	local v = useProperty(workspace, function(p)
		return p.CurrentCamera
	end)

	local function update() -- 1 equivalent call inferred from this helper
		if GuiService:IsTenFootInterface() then
			if state ~= "TenFoot" then
				setState("TenFoot")
			end
		else
			local v2 = v.ViewportSize.Y >= 600 and "Desktop" or "Phone"

			if state ~= v2 then
				setState(v2)
			end
		end
	end

	useSignal(v:GetPropertyChangedSignal("ViewportSize"), update)
	update() -- inferred equivalent call
	return state
end

return useFormFactor