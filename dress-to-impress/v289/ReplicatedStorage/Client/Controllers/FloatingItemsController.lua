local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local LocalPlayer = game.Players.LocalPlayer
local FloatingItemsController = { Name = "FloatingItemsController" }

function FloatingItemsController.Start(_)
	RunService.Heartbeat:Connect(function()
		local primaryPart = LocalPlayer.Character.PrimaryPart

		if not primaryPart then
			return
		end

		for _, instance in CollectionService:GetTagged("Floater") do
			if
				instance:GetAttribute("Paused")
				or instance:IsA("Part")
				and (primaryPart.Position - instance.Position).Magnitude > (LocalPlayer:GetAttribute("RenderRadius") or 50) / 1.5
			then
				continue
			end

			local floatPower = instance:GetAttribute("FloatPower") or 0.5

			if not instance:GetAttribute("StartTick") then
				instance:SetAttribute("StartTick", tick())
			end

			local v = tick() - instance:GetAttribute("StartTick")

			if instance:IsA("BasePart") then
				if not instance:GetAttribute("DefaultCFrame") then
					instance:SetAttribute("DefaultCFrame", instance.CFrame)
				end

				local _spinPower = instance:GetAttribute("SpinPower") or 0
				local spinPower = instance:GetAttribute("SpinPower") or 0
				local cframe = CFrame.Angles(0, spinPower * v, 0)
				instance.CFrame = instance:GetAttribute("DefaultCFrame") * cframe * CFrame.new(0, math.sin(v) * floatPower, 0)
			elseif instance:IsA("Model") then
				if not instance:GetAttribute("DefaultCFrame") then
					instance:SetAttribute("DefaultCFrame", instance:GetPivot())
				end

				local spinPower = instance:GetAttribute("SpinPower") or 0
				local cframe = CFrame.Angles(0, spinPower * v, 0)
				instance:PivotTo(instance:GetAttribute("DefaultCFrame") * cframe * CFrame.new(0, math.sin(v) * floatPower, 0))
			end
		end
	end)
end

return FloatingItemsController