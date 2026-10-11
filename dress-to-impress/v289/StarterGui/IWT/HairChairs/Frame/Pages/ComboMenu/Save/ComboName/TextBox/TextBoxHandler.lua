script.Parent:GetPropertyChangedSignal("Text"):Connect(function()
	script.Parent.UIStroke.Enabled = script.Parent.Text ~= ""
	script.Parent.TextTransparency = script.Parent.Text == "" and 0.3 or 0
end)