local TweenService = game:GetService("TweenService")

local function GetClosestObjectAtPosition(p)
	local v = 1e999
	local v2 = nil

	for _, guiObject in pairs(script.Parent.List:GetChildren()) do
		if not guiObject:IsA("GuiObject") then
			continue
		end

		local v3 = math.abs(p - guiObject.AbsolutePosition.X)

		if not (v3 <= v) then
			continue
		end

		v2 = guiObject
		v = v3
	end

	return v2
end

script.Parent.Next.Activated:Connect(function()
	local v = GetClosestObjectAtPosition(script.Parent.List.AbsolutePosition.X + script.Parent.List.AbsoluteSize.X).AbsolutePosition.X - script.Parent.List.AbsolutePosition.X
	TweenService:Create(script.Parent.List, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {
		CanvasPosition = Vector2.new(
			math.clamp(
				script.Parent.List.CanvasPosition.X + v,
				0,
				script.Parent.List.AbsoluteCanvasSize.X - script.Parent.List.AbsoluteSize.X
			),
			0
		)
	}):Play()
end)
script.Parent.Previous.Activated:Connect(function()
	local x = GetClosestObjectAtPosition(script.Parent.List.AbsolutePosition.X).AbsolutePosition.X
	local v = script.Parent.List.AbsolutePosition.X + script.Parent.List.AbsoluteSize.X - x
	TweenService:Create(script.Parent.List, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {
		CanvasPosition = Vector2.new(
			math.clamp(
				script.Parent.List.CanvasPosition.X - v,
				0,
				script.Parent.List.AbsoluteCanvasSize.X - script.Parent.List.AbsoluteSize.X
			),
			0
		)
	}):Play()
end)