local TweenService = game:GetService("TweenService")
local object = setmetatable({}, { __mode = "k" })
return {
	play = function(instance, value)
		local popScale = instance and instance:FindFirstChild("PopScale")

		if not (popScale and instance.Parent) then
			return
		end

		local v = object[instance]

		if v then
			v.Finished:Disconnect()
			v.Destroyed:Disconnect()
			v.Tween:Cancel()
			v.Tween:Destroy()
		end

		popScale.Scale = 1
		local tween = TweenService:Create(
			popScale,
			TweenInfo.new(value and 0.09 or 0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true),
			{
				Scale = value or 1.14
			}
		)
		local v2 = { Tween = tween }
		object[instance] = v2

		local function clean()
			if object[instance] ~= v2 then
				return
			end

			object[instance] = nil
			v2.Finished:Disconnect()
			v2.Destroyed:Disconnect()
			tween:Cancel()
			tween:Destroy()

			if popScale.Parent then
				popScale.Scale = 1
			end
		end

		v2.Finished = tween.Completed:Connect(clean)
		v2.Destroyed = instance.Destroying:Connect(clean)
		tween:Play()
	end
}