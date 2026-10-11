local udim = UDim2.fromScale(0.5, 0.8)
local udim2 = UDim2.fromScale(0.5, 0.875)
script.Parent.Parent:WaitForChild("ButtonList"):GetPropertyChangedSignal("Visible"):Connect(function()
	script.Parent.Position = script.Parent.Parent.ButtonList.Visible and udim or udim2
end)