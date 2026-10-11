local v = {
	script.Parent.Parent.Parent:WaitForChild("Color Window"),
	script.Parent.Parent.Parent:WaitForChild("IWT"):WaitForChild("TanningBooths"):WaitForChild("Frame"),
	script.Parent.Parent.Parent:WaitForChild("IWT"):WaitForChild("MakeupChairs"):WaitForChild("Classic"),
	script.Parent.Parent.Parent:WaitForChild("IWT"):WaitForChild("HairChairs"):WaitForChild("Frame")
}

local function Check()
	local count = 0

	for _, screenGui in ipairs(v) do
		if screenGui:IsA("ScreenGui") then
			if screenGui.Enabled then
				count += 1
			end
		elseif screenGui.Visible then
			count += 1
		end
	end

	if count > 0 then
		script.Parent.Visible = false
	else
		script.Parent.Visible = true
	end
end

for _, screenGui in ipairs(v) do
	screenGui:GetPropertyChangedSignal(screenGui:IsA("ScreenGui") and "Enabled" or "Visible"):Connect(function()
		Check()
		delay(0.5, function()
			Check()
		end)
	end)
end