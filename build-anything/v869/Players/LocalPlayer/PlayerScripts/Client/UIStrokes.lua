local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local PlayerGui = Players.LocalPlayer.PlayerGui
local CurrentCamera = workspace.CurrentCamera
local UIStrokes = {
	Registered = {},
	New = function(uiStroke)
		local object = setmetatable({}, { __index = uiStroke })
		object.UIStroke = uiStroke
		object.UIStroke:SetAttribute("BaseThickness", object.UIStroke.Thickness)

		function object.UpdateStroke()
			local baseThickness = uiStroke:GetAttribute("BaseThickness") or 1
			uiStroke.Thickness = baseThickness * CurrentCamera.ViewportSize.X / 1920
		end

		return object
	end
}

function UIStrokes.Init()
	local function RegisterStroke(uiStroke) -- 1 equivalent call inferred from this helper
		if not uiStroke:IsA("UIStroke") or UIStrokes.Registered[uiStroke] then
			return
		end

		UIStrokes.Registered[uiStroke] = UIStrokes.New(uiStroke)
		UIStrokes.Registered[uiStroke].UpdateStroke()
	end

	for _, descendant in PlayerGui:GetDescendants() do
		RegisterStroke(descendant) -- inferred equivalent call
	end

	PlayerGui.DescendantAdded:Connect(RegisterStroke)
	RunService.RenderStepped:Connect(function()
		for _, v in UIStrokes.Registered do
			v.UpdateStroke()
		end
	end)
end

return UIStrokes