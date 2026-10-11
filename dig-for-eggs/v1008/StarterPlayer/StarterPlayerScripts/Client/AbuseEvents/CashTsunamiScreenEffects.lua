local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local SmashConfig = require(script.Parent.SmashConfig)
local VisualConfig = require(script.Parent.VisualConfig)
local HapticFeedback = require(script.Parent.HapticFeedback)
local Effects = require(script.Parent.Parent.LiveAdmin.Effects)
local LocalPlayer = Players.LocalPlayer

local function getConfig() -- 2 equivalent calls inferred from this helper
	return VisualConfig.getEvent(VisualConfig.EventKinds.CashTsunami)
end

local function destroyNamed(instance, childName) -- 4 equivalent calls inferred from this helper
	local child = instance:FindFirstChild(childName)

	if child then
		child:Destroy()
	end
end

local function createEdge(screenGui, name, position, size, rotation)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = Color3.fromRGB(70, 255, 135)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Position = position
	frame.Rotation = rotation
	frame.Size = size
	frame.ZIndex = 2
	frame.Parent = screenGui
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.45, 0.42),
		NumberSequenceKeypoint.new(1, 1)
	})
	uiGradient.Parent = frame
	return frame
end

local function createPostEffects(p)
	destroyNamed(Lighting, "CashTsunamiColor") -- inferred equivalent call
	destroyNamed(Lighting, "CashTsunamiBloom") -- inferred equivalent call
	destroyNamed(Lighting, "CashTsunamiBlur") -- inferred equivalent call
	local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
	colorCorrectionEffect.Name = "CashTsunamiColor"
	colorCorrectionEffect.Brightness = 0
	colorCorrectionEffect.Contrast = 0
	colorCorrectionEffect.Saturation = 0
	colorCorrectionEffect.TintColor = Color3.new(1, 1, 1)
	colorCorrectionEffect.Parent = Lighting
	TweenService:Create(colorCorrectionEffect, TweenInfo.new(0.9, Enum.EasingStyle.Sine), {
		Brightness = -0.035,
		Contrast = 0.12,
		Saturation = 0.22,
		TintColor = p.ScreenTintColor
	}):Play()
	local bloomEffect = Instance.new("BloomEffect")
	bloomEffect.Name = "CashTsunamiBloom"
	bloomEffect.Intensity = 0
	bloomEffect.Size = 44
	bloomEffect.Threshold = 0.82
	bloomEffect.Parent = Lighting
	TweenService:Create(bloomEffect, TweenInfo.new(0.9, Enum.EasingStyle.Sine), { Intensity = 0.7 }):Play()
	local blurEffect = Instance.new("BlurEffect")
	blurEffect.Name = "CashTsunamiBlur"
	blurEffect.Size = 0
	blurEffect.Parent = Lighting
	return colorCorrectionEffect, bloomEffect, blurEffect
end

