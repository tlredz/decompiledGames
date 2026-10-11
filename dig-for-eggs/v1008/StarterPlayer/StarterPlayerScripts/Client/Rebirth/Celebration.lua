local GuiService = game:GetService("GuiService")
local VRService = game:GetService("VRService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Audio = require(script.Parent.Parent.Audio)
local Effects = require(script.Parent.Parent.LiveAdmin.Effects)
local HapticFeedback = require(script.Parent.Parent.AbuseEvents.HapticFeedback)
local CelebrationView = require(script.Parent.CelebrationView)
local Confetti = require(script.Parent.Confetti)
local v = nil
return {
	play = function(parent, value)
		if type(value) ~= "number" or value ~= value or value == 1e999 or value < 1 or not parent.Parent then
			return
		end

		if v then
			v:Destroy()
		end

		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "RebirthCelebration"
		screenGui.IgnoreGuiInset = true
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 90
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		screenGui.Parent = parent
		v = screenGui
		local tweens = {}
		screenGui.Destroying:Connect(function()
			for _, v2 in tweens do
				v2:Cancel()
			end

			if v == screenGui then
				v = nil
			end
		end)
		Debris:AddItem(screenGui, 5)
		local reducedMotionEnabled = GuiService.ReducedMotionEnabled or VRService.VREnabled
		local v2 = CelebrationView.create(screenGui, value, reducedMotionEnabled)

		local function tween(p, duration, p2, p3)
			local tween2 = TweenService:Create(
				p,
				TweenInfo.new(duration, p3 or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				p2
			)
			table.insert(tweens, tween2)
			tween2:Play()
		end

		local function after(duration, fn) -- 4 equivalent calls inferred from this helper
			task.delay(duration, function()
				if screenGui.Parent then
					fn()
				end
			end)
		end

		local tween2 = TweenService:Create(
			v2.Dim,
			TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ BackgroundTransparency = 0.82 }
		)
		table.insert(tweens, tween2)
		tween2:Play()

		local function fn()
			Audio.play("Rebirth", { Source = screenGui })
			HapticFeedback.playRareSlam()
			local tween3 = TweenService:Create(
				v2.Group,
				TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ GroupTransparency = 0 }
			)
			table.insert(tweens, tween3)
			tween3:Play()

			if not reducedMotionEnabled then
				local scale = v2.Scale
				local back = Enum.EasingStyle.Back
				local tween4 = TweenService:Create(
					scale,
					TweenInfo.new(0.52, back or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ Scale = 1 }
				)
				table.insert(tweens, tween4)
				tween4:Play()
				local icon = v2.Icon
				local back2 = Enum.EasingStyle.Back
				local tween5 = TweenService:Create(
					icon,
					TweenInfo.new(0.65, back2 or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ Rotation = 0 }
				)
				table.insert(tweens, tween5)
				tween5:Play()
				local rays = v2.Rays
				local linear = Enum.EasingStyle.Linear
				local tween6 = TweenService:Create(
					rays,
					TweenInfo.new(3.3, linear or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ Rotation = 65 }
				)
				table.insert(tweens, tween6)
				tween6:Play()
				v2.Flash.BackgroundTransparency = 0.76
				local tween7 = TweenService:Create(
					v2.Flash,
					TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ BackgroundTransparency = 1 }
				)
				table.insert(tweens, tween7)
				tween7:Play()
				local currentCamera = workspace.CurrentCamera

				if currentCamera and currentCamera.CameraType ~= Enum.CameraType.Scriptable then
					Effects.shake(1.15, 0.65)
				end

				Confetti.play(screenGui)
			end
		end

		after(0.05, fn) -- inferred equivalent call

		for k, reward in v2.Rewards do
			local v3 = reward
			local v4 = k

			local function fn2()
				v3.Root.Visible = true
				Audio.play("RebirthBonus", {
					Source = screenGui,
					Pitch = (v4 - 1) * 3
				})

				if not reducedMotionEnabled then
					local scale = v3.Scale
					local back = Enum.EasingStyle.Back
					local tween3 = TweenService:Create(
						scale,
						TweenInfo.new(0.38, back or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ Scale = 1 }
					)
					table.insert(tweens, tween3)
					tween3:Play()
				end
			end

			after(0.55 + (k - 1) * 0.22, fn2) -- inferred equivalent call
		end

		local function fn2()
			local tween3 = TweenService:Create(
				v2.Group,
				TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ GroupTransparency = 1 }
			)
			table.insert(tweens, tween3)
			tween3:Play()
			local tween4 = TweenService:Create(
				v2.Dim,
				TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ BackgroundTransparency = 1 }
			)
			table.insert(tweens, tween4)
			tween4:Play()
		end

		after(3.4, fn2) -- inferred equivalent call

		local function fn3()
			screenGui:Destroy()
		end

		after(4.8, fn3) -- inferred equivalent call
		return screenGui
	end
}