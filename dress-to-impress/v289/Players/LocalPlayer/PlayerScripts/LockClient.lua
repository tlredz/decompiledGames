if not workspace:GetAttribute("ServerType") then
	workspace:GetAttributeChangedSignal("ServerType"):Wait()
end

if workspace:GetAttribute("ServerType") == "Freeplay" then
end