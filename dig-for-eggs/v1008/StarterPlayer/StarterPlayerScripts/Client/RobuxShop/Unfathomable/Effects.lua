local RunService = game:GetService("RunService")
local Style = require(script.Parent.Style)
return {
	attach = function(data, p, p2)
		local v = {}

		for i = 1, 18 do
			local frame = Style.frame(data.Root, "Star", UDim2.fromScale(0, 0), UDim2.fromScale(0.004, 0.01), 13)
			frame.BackgroundColor3 = Color3.fromRGB(190, 255, 255)
			frame.Rotation = 45
			local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
			uiAspectRatioConstraint.AspectRatio = 1
			uiAspectRatioConstraint.Parent = frame
			table.insert(v, {
				Frame = frame,
				X = i * 0.137 % 0.94 + 0.03,
				Y = i * 0.193 % 0.62 + 0.05
			})
		end

		local total = 0
		local total2 = 0
		local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			if not (p.IsOpen and data.Root.Visible) then
				return
			end

			local y = data.Root.AbsolutePosition.Y

			if
				y + data.Root.AbsoluteSize.Y < p2.AbsolutePosition.Y
				or p2.AbsolutePosition.Y + p2.AbsoluteWindowSize.Y < y
			then
				return
			end

			total += dt

			if total < 1 / 30 then
				return
			end

			total2 += total
			total = 0
			local v2 = math.sin(total2 * 1.6)
			data.Egg.Position = UDim2.fromScale(0.19, v2 * 0.015 + 0.43)
			data.Egg.Rotation = math.sin(total2 * 0.85) * 3
			data.Glow.ImageTransparency = 0.66 - v2 * 0.08
			data.BorderGradient.Rotation = total2 * 24 % 360
			data.ChaseGradient.Rotation = -total2 * 35 % 360

			for k, v3 in v do
				v3.Frame.Position = UDim2.fromScale(v3.X, 0.04 + (v3.Y - total2 * 0.025) % 0.68)
				v3.Frame.BackgroundTransparency = (math.sin(total2 * 2 + k) + 1) * 0.6 / 2 + 0.25
			end

			for k, outcome in data.Outcomes do
				outcome.Portrait.Position = UDim2.fromScale(0.5, math.sin(total2 * 1.4 + k) * 0.018 + 0.44)
			end
		end)
		data.Root.Destroying:Connect(function()
			renderSteppedConnection:Disconnect()
		end)
	end
}