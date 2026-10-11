local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local v = {
	Upgraded = "Upgraded!",
	Purchased = "Upgraded!",
	NotEnoughCash = "Not enough Cash",
	Changed = "Sign updated — try again",
	MaxLevel = "Fully upgraded!",
	RobuxUnavailable = "Robux unavailable",
	Loading = "Loading...",
	Prompted = "Confirm your purchase",
	Pending = "Purchase already open"
}
return {
	show = function(self, p)
		if not self.Gui.Parent then
			return
		end

		local v2 = p == "Upgraded" or p == "Purchased"
		self.FeedbackId = (self.FeedbackId or 0) + 1
		local feedbackId = self.FeedbackId
		self.Title.Text = v[p] or "Try again"
		local title = self.Title
		local textColor

		if v2 then
			textColor = Color3.fromRGB(126, 255, 79)
		else
			textColor = Color3.fromRGB(255, 208, 117)
		end

		title.TextColor3 = textColor

		if self.Tween then
			self.Tween:Cancel()
		end

		self.Scale.Scale = 1
		self.Tween = TweenService:Create(
			self.Scale,
			TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true),
			{
				Scale = v2 and 1.09 or 1.025
			}
		)
		self.Tween:Play()

		if v2 then
			for i = 1, 10 do
				local v3 = i * 3.141592653589793 / 5
				local frame = Instance.new("Frame")
				frame.AnchorPoint = Vector2.new(0.5, 0.5)
				frame.Position = UDim2.fromScale(0.5, 0.5)
				frame.Size = UDim2.fromScale(0.022, 0.044)
				frame.Rotation = 45
				frame.BorderSizePixel = 0
				frame.BackgroundColor3 = Color3.fromRGB(255, 226, 74)
				frame.ZIndex = 5
				frame.Parent = self.Content
				TweenService:Create(frame, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = UDim2.fromScale(math.cos(v3) * 0.48 + 0.5, math.sin(v3) * 0.48 + 0.5),
					BackgroundTransparency = 1,
					Rotation = 180
				}):Play()
				Debris:AddItem(frame, 0.5)
			end
		end

		task.delay(1.8, function()
			if self.Gui.Parent and self.FeedbackId == feedbackId then
				self.Title.Text = self.DefaultTitle
				self.Title.TextColor3 = Color3.new(1, 1, 1)
			end
		end)
	end
}