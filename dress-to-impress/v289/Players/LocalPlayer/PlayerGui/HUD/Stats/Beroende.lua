local v = {
	script.Parent.Parent.Parent:WaitForChild("IWT"):WaitForChild("MakeupChairs"):WaitForChild("Custom"),
	script.Parent.Parent.Parent:WaitForChild("DressingBooths").Frame
}

local function Check() -- 2 equivalent calls inferred from this helper
	local count = 0

	for _, v2 in ipairs(v) do
		if v2.Visible then
			count += 1
		end
	end

	if count > 0 then
		script.Parent.Visible = false
	else
		script.Parent.Visible = true
	end
end

for _, v2 in ipairs(v) do
	v2:GetPropertyChangedSignal("Visible"):Connect(function()
		Check() -- inferred equivalent call
		delay(0.5, function()
			Check() -- inferred equivalent call
		end)
	end)
end