local function rainCash(data, data2)
	local cashBill = getConfig().Textures.CashBill -- inferred equivalent call

	if type(cashBill) ~= "string" or cashBill == "" then
		return
	end

	for _ = 1, math.max(0, (math.floor(tonumber(data2.CashRainCount) or 0))) do
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Name = "ScreenCash"
		imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = cashBill
		imageLabel.ImageColor3 = data2.CrestColor
		imageLabel.ImageTransparency = data.Random:NextNumber(0.02, 0.22)
		imageLabel.Position = UDim2.fromScale(data.Random:NextNumber(-0.08, 1.08), data.Random:NextNumber(-0.3, -0.04))
		imageLabel.Rotation = data.Random:NextNumber(-180, 180)
		local v = data.Random:NextNumber(0.025, 0.065) * (data2.ScreenScale or 1)
		imageLabel.Size = UDim2.fromScale(v, v * 1.55)
		imageLabel.ZIndex = 4
		imageLabel.Parent = data.Gui
		local number = data.Random:NextNumber(1.15, 2.1)
		local tween = TweenService:Create(
			imageLabel,
			TweenInfo.new(number, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{
				ImageTransparency = 1,
				Position = UDim2.fromScale(imageLabel.Position.X.Scale + data.Random:NextNumber(-0.22, 0.22), 1.18),
				Rotation = imageLabel.Rotation + data.Random:NextNumber(280, 720)
			}
		)
		tween:Play()
		tween.Completed:Once(function()
			imageLabel:Destroy()
		end)
	end
end

local function kickFieldOfView(state, data)
	local currentCamera = Workspace.CurrentCamera

	if not currentCamera then
		return
	end

	state.FovToken += 1
	local fovToken = state.FovToken
	local fovResting

	if state.FovCamera == currentCamera then
		fovResting = state.FovResting
	else
		fovResting = currentCamera.FieldOfView
	end

	if state.FovTween then
		state.FovTween:Cancel()
	end

	state.FovCamera = currentCamera
	state.FovResting = fovResting
	local v = math.min(14, 5.5 * (data.ScreenScale or 1))
	state.FovTween = TweenService:Create(
		currentCamera,
		TweenInfo.new(0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
		{
			FieldOfView = fovResting + v
		}
	)
	state.FovTween:Play()
	task.delay(0.11, function()
		if state.Destroyed or state.FovToken ~= fovToken or Workspace.CurrentCamera ~= currentCamera then
			return
		end

		state.FovTween = TweenService:Create(
			currentCamera,
			TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ FieldOfView = fovResting }
		)
		state.FovTween:Play()
		state.FovTween.Completed:Once(function()
			if state.FovToken == fovToken then
				local v2 = state
				local v3 = state
				state.FovCamera = nil
				v2.FovResting = nil
				v3.FovTween = nil
			end
		end)
	end)
end

local CashTsunamiScreenEffects = {}

function CashTsunamiScreenEffects.create(p)
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")

	if not playerGui then
		return nil
	end

	destroyNamed(playerGui, "CashTsunamiScreenEffects") -- inferred equivalent call
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "CashTsunamiScreenEffects"
	screenGui.DisplayOrder = 205
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui
	local frame = Instance.new("Frame")
	frame.Name = "ImpactWash"
	frame.BackgroundColor3 = Color3.fromRGB(35, 255, 105)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromScale(1, 1)
	frame.ZIndex = 3
	frame.Parent = screenGui
	local edges = {
		createEdge(screenGui, "LeftPressure", UDim2.fromScale(0.08, 0.5), UDim2.fromScale(0.2, 1.3), 0),
		createEdge(screenGui, "RightPressure", UDim2.fromScale(0.92, 0.5), UDim2.fromScale(0.2, 1.3), 180),
		createEdge(screenGui, "TopPressure", UDim2.fromScale(0.5, 0.07), UDim2.fromScale(0.2, 1.3), 90),
		(createEdge(screenGui, "BottomPressure", UDim2.fromScale(0.5, 0.93), UDim2.fromScale(0.2, 1.3), -90))
	}
	local postEffects, bloom, blur = createPostEffects(getConfig())
	return {
		ApproachPlayed = {},
		Bloom = bloom,
		Blur = blur,
		Color = postEffects,
		Destroyed = false,
		Edges = edges,
		FovToken = 0,
		Gui = screenGui,
		Random = Random.new(math.floor(tonumber(p.seed) or 1) + 181),
		SurgePlayed = {},
		Wash = frame
	}
end

function CashTsunamiScreenEffects.update(data, p, p2, p3)
	if not data or data.Destroyed then
		return
	end

	local config = getConfig() -- inferred equivalent call
	local v = tonumber(p) or 1e999
	local v2 = not p3 and 1 or p3.ScreenScale or 1
	local v3 = math.clamp(not (v < config.ApproachDistance) and 0 or (1 - v / config.ApproachDistance) ^ 2 * v2, 0, 1.5)
	local crestColor

	if p3 then
		crestColor = p3.CrestColor
	else
		crestColor = config.ScreenTintColor
	end

	for _, edge in data.Edges do
		edge.BackgroundColor3 = crestColor
		edge.BackgroundTransparency = 1 - math.min(1, v3) * 0.32
	end

	if data.Color.Parent then
		data.Color.Contrast = 0.12 + 0.12 * v3
		data.Color.Saturation = 0.22 + 0.2 * v3
	end

	if data.Bloom.Parent then
		data.Bloom.Intensity = 0.65 + 0.78 * v3
	end

	if p2 and p3 and v < config.ApproachDistance and not data.ApproachPlayed[p2] then
		data.ApproachPlayed[p2] = true
		Effects.playSound(SmashConfig.RumbleSoundId, 0.65 + 0.35 * v2, 0.5 + p2 * 0.06)
	end

	if p2 and p3 and v < 70 and not data.SurgePlayed[p2] then
		data.SurgePlayed[p2] = true
		Effects.playSound(SmashConfig.SwingSoundId, 0.35 + 0.25 * v2, 0.58 + p2 * 0.08)
	end
end

function CashTsunamiScreenEffects.hit(data, p, data2)
	if not data or data.Destroyed then
		return
	end

	data.Wash.BackgroundColor3 = data2.BodyColor
	data.Wash.BackgroundTransparency = math.clamp(0.76 - 0.09 * (data2.ScreenScale or 1), 0.58, 0.72)
	TweenService:Create(data.Wash, TweenInfo.new(0.7, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1
	}):Play()

	if data.Blur.Parent then
		data.Blur.Size = math.min(18, 7 * (data2.ScreenScale or 1))
		TweenService:Create(data.Blur, TweenInfo.new(0.5, Enum.EasingStyle.Quart), { Size = 0 }):Play()
	end

	kickFieldOfView(data, data2)
	rainCash(data, data2)
	HapticFeedback.playTsunamiImpact(data2.PhysicallyLaunch == true)
	Effects.playSound(SmashConfig.ImpactSoundId, 0.55 + 0.45 * (data2.ScreenScale or 1), 0.64 + p * 0.07)
end

function CashTsunamiScreenEffects:destroy()
	if not self or self.Destroyed then
		return
	end

	self.Destroyed = true
	self.FovToken += 1

	if self.FovTween then
		self.FovTween:Cancel()
		self.FovTween = nil
	end

	if self.FovCamera and Workspace.CurrentCamera == self.FovCamera and self.FovResting then
		self.FovCamera.FieldOfView = self.FovResting
	end

	self.FovCamera = nil
	self.FovResting = nil

	for _, edge in self.Edges do
		TweenService:Create(edge, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
	end

	if self.Color.Parent then
		TweenService:Create(self.Color, TweenInfo.new(0.8), {
			Brightness = 0,
			Contrast = 0,
			Saturation = 0,
			TintColor = Color3.new(1, 1, 1)
		}):Play()
	end

	if self.Bloom.Parent then
		TweenService:Create(self.Bloom, TweenInfo.new(0.8), { Intensity = 0 }):Play()
	end

	if self.Blur.Parent then
		TweenService:Create(self.Blur, TweenInfo.new(0.5), { Size = 0 }):Play()
	end

	task.delay(0.85, function()
		for _, v in { self.Gui, self.Color, self.Bloom, self.Blur } do
			if v and v.Parent then
				v:Destroy()
			end
		end
	end)
end

return CashTsunamiScreenEffects