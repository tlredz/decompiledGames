require(script.Main)

for _, moduleScript in script.Main:GetChildren() do
	if moduleScript:IsA("ModuleScript") then
		require(moduleScript)
	end
end