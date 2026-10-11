local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
require(ReplicatedStorage.Utilities.GetRemoteEvent)
RunService.Heartbeat:Connect(function()
	for _, v in CollectionService:GetTagged("MoveWater") do
		if not v:GetAttribute("DefaultCF") then
			v:SetAttribute("DefaultCF", v:GetPivot())
		end

		v:PivotTo(v:GetAttribute("DefaultCF") * CFrame.new(0, math.sin((tick())), 0))
	end
end)