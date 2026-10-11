local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local UIAbsolutelyVisible = require(game.ReplicatedFirst.UIAbsolutelyVisible)
UIAbsolutelyVisible:SetUpAbsolutelyVisibleAttribute(script.Parent)

while true do
	if script.Parent:GetAttribute("AbsolutelyVisible") then
		local clone = script.Sparkle:Clone()
		clone.Visible = true
		clone.Position = UDim2.fromScale(
			0.5 + (math.random(1, 2) == 1 and 1 or -1) * (math.random(25, 45) / 100),
			0.5 + math.random(0, 40) / 100
		)
		clone.ZIndex = 100
		clone.ImageTransparency = 1
		clone.Parent = script.Parent
		local tween = TweenService:Create(
			clone,
			TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true),
			{ ImageTransparency = 0.1 }
		)
		local tween2 = TweenService:Create(clone, TweenInfo.new(2, Enum.EasingStyle.Linear), {
			Position = clone.Position - UDim2.fromScale(0, 0.5)
		})
		tween:Play()
		tween2:Play()
		Debris:AddItem(clone, 2)
	end

	task.wait(2 / 3)
end