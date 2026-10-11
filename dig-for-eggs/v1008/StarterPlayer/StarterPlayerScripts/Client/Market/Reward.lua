local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local UI = require(script.Parent.Parent.UI)
local Reward = {}
local random = Random.new()

function Reward.play(parent, text, value)
	local label = UI.Panel.label({
		Parent = parent,
		Name = "Reward",
		Text = text,
		Tone = value or "Gold",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.55),
		Size = UDim2.fromScale(0.58, 0.13),
		ZIndex = 100
	})
	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.15
	uiScale.Parent = label
	TweenService:Create(uiScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1
	}):Play()
	TweenService:Create(label, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.fromScale(0.5, 0.39)
	}):Play()
	task.delay(0.55, function()
		if not label.Parent then
			return
		end

		TweenService:Create(label, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
		local uiStroke = label:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			TweenService:Create(uiStroke, TweenInfo.new(0.25), { Transparency = 1 }):Play()
		end
	end)
	Reward.confetti(parent)
	Debris:AddItem(label, 0.85)
end

function Reward.confetti(parent)
	for i = 1, 18 do
		local frame = Instance.new("Frame")
		frame.Name = "RewardConfetti"
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.BackgroundColor3 = Color3.fromHSV(i / 18, 0.78, 1)
		frame.BorderSizePixel = 0
		frame.Position = UDim2.fromScale(0.5, 0.52)
		frame.Rotation = random:NextNumber(-90, 90)
		frame.Size = UDim2.fromScale(0.012, 0.022)
		frame.ZIndex = 99
		frame.Parent = parent
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.25, 0)
		uiCorner.Parent = frame
		local udim = UDim2.fromScale(random:NextNumber(0.18, 0.82), random:NextNumber(0.25, 0.76))
		TweenService:Create(frame, TweenInfo.new(random:NextNumber(0.5, 0.85), Enum.EasingStyle.Quad), {
			Position = udim,
			Rotation = frame.Rotation + random:NextNumber(120, 300),
			BackgroundTransparency = 1
		}):Play()
		Debris:AddItem(frame, 0.9)
	end
end

return Reward