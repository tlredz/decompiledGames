local TweenService = game:GetService("TweenService")
local tweenInfo = TweenInfo.new(0.4)
return {
	ButtonTween_Size = function(instance, p, p2, p3, p4)
		local v = { Pause = false }
		local v2 = p4 or tweenInfo

		local function TweenUp()
			if v.Pause then
				return
			end

			local tweenSizeDown = instance:GetAttribute("TweenSizeDown") or p2
			local uiScale = p3 or instance
			TweenService:Create(
				uiScale,
				v2,
				uiScale:IsA("UIScale") and ({ Scale = tweenSizeDown } or { Size = tweenSizeDown }) or {
					Size = tweenSizeDown
				}
			):Play()
		end

		local function TweenDown()
			if v.Pause then
				return
			end

			local tweenSizeUp = instance:GetAttribute("TweenSizeUp") or p
			local uiScale = p3 or instance
			TweenService:Create(
				uiScale,
				v2,
				uiScale:IsA("UIScale") and ({ Scale = tweenSizeUp } or { Size = tweenSizeUp }) or {
					Size = tweenSizeUp
				}
			):Play()
		end

		instance.MouseButton1Up:Connect(TweenUp)
		instance.MouseButton1Down:Connect(TweenDown)
		instance.MouseEnter:Connect(TweenUp)
		instance.MouseLeave:Connect(TweenDown)
		return v
	end
}