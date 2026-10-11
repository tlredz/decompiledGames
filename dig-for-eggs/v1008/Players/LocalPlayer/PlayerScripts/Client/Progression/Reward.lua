local createVector = vector.create
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Audio = require(script.Parent.Parent.Audio)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local FormatNumber = require(ReplicatedStorage2.Shared.FormatNumber)
return {
	play = function(player, p, options)
		if p <= 0 then
			return
		end

		local v = options or {}
		Audio.play(v.Cue or "Training", {
			Volume = player:GetAttribute("AfkTraining") and 0.6 or 1
		})
		local humanoidRootPart = player.Character and player.Character:FindFirstChild("HumanoidRootPart")

		if not humanoidRootPart then
			return
		end

		local billboardGui = Instance.new("BillboardGui")
		billboardGui.Name = v.Name or "DigPowerReward"
		billboardGui.Adornee = humanoidRootPart
		billboardGui.Size = UDim2.fromScale(3, 1.25)
		billboardGui.StudsOffsetWorldSpace = createVector(0, 2.1, 0)
		billboardGui.AlwaysOnTop = true
		billboardGui.Parent = Players.LocalPlayer.PlayerGui
		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.fromScale(1, 1)
		frame.Parent = billboardGui
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.BackgroundTransparency = 1
		imageLabel.Size = UDim2.fromScale(0.45, 1)
		imageLabel.Image = v.Icon or ProgressionConfig.PowerIcon
		imageLabel.ScaleType = Enum.ScaleType.Fit
		imageLabel.Parent = frame
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		textLabel.Position = UDim2.fromScale(0.45, 0.1)
		textLabel.Size = UDim2.fromScale(0.55, 0.8)
		textLabel.Font = Enum.Font.FredokaOne
		textLabel.TextScaled = true
		textLabel.Text = `+{FormatNumber(p)}`
		textLabel.TextColor3 = v.Color or Color3.fromRGB(255, 228, 100)
		textLabel.Parent = frame
		local uiStroke = Instance.new("UIStroke")
		uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		uiStroke.Thickness = 0.07
		uiStroke.Color = Color3.fromRGB(72, 42, 20)
		uiStroke.Parent = textLabel
		local uiScale = Instance.new("UIScale")
		uiScale.Scale = 0.35
		uiScale.Parent = frame
		TweenService:Create(uiScale, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		TweenService:Create(billboardGui, TweenInfo.new(0.8, Enum.EasingStyle.Quad), {
			StudsOffsetWorldSpace = createVector(0, 4, 0)
		}):Play()
		task.delay(0.5, function()
			TweenService:Create(imageLabel, TweenInfo.new(0.3), { ImageTransparency = 1 }):Play()
			TweenService:Create(textLabel, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
			TweenService:Create(uiStroke, TweenInfo.new(0.3), { Transparency = 1 }):Play()
		end)
		Debris:AddItem(billboardGui, 0.85)
	end
}