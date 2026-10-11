require(script.PhotoshootStudioMain)

for _, moduleScript in pairs(script.Frames:GetChildren()) do
	if moduleScript:IsA("ModuleScript") then
		require(moduleScript)
	end
end