local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Primitives = require(script.Parent.Parent.UI.Primitives)
local random = Random.new()
local v = {
	Color3.fromRGB(203, 105, 255),
	Color3.fromRGB(255, 214, 77),
	Color3.fromRGB(105, 241, 255),
	Color3.fromRGB(255, 111, 175),
	Color3.fromRGB(123, 255, 164),
	Color3.new(1, 1, 1)
}
return {
	play = function(p)
		if GuiService.ReducedMotionEnabled then
			return
		end

		local fullFrame = Primitives.fullFrame("RebirthConfetti", p, 15)
		fullFrame.ClipsDescendants = true
		local v2 = UserInputService.TouchEnabled and 72 or 120
		local v3 = {}

		for i = 1, v2 do
			local v4 = v2 * 2 / 3 < i
			local v5 = i % 2 == 0 and 1 or -1
			local fullFrame2 = Primitives.fullFrame("Paper", fullFrame, 15)
			fullFrame2.BackgroundColor3 = v[(i - 1) % #v + 1]
			fullFrame2.BackgroundTransparency = 0
			fullFrame2.Visible = false
			local delay

			if v4 then
				delay = random:NextNumber(0.4, 1.2)
			else
				delay = random:NextNumber(0, 0.18)
			end

			local v7

			if v4 then
				v7 = random:NextNumber(0.01, 0.99)
			else
				v7 = v5 == 1 and 0.015 or 0.985
			end

			local v6 = {
				Frame = fullFrame2,
				Delay = delay,
				X = v7,
				Y = v4 and -0.04 or 1.03,
				VX = 0,
				VY = 0,
				Gravity = 0,
				Life = 0,
				Height = 0,
				Phase = 0,
				Spin = 0
			}
			local vx

			if v4 then
				vx = random:NextNumber(-0.07, 0.07)
			else
				vx = v5 * random:NextNumber(0.25, 0.7)
			end

			v6.VX = vx
			local vy

			if v4 then
				vy = random:NextNumber(0.12, 0.3)
			else
				vy = random:NextNumber(-2.5, -1.8)
			end

			v6.VY = vy
			v6.Gravity = v4 and 0.65 or 1.7
			v6.Life = random:NextNumber(2.8, 3.5)
			v6.Height = random:NextNumber(0.012, 0.021)
			v6.Phase = random:NextNumber(0, 6.283185307179586)
			v6.Spin = random:NextNumber(-320, 320)
			table.insert(v3, v6)
		end

		local total = 0
		local total2 = 0
		local renderSteppedConnection = nil
		local destroyingConnection = nil
		local flag = nil

		local function stop() -- 1 equivalent call inferred from this helper
			if flag then
				return
			end

			flag = true

			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
			end

			if destroyingConnection then
				destroyingConnection:Disconnect()
				destroyingConnection = nil
			end

			if fullFrame.Parent then
				fullFrame:Destroy()
			end
		end

		destroyingConnection = fullFrame.Destroying:Connect(stop)
		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			total += dt
			total2 += dt

			if p.Parent and not (GuiService.ReducedMotionEnabled or total >= 4.8) then
				if total2 < 1 / 30 then
					return
				end

				total2 = 0
				local absoluteSize = fullFrame.AbsoluteSize

				if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
					return
				end

				local v4 = absoluteSize.Y / absoluteSize.X

				for _, v5 in v3 do
					local v6 = total - v5.Delay
					local frame = v5.Frame
					frame.Visible = v6 >= 0 and v6 < v5.Life

					if not frame.Visible then
						continue
					end

					frame.Position = UDim2.fromScale(
						v5.X + v5.VX * v6 + math.sin(v6 * 4 + v5.Phase) * 0.016,
						v5.Y + v5.VY * v6 + 0.5 * v5.Gravity * v6 * v6
					)
					frame.Size = UDim2.fromScale(
						v5.Height * v4 * (math.abs((math.cos(v6 * 9 + v5.Phase))) * 0.6 + 0.15),
						v5.Height
					)
					frame.Rotation = v5.Phase * 60 + v5.Spin * v6
					frame.BackgroundTransparency = math.clamp((v6 - v5.Life + 0.65) / 0.65, 0, 1)
				end
			else
				stop() -- inferred equivalent call
			end
		end)
		return stop
	end
}