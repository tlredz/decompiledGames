for _, moduleScript in pairs(script:GetChildren()) do
	if moduleScript:IsA("ModuleScript") then
		require(moduleScript)
	end
end