return {
	apply = function(parent)
		parent.Font = Enum.Font.FredokaOne
		parent.TextScaled = true
		parent.TextColor3 = Color3.fromRGB(255, 241, 205)
		local uiStroke = parent:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
		uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		local color = Color3.fromRGB(72, 47, 29)
		uiStroke.Thickness = 0.06
		uiStroke.Color = color
		uiStroke.Parent = parent
	end
}