local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CardMotion = require(script.Parent.CardMotion)
local CardSparkles = require(script.Parent.CardSparkles)
local Presentation = {}
local v = { Cash4 = true, Cash5 = true, Power5 = true, Power6 = true }

function Presentation.visible(instance, p, p2)
	if not p.IsOpen or not instance.Parent or not instance.Visible or instance.AbsoluteSize.Y <= 0 then
		return false
	end

	local y = p2.AbsolutePosition.Y
	local v2 = p2.AbsolutePosition.Y + p2.AbsoluteWindowSize.Y
	return y < instance.AbsolutePosition.Y + instance.AbsoluteSize.Y and instance.AbsolutePosition.Y < v2
end

local function shine(card)
	local frame = Instance.new("Frame")
	local color = Color3.new(1, 1, 1)
	frame.Name = "OccasionalShine"
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = 0.65
	frame.Visible = false
	frame.Active = false
	frame.Interactable = false
	frame.Selectable = false
	local udim = UDim2.fromScale(1, 1)
	local root = card.Root
	frame.Size = udim
	frame.ZIndex = 12
	frame.Parent = root
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.015, 0)
	uiCorner.Parent = frame
	local uiGradient = Instance.new("UIGradient")
	local vector = Vector2.new(-1.2, 0)
	uiGradient.Rotation = 20
	uiGradient.Offset = vector
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.4, 1),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.6, 1),
		NumberSequenceKeypoint.new(1, 1)
	})
	uiGradient.Parent = frame
	return { Root = frame, Gradient = uiGradient, Elapsed = 0 }
end

local function stopShine(shine2) -- 3 equivalent calls inferred from this helper
	if shine2.Tween then
		shine2.Tween:Cancel()
		shine2.Tween:Destroy()
		shine2.Tween = nil
	end

	shine2.Root.Visible = false
	shine2.Elapsed = 0
end

function Presentation.attach(data)
	local menu = data.Menu
	local scroll = data.Scroll
	local uiScale = Instance.new("UIScale")
	local root = menu.Root
	uiScale.Name = "ShopOpeningScale"
	uiScale.Scale = 0.965
	uiScale.Parent = root
	local tween = TweenService:Create(uiScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1
	})
	tween:Play()
	local v2 = true
	local v3 = {}
	local total = 0

	for k, card in data.Cards do
		local v4 = card
		card.Motion = CardMotion.attach(card, function()
			return v2 and Presentation.visible(v4.Root, menu, scroll)
		end)
		local v5 = card.Item.Key == "Cash5" or card.Item.Key == "Power6"
		local sparkles

		if v[card.Item.Key] then
			sparkles = CardSparkles.new(card.Root, k)
		end

		local shine2

		if v5 then
			shine2 = shine(card)
		end

		local v6 = {
			Card = card,
			Sparkles = sparkles,
			Shine = shine2,
			Delay = k % 3 * 0.22
		}
		table.insert(v3, v6)
	end

	local function stop()
		tween:Cancel()
		uiScale.Scale = 1

		for _, v4 in v3 do
			v4.Card.Motion:reset()

			if v4.Sparkles then
				v4.Sparkles:step(0, false)
			end

			if v4.Shine then
				stopShine(v4.Shine) -- inferred equivalent call
			end
		end
	end

	local enabledChangedConnection = menu.Gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not menu.Gui.Enabled then
			stop()
		end
	end)
	local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		if not (v2 and menu.IsOpen) then
			return
		end

		total += dt

		if total < 1 / 30 then
			return
		end

		local v4 = total
		local total2 = 0
		total = 0

		for _, v5 in v3 do
			local card = v5.Card
			local visible = Presentation.visible(card.Root, menu, scroll)

			if visible and not v5.Entered then
				v5.Entered = true
				task.delay(total2, function()
					if v2 and Presentation.visible(card.Root, menu, scroll) then
						card.Motion:enter()
					end
				end)
				total2 += 0.035
			elseif v5.Visible and not visible then
				card.Motion:reset()
			end

			v5.Visible = visible

			if v5.Sparkles then
				v5.Sparkles:step(v4, visible)
			end

			local shine2 = v5.Shine

			if not shine2 then
				continue
			end

			if visible and not card.Motion.Owned then
				shine2.Elapsed += v4

				if shine2.Elapsed >= 0.8 + v5.Delay and not shine2.Tween then
					shine2.Root.Visible = true
					shine2.Gradient.Offset = Vector2.new(-1.2, 0)
					shine2.Tween = TweenService:Create(shine2.Gradient, TweenInfo.new(0.85, Enum.EasingStyle.Sine), {
						Offset = Vector2.new(1.2, 0)
					})
					shine2.Tween:Play()
				elseif shine2.Elapsed >= 3 + v5.Delay then
					stopShine(shine2) -- inferred equivalent call
				end
			else
				stopShine(shine2) -- inferred equivalent call
			end
		end
	end)
	data.Root.Destroying:Once(function()
		v2 = false
		heartbeatConnection:Disconnect()
		enabledChangedConnection:Disconnect()
		stop()
		tween:Destroy()
		uiScale:Destroy()
	end)
end

return Presentation