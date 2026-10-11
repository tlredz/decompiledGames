local Holder = script:FindFirstAncestor("Holder")
script.Parent:SetAttribute("UpdateLayout", 1)

if not Holder.Visible then
	Holder:GetPropertyChangedSignal("Visible"):Wait()
end

local lastTime = tick()

while task.wait(5) do
	if Holder.Visible then
		script.Parent:SetAttribute("UpdateLayout", script.Parent:GetAttribute("UpdateLayout") + 1)
	end

	if tick() - lastTime >= 60 then
		break
	end
end