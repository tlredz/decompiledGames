local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local cashIcon = require(ReplicatedStorage.Shared.ProgressionConfig).CashIcon
local random = Random.new()
return {
	play = function(parent, p)
		local vector = Vector2.new(0.5, 0.44)
		local frame = Instance.new("Frame")
		local udim = UDim2.fromScale(1, 1)
		frame.Name = "SaleCashBurst"
		frame.BackgroundTransparency = 1
		frame.Size = udim
		frame.Active = false
		frame.Interactable = false
		frame.Selectable = false
		frame.ZIndex = 100
		frame.Parent = parent
		local v = {}

		for i = 1, 34 do
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.Name = "Cash"
			imageLabel.BackgroundTransparency = 1
			imageLabel.Image = cashIcon
			imageLabel.Active = false
			imageLabel.Interactable = false
			imageLabel.Selectable = false
			local vector2 = Vector2.new(0.5, 0.5)
			local udim2 = UDim2.fromScale(0.5, 0.44)
			imageLabel.AnchorPoint = vector2
			imageLabel.Position = udim2
			local number = random:NextNumber(0.045, 0.075)
			local udim3 = UDim2.fromScale(number, number * 1.5)
			local fit = Enum.ScaleType.Fit
			imageLabel.Size = udim3
			imageLabel.ScaleType = fit
			imageLabel.Visible = false
			imageLabel.ZIndex = 100
			imageLabel.Parent = frame
			local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
			uiAspectRatioConstraint.AspectRatio = 1
			uiAspectRatioConstraint.Parent = imageLabel
			local uiScale = Instance.new("UIScale")
			uiScale.Parent = imageLabel
			local v2 = i * 3.141592653589793 * 2 / 34 + random:NextNumber(-0.12, 0.12)
			table.insert(v, {
				Icon = imageLabel,
				Scale = uiScale,
				Delay = i % 3 * 0.035,
				X = math.cos(v2) * random:NextNumber(0.18, 0.36),
				Y = math.sin(v2) * random:NextNumber(0.14, 0.27),
				Duration = random:NextNumber(1.35, 1.85),
				Rotation = random:NextNumber(-35, 35),
				Spin = random:NextNumber(-140, 140)
			})
		end

		local total = 0
		local renderSteppedConnection = nil
		local destroyingConnection = nil

		local function clean() -- 1 equivalent call inferred from this helper
			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
			end

			if destroyingConnection then
				destroyingConnection:Disconnect()
			end
		end

		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			total += dt

			if frame.Parent and not (total >= 2) then
				if p and frame.AbsoluteSize.X > 0 and frame.AbsoluteSize.Y > 0 then
					local absolutePosition = frame.AbsolutePosition
					local absoluteSize = frame.AbsoluteSize
					vector = Vector2.new(
						(p.X - absolutePosition.X) / absoluteSize.X,
						(p.Y - absolutePosition.Y) / absoluteSize.Y
					)
					p = nil
				end

				for _, v2 in v do
					local v3 = math.clamp((total - v2.Delay) / v2.Duration, 0, 1)
					local v4 = 1 - (1 - v3) ^ 3
					local icon = v2.Icon
					icon.Visible = total >= v2.Delay and v3 < 1
					v2.Icon.Position = UDim2.fromScale(vector.X + v2.X * v4, vector.Y + v2.Y * v4 + v3 * 0.2 * v3)
					v2.Icon.Rotation = v2.Rotation + v2.Spin * v3
					v2.Icon.ImageTransparency = math.clamp((v3 - 0.62) / 0.38, 0, 1)
					local scale = v2.Scale
					local scale2

					if v3 < 0.12 then
						scale2 = v3 / 0.12 + 0.3
					else
						scale2 = 1.3 - (v3 - 0.12) * 0.5
					end

					scale.Scale = scale2
				end
			else
				clean() -- inferred equivalent call
				frame:Destroy()
			end
		end)
		destroyingConnection = frame.Destroying:Connect(clean)
		return frame
	end
}