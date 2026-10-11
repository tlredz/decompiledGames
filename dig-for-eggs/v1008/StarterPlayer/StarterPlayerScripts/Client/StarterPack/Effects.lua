local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Reward = require(script.Parent.Parent.Market.Reward)
local Audio = require(script.Parent.Parent.Audio)
local RewardTiles = require(script.Parent.RewardTiles)
local RewardFlight = require(script.Parent.RewardFlight)
return {
	reward = function(parent, p)
		local frame = Instance.new("Frame")
		local udim = UDim2.fromScale(1, 1)
		frame.Name = "StarterPackCelebration"
		frame.BackgroundTransparency = 1
		frame.Size = udim
		frame.Active = false
		frame.Selectable = false
		frame.Parent = parent
		local v, v2 = RewardTiles.create(frame, parent, p)
		Audio.play("Unlock")
		Reward.confetti(frame)

		for k, v3 in v do
			local v4 = v3
			task.delay((k - 1) * 0.16, function()
				if not frame.Parent then
					return
				end

				Audio.play("Upgrade")
				TweenService:Create(v4.Scale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Scale = 1
				}):Play()
			end)
			local v5 = v3
			task.delay(2.3 + (k - 1) * 0.16, function()
				if frame.Parent then
					RewardFlight.play(frame, v5)
				end
			end)
		end

		task.delay(0.5, function()
			if frame.Parent then
				Reward.confetti(frame)
			end
		end)
		Debris:AddItem(v2, 3.4)
		Debris:AddItem(frame, 4.2)
	end
}