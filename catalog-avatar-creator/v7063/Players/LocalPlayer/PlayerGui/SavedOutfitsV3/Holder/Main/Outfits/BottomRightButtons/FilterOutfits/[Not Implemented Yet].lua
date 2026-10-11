local parent = script.Parent
local RunService = game:GetService("RunService")
parent.Visible = RunService:IsStudio()
script.Parent.Activated:Connect(function()
	print("Saved Outfit filtering is yet to be implemented.")
end)